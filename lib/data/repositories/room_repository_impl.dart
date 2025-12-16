/// 房間 Repository 實作
///
/// 提供房間資料存取功能,整合 REST API、MQTT 實時更新與本地快取服務
library;

import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/config/constants/mqtt_topics.dart' as mqtt_topics;
import 'package:home_flow/data/models/dto/room_dto.dart';
import 'package:home_flow/data/models/mappers/room_mapper.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
import 'package:home_flow/data/services/mqtt/mqtt_message.dart';
import 'package:home_flow/data/services/mqtt/mqtt_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/domain/repositories/room_repository.dart';
import 'package:home_flow/utils/result.dart';
import 'package:logger/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'room_repository_impl.g.dart';

/// Room Repository Provider
///
/// 提供 RoomRepository 實作實例
///
/// 此 Provider 為異步,因為依賴 CacheService 的異步初始化
///
/// 使用 `ref.watch(cacheServiceProvider.future)` 確保 CacheService 完成初始化後才建立 Repository
@riverpod
Future<RoomRepository> roomRepository(Ref ref) async {
  // 所有 ref.watch 調用在 await 之前（同步執行），避免 async gap 中存取 ref
  final cacheServiceFuture = ref.watch(cacheServiceProvider.future);
  final apiService = ref.watch(apiServiceProvider);
  final mqttService = ref.watch(mqttServiceProvider);

  // 等待異步依賴完成
  final cacheService = await cacheServiceFuture;

  return RoomRepositoryImpl(apiService, mqttService, cacheService);
}

/// 房間資料儲存庫實作
///
/// 整合 3 個服務提供完整的房間資料存取功能:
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
/// 1. 訂閱 rooms/+/status 和 rooms/+/telemetry 主題
/// 2. 接收房間統計更新（activeCount, offlineCount）
/// 3. 更新快取,確保資料一致性
class RoomRepositoryImpl implements RoomRepository {
  final ApiService _api;
  final MqttService _mqtt;
  final CacheService _cache;

  final Logger _logger = Logger();

  RoomRepositoryImpl(this._api, this._mqtt, this._cache);

  @override
  Future<Result<List<Room>>> getRooms() async {
    // 1. 快取優先策略
    final cachedResult = await _cache.getRooms();
    if (cachedResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('從快取讀取房間列表 (${value.length} 個房間)');

      // 背景更新 API (不阻塞返回)
      _refreshRoomsInBackground();

      return Result.ok(value);
    }

    // 2. 快取未命中,呼叫 API
    _logger.d('快取未命中,從 API 讀取房間列表');
    final responseResult = await _api.get(api_endpoints.rooms);

    return responseResult.foldAsync(
      onOk: (response) async {
        final List<dynamic> jsonList = response.data as List<dynamic>;
        final dtos = jsonList.map((json) => RoomDto.fromJson(json)).toList();
        final rooms = RoomMapper.toDomainList(dtos);

        // 3. 更新快取
        await _cache.saveRooms(rooms);
        _logger.d('已更新房間快取 (${rooms.length} 個房間)');

        return Result.ok(rooms);
      },
      onError: (error) async => _fallbackToCacheResult(error),
    );
  }

  @override
  Stream<List<Room>> watchRooms() {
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

    _mqtt.subscribe(mqtt_topics.roomStatus, mqtt_topics.qosAtLeastOnce);
    _mqtt.subscribe(mqtt_topics.roomTelemetry, mqtt_topics.qosAtLeastOnce);

    // 以快取列表為基礎維持本地狀態,避免每則訊息都重新讀取快取造成資料飄移
    List<Room>? currentRooms;

    // 過濾並轉換 MQTT 訊息
    return _mqtt.messages
        .where(
          (msg) =>
              msg.topic.startsWith('rooms/') &&
              (msg.topic.contains('/status') ||
                  msg.topic.contains('/telemetry')),
        )
        .asyncMap((msg) async {
          currentRooms = await _processRoomUpdate(
            msg,
            cachedRooms: currentRooms,
          );

          // 回傳複本,避免外部監聽者意外修改內部狀態
          return List<Room>.from(currentRooms!);
        });
  }

  @override
  Future<Result<Room>> getRoom(String id) async {
    // 1. 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('房間 ID 不可為空'));
    }

    // 2. 嘗試從快取讀取
    final cachedResult = await _cache.getRoom(id);
    if (cachedResult case Ok(:final value)) {
      _logger.d('從快取讀取房間: $id');
      return Result.ok(value);
    }

    // 3. 快取未命中,呼叫 API
    _logger.d('快取未命中,從 API 讀取房間: $id');
    final responseResult = await _api.get(api_endpoints.roomDetailPath(id));

    return responseResult.foldAsync(
      onOk: (response) async {
        final dto = RoomDto.fromJson(response.data);
        final room = RoomMapper.toDomain(dto);

        // 4. 更新快取
        await _cache.updateRoom(room);

        return Result.ok(room);
      },
      onError: (error) async {
        _logger.w('讀取房間失敗: $id - $error');
        return Result.error(error);
      },
    );
  }

  @override
  Future<Result<Room>> addRoom(Room room) async {
    // 1. 轉換為 DTO 並發送 API 請求
    final dto = RoomMapper.fromDomain(room);
    _logger.d('新增房間: ${room.name}');

    final responseResult = await _api.post(
      api_endpoints.addRoom,
      data: dto.toJson(),
    );

    return responseResult.foldAsync(
      onOk: (response) async {
        final createdDto = RoomDto.fromJson(response.data);
        final createdRoom = RoomMapper.toDomain(createdDto);

        // 2. 清除快取 (因為列表已變更)
        await _cache.clearRooms();
        _logger.d('房間已建立: ${createdRoom.id}');

        return Result.ok(createdRoom);
      },
      onError: (error) async {
        _logger.w('新增房間失敗: ${room.name} - $error');
        return Result.error(error);
      },
    );
  }

  @override
  Future<Result<Room>> updateRoom(Room room) async {
    // 1. 轉換為 DTO 並發送 API 請求
    final dto = RoomMapper.fromDomain(room);
    _logger.d('更新房間: ${room.id}');

    final responseResult = await _api.put(
      api_endpoints.updateRoomPath(room.id),
      data: dto.toJson(),
    );

    return responseResult.foldAsync(
      onOk: (response) async {
        final updatedDto = RoomDto.fromJson(response.data);
        final updatedRoom = RoomMapper.toDomain(updatedDto);

        // 2. 更新快取
        await _cache.updateRoom(updatedRoom);
        _logger.d('房間已更新: ${room.id}');

        return Result.ok(updatedRoom);
      },
      onError: (error) async {
        _logger.w('更新房間失敗: ${room.id} - $error');
        return Result.error(error);
      },
    );
  }

  @override
  Future<Result<void>> deleteRoom(String id) async {
    // 1. 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('房間 ID 不可為空'));
    }

    _logger.d('刪除房間: $id');

    final deleteResult = await _api.delete(api_endpoints.deleteRoomPath(id));

    return deleteResult.foldAsync(
      onOk: (_) async {
        // 刪除快取
        await _cache.deleteRoom(id);
        _logger.d('房間已刪除: $id');
        return const Result.ok(null);
      },
      onError: (error) async {
        _logger.w('刪除房間失敗: $id - $error');
        return Result.error(error);
      },
    );
  }

  /// 背景更新房間列表 (不阻塞 UI)
  void _refreshRoomsInBackground() {
    _api.get(api_endpoints.rooms).then((result) async {
      if (result case Ok(:final value)) {
        final List<dynamic> jsonList = value.data as List<dynamic>;
        final dtos = jsonList.map((json) => RoomDto.fromJson(json)).toList();
        final rooms = RoomMapper.toDomainList(dtos);

        await _cache.saveRooms(rooms);
        _logger.d('背景更新快取完成 (${rooms.length} 個房間)');
      } else if (result case Error(:final error)) {
        _logger.w('背景更新失敗: $error');
      }
    });
  }

  /// 處理 MQTT 訊息更新
  ///
  /// 策略:
  /// 1. 解析 MQTT payload 中的房間統計資訊
  /// 2. 從快取讀取房間列表
  /// 3. 更新對應房間的統計資訊 (activeCount, offlineCount)
  /// 4. 更新快取並返回完整列表
  Future<List<Room>> _processRoomUpdate(
    MqttMessage message, {
    List<Room>? cachedRooms,
  }) async {
    try {
      // 1. 解析 MQTT payload
      final json = message.json;
      final roomId = message.topic.split('/')[1];

      _logger.d('收到 MQTT 房間更新: $roomId');

      // 2. 從快取讀取房間列表
      List<Room> roomsSource;
      if (cachedRooms != null) {
        roomsSource = cachedRooms;
      } else {
        final cachedResult = await _cache.getRooms();
        roomsSource = cachedResult.fold(
          onOk: (rooms) => rooms,
          onError: (_) => <Room>[],
        );
      }

      final roomsSnapshot = List<Room>.from(roomsSource);
      final roomIndex = roomsSnapshot.indexWhere((r) => r.id == roomId);

      if (roomIndex == -1) {
        _logger.w('MQTT 更新的房間 $roomId 不在快取中');
        return roomsSnapshot;
      }

      // 3. 更新房間統計資訊
      final updatedRoom = roomsSnapshot[roomIndex].copyWith(
        activeCount:
            json['active_count'] as int? ??
            roomsSnapshot[roomIndex].activeCount,
        offlineCount:
            json['offline_count'] as int? ??
            roomsSnapshot[roomIndex].offlineCount,
      );

      roomsSnapshot[roomIndex] = updatedRoom;

      // 4. 更新快取
      await _cache.saveRooms(roomsSnapshot);

      _logger.d('MQTT 更新房間統計: $roomId');
      return roomsSnapshot;
    } catch (e) {
      _logger.e('處理 MQTT 房間訊息失敗: $e');

      // 拋出連線異常,讓 Stream 監聽者處理
      throw const ConnectivityException('MQTT 訊息處理失敗');
    }
  }

  /// 在 API 失敗時回退到過期快取,若無快取則返回錯誤。
  Future<Result<List<Room>>> _fallbackToCacheResult(Exception error) async {
    _logger.w('API 讀取失敗,嘗試使用過期快取: $error');
    final staleCacheResult = await _cache.getRooms();

    if (staleCacheResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('使用過期快取 (${value.length} 個房間)');
      return Result.ok(value);
    }

    if (error is ConnectivityException) {
      return Result.error(error);
    }

    return const Result.error(ConnectivityException('無法讀取房間列表,請檢查網路連線'));
  }
}
