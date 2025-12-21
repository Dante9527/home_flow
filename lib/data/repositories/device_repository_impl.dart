/// 設備 Repository 實作
///
/// 提供設備資料存取功能,整合 REST API、MQTT 實時更新與本地快取服務
library;

import 'dart:async';

import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/config/constants/mqtt_topics.dart' as mqtt_topics;
import 'package:home_flow/data/models/dto/device_dto.dart';
import 'package:home_flow/data/models/mappers/device_mapper.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
import 'package:home_flow/data/services/mqtt/mqtt_message.dart';
import 'package:home_flow/data/services/mqtt/mqtt_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/utils/result.dart';
import 'package:logger/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_repository_impl.g.dart';

/// Device Repository Provider
///
/// 提供 DeviceRepository 實作實例
///
/// 此 Provider 為異步,因為依賴 HiveService 和 SqliteService 的異步初始化
///
/// 使用 `ref.watch(xxxProvider.future)` 確保服務完成初始化後才建立 Repository
@riverpod
Future<DeviceRepository> deviceRepository(Ref ref) async {
  // 所有 ref.watch 調用在 await 之前（同步執行），避免 async gap 中存取 ref
  final hiveServiceFuture = ref.watch(hiveServiceProvider.future);
  final sqliteServiceFuture = ref.watch(sqliteServiceProvider.future);
  final apiService = ref.watch(apiServiceProvider);
  final mqttService = ref.watch(mqttServiceProvider);

  // 等待異步依賴完成
  final hiveService = await hiveServiceFuture;
  final sqliteService = await sqliteServiceFuture;

  return DeviceRepositoryImpl(
    apiService,
    mqttService,
    hiveService,
    sqliteService,
  );
}

/// 設備資料儲存庫實作
///
/// 整合 4 個服務提供完整的設備資料存取功能:
/// - ApiService: REST API 讀取/寫入
/// - MqttService: 即時狀態更新 Stream
/// - HiveService: Hive 快取層
/// - SqliteService: SQLite 離線持久化
///
/// 儲存策略:
/// 1. Hive 快取優先:優先返回 Hive 快取,並在背景更新 API
/// 2. Hive 未命中:嘗試 SQLite 離線資料
/// 3. SQLite 未命中:呼叫 API 並同時寫入 Hive 和 SQLite
/// 4. API 失敗 Fallback:返回 SQLite 離線資料 (若存在)
///
/// MQTT 策略:
/// 1. 訂閱 devices/+/status 和 devices/+/telemetry 主題
/// 2. 接收部分欄位更新,與快取資料合併
/// 3. 更新 Hive 和 SQLite,確保資料一致性
class DeviceRepositoryImpl implements DeviceRepository {
  final ApiService _api;
  final MqttService _mqtt;
  final HiveService _hive;
  final SqliteService _sqlite;

  final Logger _logger = Logger();

  /// 背景更新防抖計時器
  Timer? _refreshDebounceTimer;

  /// 背景更新防抖延遲
  static const _refreshDebounceDelay = Duration(seconds: 2);

  /// 是否正在進行背景更新
  bool _isRefreshing = false;

  DeviceRepositoryImpl(this._api, this._mqtt, this._hive, this._sqlite);

  @override
  Future<Result<List<Device>>> getDevices() async {
    // 1. Hive 快取優先
    final hiveResult = await _hive.getDevices();
    if (hiveResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('從 Hive 快取讀取設備列表 (${value.length} 個設備)');

      // 背景更新 API (不阻塞返回)
      _refreshDevicesInBackground();

      return Result.ok(value);
    }

    // 2. Hive 未命中,嘗試 SQLite 離線資料
    final sqliteResult = await _sqlite.getDevices();
    if (sqliteResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('從 SQLite 離線資料讀取設備列表 (${value.length} 個設備)');

      // 同步到 Hive 快取
      await _hive.saveDevices(value);

      // 背景嘗試 API 更新
      _refreshDevicesInBackground();

      return Result.ok(value);
    }

    // 3. 本地無資料,呼叫 API
    _logger.d('本地無資料,從 API 讀取設備列表');
    final responseResult = await _api.get(api_endpoints.devices);

    return responseResult.foldAsync(
      onOk: (response) async {
        final List<dynamic> jsonList = response.data as List<dynamic>;
        final dtos = jsonList.map((json) => DeviceDto.fromJson(json)).toList();
        final devices = DeviceMapper.toDomainList(dtos);

        // 4. 同時寫入 Hive 和 SQLite
        await Future.wait([
          _hive.saveDevices(devices),
          _sqlite.saveDevices(devices),
        ]);
        _logger.d('已更新 Hive + SQLite (${devices.length} 個設備)');

        return Result.ok(devices);
      },
      onError: (error) async => _fallbackToSqliteResult(error),
    );
  }

  @override
  Future<Result<Device>> getDevice(String id) async {
    // 1. 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('設備 ID 不可為空'));
    }

    // 2. 嘗試從 Hive 快取讀取
    final hiveResult = await _hive.getDevice(id);
    if (hiveResult case Ok(:final value)) {
      _logger.d('從 Hive 快取讀取設備: $id');
      return Result.ok(value);
    }

    // 3. 嘗試從 SQLite 讀取
    final sqliteResult = await _sqlite.getDevice(id);
    if (sqliteResult case Ok(:final value)) {
      _logger.d('從 SQLite 讀取設備: $id');
      // 同步到 Hive
      await _hive.updateDevice(value);
      return Result.ok(value);
    }

    // 4. 本地未命中,呼叫 API
    _logger.d('本地未命中,從 API 讀取設備: $id');
    final responseResult = await _api.get('${api_endpoints.devices}/$id');

    return responseResult.foldAsync(
      onOk: (response) async {
        final dto = DeviceDto.fromJson(response.data);
        final device = DeviceMapper.toDomain(dto);

        // 5. 同時更新 Hive 和 SQLite
        await Future.wait([
          _hive.updateDevice(device),
          _sqlite.updateDevice(device),
        ]);

        return Result.ok(device);
      },
      onError: (error) async {
        _logger.e('讀取設備失敗: $id, 錯誤: $error');
        return Result.error(error);
      },
    );
  }

  @override
  Stream<Device> watchDeviceUpdates() {
    // 訂閱 MQTT 主題
    if (!_mqtt.isConnected) {
      _logger.w('MQTT 未連線,嘗試連線...');
      try {
        final connectFuture = _mqtt.connect();
        connectFuture.then((_) {}).catchError((
          Object error,
          StackTrace stackTrace,
        ) {
          _logger.e('MQTT 連線失敗: $error', error: error, stackTrace: stackTrace);
        });
      } catch (error, stackTrace) {
        _logger.e(
          'MQTT 連線失敗(同步): $error',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    _mqtt.subscribe(mqtt_topics.deviceStatus, mqtt_topics.qosAtLeastOnce);
    _mqtt.subscribe(mqtt_topics.deviceTelemetry, mqtt_topics.qosAtLeastOnce);

    // 過濾並轉換 MQTT 訊息
    return _mqtt.messages
        .where(
          (msg) =>
              msg.topic.startsWith('devices/') &&
              (msg.topic.contains('/status') ||
                  msg.topic.contains('/telemetry')),
        )
        .asyncMap((msg) async => _processMqttUpdate(msg));
  }

  @override
  Future<Result<Device>> toggleDevice(String id) async {
    // 1. 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('設備 ID 不可為空'));
    }

    // 2. 取得當前設備狀態
    final deviceResult = await getDevice(id);
    if (deviceResult case Error(:final error)) {
      return Result.error(error);
    }

    final device = (deviceResult as Ok<Device>).value;

    // 3. 呼叫 API 切換開關
    _logger.d('切換設備開關: $id (目前: ${device.isOn})');
    final responseResult = await _api.post(
      '${api_endpoints.devices}/$id/toggle',
      data: {},
    );

    return responseResult.foldAsync(
      onOk: (response) async {
        final dto = DeviceDto.fromJson(response.data);
        final updatedDevice = DeviceMapper.toDomain(dto);

        // 4. 同時更新 Hive 和 SQLite
        await Future.wait([
          _hive.updateDevice(updatedDevice),
          _sqlite.updateDevice(updatedDevice),
        ]);
        _logger.d('設備開關已切換: $id (新狀態: ${updatedDevice.isOn})');

        return Result.ok(updatedDevice);
      },
      onError: (error) async {
        _logger.e('切換設備失敗: $id, 錯誤: $error');
        return Result.error(error);
      },
    );
  }

  @override
  Future<Result<Device>> updateDevice(Device device) async {
    // 1. 轉換為 DTO 並發送 API 請求
    final dto = DeviceMapper.fromDomain(device);
    _logger.d('更新設備: ${device.id}');

    final responseResult = await _api.put(
      '${api_endpoints.devices}/${device.id}',
      data: dto.toJson(),
    );

    return responseResult.foldAsync(
      onOk: (response) async {
        final updatedDto = DeviceDto.fromJson(response.data);
        final updatedDevice = DeviceMapper.toDomain(updatedDto);

        // 2. 同時更新 Hive 和 SQLite
        await Future.wait([
          _hive.updateDevice(updatedDevice),
          _sqlite.updateDevice(updatedDevice),
        ]);
        _logger.d('設備已更新: ${device.id}');

        return Result.ok(updatedDevice);
      },
      onError: (error) async {
        _logger.e('更新設備失敗: ${device.id}, 錯誤: $error');
        return Result.error(error);
      },
    );
  }

  @override
  Future<Result<void>> deleteDevice(String id) async {
    // 1. 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('設備 ID 不可為空'));
    }

    _logger.d('刪除設備: $id');

    // 2. 呼叫 API 刪除設備
    final responseResult = await _api.delete<void>(
      api_endpoints.deleteDevicePath(id),
    );

    return responseResult.foldAsync(
      onOk: (_) async {
        // 3. 從 Hive 和 SQLite 移除設備
        await Future.wait([_hive.removeDevice(id), _sqlite.removeDevice(id)]);
        _logger.d('設備已刪除: $id');
        return const Result.ok(null);
      },
      onError: (error) async {
        _logger.e('刪除設備失敗: $id, 錯誤: $error');
        return Result.error(error);
      },
    );
  }

  /// 背景更新設備列表 (不阻塞 UI)
  ///
  /// 實作防抖機制:
  /// 1. 如果已經在更新中，跳過此次請求
  /// 2. 使用 2 秒防抖延遲，合併短時間內的多次請求
  void _refreshDevicesInBackground() {
    // 如果已經在更新中，跳過
    if (_isRefreshing) {
      _logger.d('背景更新已在進行中，跳過此次請求');
      return;
    }

    // 取消之前的計時器
    _refreshDebounceTimer?.cancel();

    // 設定新的延遲執行
    _refreshDebounceTimer = Timer(_refreshDebounceDelay, () async {
      _isRefreshing = true;
      try {
        final result = await _api.get(api_endpoints.devices);
        if (result case Ok(:final value)) {
          final List<dynamic> jsonList = value.data as List<dynamic>;
          final dtos = jsonList
              .map((json) => DeviceDto.fromJson(json))
              .toList();
          final devices = DeviceMapper.toDomainList(dtos);

          // 同時更新 Hive 和 SQLite
          await Future.wait([
            _hive.saveDevices(devices),
            _sqlite.saveDevices(devices),
          ]);
          _logger.d('背景更新 Hive + SQLite 完成 (${devices.length} 個設備)');
        } else if (result case Error(:final error)) {
          _logger.w('背景更新失敗: $error');
        }
      } finally {
        _isRefreshing = false;
      }
    });
  }

  /// 處理 MQTT 訊息更新
  ///
  /// 策略:
  /// 1. 解析 MQTT payload 為 DeviceDto
  /// 2. 與 Hive 快取中的完整資料合併 (MQTT 僅提供部分欄位)
  /// 3. 更新 Hive 和 SQLite
  /// 4. 返回合併後的完整設備物件
  Future<Device> _processMqttUpdate(MqttMessage message) async {
    try {
      // 1. 解析 MQTT payload
      final dto = DeviceDto.fromMqtt(message);
      final mqttDevice = DeviceMapper.toDomain(dto);

      _logger.d('收到 MQTT 設備更新: ${mqttDevice.id}');

      // 2. 從 Hive 快取讀取完整資料
      final hiveResult = await _hive.getDevice(mqttDevice.id);
      final cached = hiveResult.fold(
        onOk: (device) => device,
        onError: (_) => null,
      );

      // 3. 合併資料 (保留快取完整資料,僅更新 MQTT 提供的欄位)
      final merged = cached != null
          ? _mergeDeviceData(cached, mqttDevice)
          : mqttDevice;

      // 4. 同時更新 Hive 和 SQLite
      await Future.wait([
        _hive.updateDevice(merged),
        _sqlite.updateDevice(merged),
      ]);

      return merged;
    } catch (e) {
      _logger.e('處理 MQTT 訊息失敗: $e');

      // 拋出連線異常,讓 Stream 監聯者處理
      throw const ConnectivityException('MQTT 訊息處理失敗');
    }
  }

  /// 合併設備資料
  ///
  /// 策略:保留快取的完整資料,僅更新 MQTT 提供的部分欄位
  ///
  /// 參數:
  /// - [cached] 快取中的完整設備資料
  /// - [mqttUpdate] MQTT 訊息中的部分欄位更新
  ///
  /// 返回合併後的完整設備物件
  Device _mergeDeviceData(Device cached, Device mqttUpdate) {
    return cached.copyWith(
      // 更新開關狀態 (MQTT 通常會提供)
      isOn: mqttUpdate.isOn,

      // 合併 properties (保留快取資料,覆蓋 MQTT 提供的欄位)
      properties: {...cached.properties, ...mqttUpdate.properties},

      // 更新連線狀態
      connectionStatus: mqttUpdate.connectionStatus,

      // 更新最後查看時間 (如果 MQTT 提供)
      lastSeen: mqttUpdate.lastSeen ?? cached.lastSeen,

      // 電池電量 (如果 MQTT 提供完整資訊)
      batteryLevel: mqttUpdate.batteryLevel != 100
          ? mqttUpdate.batteryLevel
          : cached.batteryLevel,
    );
  }

  /// 在 API 失敗時回退到 SQLite 離線資料,若無資料則返回錯誤。
  Future<Result<List<Device>>> _fallbackToSqliteResult(Exception error) async {
    _logger.w('API 讀取失敗,嘗試使用 SQLite 離線資料: $error');
    final sqliteResult = await _sqlite.getDevices();

    if (sqliteResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('使用 SQLite 離線資料 (${value.length} 個設備)');
      return Result.ok(value);
    }

    if (error is ConnectivityException) {
      return Result.error(error);
    }

    return const Result.error(ConnectivityException('無法讀取設備列表,請檢查網路連線'));
  }
}
