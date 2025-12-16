/// 設備 Repository 實作
///
/// 提供設備資料存取功能,整合 REST API、MQTT 實時更新與本地快取服務
library;

import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/config/constants/mqtt_topics.dart' as mqtt_topics;
import 'package:home_flow/data/models/dto/device_dto.dart';
import 'package:home_flow/data/models/mappers/device_mapper.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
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
/// 此 Provider 為異步,因為依賴 CacheService 的異步初始化
///
/// 使用 `ref.watch(cacheServiceProvider.future)` 確保 CacheService 完成初始化後才建立 Repository
@riverpod
Future<DeviceRepository> deviceRepository(Ref ref) async {
  // 所有 ref.watch 調用在 await 之前（同步執行），避免 async gap 中存取 ref
  final cacheServiceFuture = ref.watch(cacheServiceProvider.future);
  final apiService = ref.watch(apiServiceProvider);
  final mqttService = ref.watch(mqttServiceProvider);

  // 等待異步依賴完成
  final cacheService = await cacheServiceFuture;

  return DeviceRepositoryImpl(apiService, mqttService, cacheService);
}

/// 設備資料儲存庫實作
///
/// 整合 3 個服務提供完整的設備資料存取功能:
/// - ApiService: REST API 讀取/寫入
/// - MqttService: 即時狀態更新 Stream
/// - CacheService: 本地快取 (TTL: 5 分鐘)
///
/// 快取策略:
/// 1. 快取優先:優先返回有效快取,並在背景更新 API
/// 2. 快取未命中:呼叫 API 並更新快取
/// 3. API 失敗 Fallback:返回過期快取 (若存在)
///
/// MQTT 策略:
/// 1. 訂閱 devices/+/status 和 devices/+/telemetry 主題
/// 2. 接收部分欄位更新,與快取資料合併
/// 3. 更新快取,確保資料一致性
class DeviceRepositoryImpl implements DeviceRepository {
  final ApiService _api;
  final MqttService _mqtt;
  final CacheService _cache;

  final Logger _logger = Logger();

  DeviceRepositoryImpl(this._api, this._mqtt, this._cache);

  @override
  Future<Result<List<Device>>> getDevices() async {
    // 1. 快取優先策略
    final cachedResult = await _cache.getDevices();
    if (cachedResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('從快取讀取設備列表 (${value.length} 個設備)');

      // 背景更新 API (不阻塞返回)
      _refreshDevicesInBackground();

      return Result.ok(value);
    }

    // 2. 快取未命中,呼叫 API
    _logger.d('快取未命中,從 API 讀取設備列表');
    final responseResult = await _api.get(api_endpoints.devices);

    return responseResult.foldAsync(
      onOk: (response) async {
        final List<dynamic> jsonList = response.data as List<dynamic>;
        final dtos = jsonList.map((json) => DeviceDto.fromJson(json)).toList();
        final devices = DeviceMapper.toDomainList(dtos);

        // 3. 更新快取
        await _cache.saveDevices(devices);
        _logger.d('已更新設備快取 (${devices.length} 個設備)');

        return Result.ok(devices);
      },
      onError: (error) async => _fallbackToDevicesCacheResult(error),
    );
  }

  @override
  Future<Result<Device>> getDevice(String id) async {
    // 1. 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('設備 ID 不可為空'));
    }

    // 2. 嘗試從快取讀取
    final cachedResult = await _cache.getDevice(id);
    if (cachedResult case Ok(:final value)) {
      _logger.d('從快取讀取設備: $id');
      return Result.ok(value);
    }

    // 3. 快取未命中,呼叫 API
    _logger.d('快取未命中,從 API 讀取設備: $id');
    final responseResult = await _api.get('${api_endpoints.devices}/$id');

    return responseResult.foldAsync(
      onOk: (response) async {
        final dto = DeviceDto.fromJson(response.data);
        final device = DeviceMapper.toDomain(dto);

        // 4. 更新快取
        await _cache.updateDevice(device);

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

        // 4. 更新快取
        await _cache.updateDevice(updatedDevice);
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

        // 2. 更新快取
        await _cache.updateDevice(updatedDevice);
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
        // 3. 從快取移除設備
        await _cache.removeDevice(id);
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
  void _refreshDevicesInBackground() {
    _api.get(api_endpoints.devices).then((result) async {
      if (result case Ok(:final value)) {
        final List<dynamic> jsonList = value.data as List<dynamic>;
        final dtos = jsonList.map((json) => DeviceDto.fromJson(json)).toList();
        final devices = DeviceMapper.toDomainList(dtos);

        await _cache.saveDevices(devices);
        _logger.d('背景更新快取完成 (${devices.length} 個設備)');
      } else if (result case Error(:final error)) {
        _logger.w('背景更新失敗: $error');
      }
    });
  }

  /// 處理 MQTT 訊息更新
  ///
  /// 策略:
  /// 1. 解析 MQTT payload 為 DeviceDto
  /// 2. 與快取中的完整資料合併 (MQTT 僅提供部分欄位)
  /// 3. 更新快取
  /// 4. 返回合併後的完整設備物件
  Future<Device> _processMqttUpdate(MqttMessage message) async {
    try {
      // 1. 解析 MQTT payload
      final dto = DeviceDto.fromMqtt(message);
      final mqttDevice = DeviceMapper.toDomain(dto);

      _logger.d('收到 MQTT 設備更新: ${mqttDevice.id}');

      // 2. 從快取讀取完整資料
      final cachedResult = await _cache.getDevice(mqttDevice.id);
      final cached = cachedResult.fold(
        onOk: (device) => device,
        onError: (_) => null,
      );

      // 3. 合併資料 (保留快取完整資料,僅更新 MQTT 提供的欄位)
      final merged = cached != null
          ? _mergeDeviceData(cached, mqttDevice)
          : mqttDevice;

      // 4. 更新快取
      await _cache.updateDevice(merged);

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

  /// 在 API 失敗時回退到過期快取,若無快取則返回錯誤。
  Future<Result<List<Device>>> _fallbackToDevicesCacheResult(
    Exception error,
  ) async {
    _logger.w('API 讀取失敗,嘗試使用過期快取: $error');
    final staleCacheResult = await _cache.getDevices();

    if (staleCacheResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('使用過期快取 (${value.length} 個設備)');
      return Result.ok(value);
    }

    if (error is ConnectivityException) {
      return Result.error(error);
    }

    return const Result.error(ConnectivityException('無法讀取設備列表,請檢查網路連線'));
  }
}
