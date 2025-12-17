/// 房間 Repository 實作
///
/// 提供房間資料存取功能,整合 REST API、MQTT 實時更新與本地儲存服務
library;

import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/config/constants/mqtt_topics.dart' as mqtt_topics;
import 'package:home_flow/data/models/dto/room_dto.dart';
import 'package:home_flow/data/models/mappers/room_mapper.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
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
/// 此 Provider 為異步,因為依賴 HiveService 和 SqliteService 的異步初始化
///
/// 使用 `ref.watch(xxxProvider.future)` 確保服務完成初始化後才建立 Repository
@riverpod
Future<RoomRepository> roomRepository(Ref ref) async {
  // 所有 ref.watch 調用在 await 之前（同步執行），避免 async gap 中存取 ref
  final hiveServiceFuture = ref.watch(hiveServiceProvider.future);
  final sqliteServiceFuture = ref.watch(sqliteServiceProvider.future);
  final apiService = ref.watch(apiServiceProvider);
  final mqttService = ref.watch(mqttServiceProvider);

  // 等待異步依賴完成
  final hiveService = await hiveServiceFuture;
  final sqliteService = await sqliteServiceFuture;

  return RoomRepositoryImpl(apiService, mqttService, hiveService, sqliteService);
}

/// 房間資料儲存庫實作
///
/// 整合 4 個服務提供完整的房間資料存取功能:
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
/// 1. 訂閱 rooms/+/status 和 rooms/+/telemetry 主題
/// 2. 接收房間統計更新（activeCount, offlineCount）
/// 3. 更新 Hive 和 SQLite,確保資料一致性
class RoomRepositoryImpl implements RoomRepository {
  final ApiService _api;
  final MqttService _mqtt;
  final HiveService _hive;
  final SqliteService _sqlite;

  final Logger _logger = Logger();

  RoomRepositoryImpl(this._api, this._mqtt, this._hive, this._sqlite);

  @override
  Future<Result<List<Room>>> getRooms() async {
    // 1. Hive 快取優先
    final hiveResult = await _hive.getRooms();
    if (hiveResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('從 Hive 快取讀取房間列表 (${value.length} 個房間)');

      // 背景更新 API (不阻塞返回)
      _refreshRoomsInBackground();

      return Result.ok(value);
    }

    // 2. Hive 未命中,嘗試 SQLite 離線資料
    final sqliteResult = await _sqlite.getRooms();
    if (sqliteResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('從 SQLite 離線資料讀取房間列表 (${value.length} 個房間)');

      // 同步到 Hive 快取
      await _hive.saveRooms(value);

      // 背景嘗試 API 更新
      _refreshRoomsInBackground();

      return Result.ok(value);
    }

    // 3. 本地無資料,呼叫 API
    _logger.d('本地無資料,從 API 讀取房間列表');
    final responseResult = await _api.get(api_endpoints.rooms);

    return responseResult.foldAsync(
      onOk: (response) async {
        final List<dynamic> jsonList = response.data as List<dynamic>;
        final dtos = jsonList.map((json) => RoomDto.fromJson(json)).toList();
        final rooms = RoomMapper.toDomainList(dtos);

        // 4. 同時寫入 Hive 和 SQLite
        await Future.wait([
          _hive.saveRooms(rooms),
          _sqlite.saveRooms(rooms),
        ]);
        _logger.d('已更新 Hive + SQLite (${rooms.length} 個房間)');

        return Result.ok(rooms);
      },
      onError: (error) async => _fallbackToSqliteResult(error),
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

    // 2. 嘗試從 Hive 快取讀取
    final hiveResult = await _hive.getRoom(id);
    if (hiveResult case Ok(:final value)) {
      _logger.d('從 Hive 快取讀取房間: $id');
      return Result.ok(value);
    }

    // 3. 嘗試從 SQLite 讀取
    final sqliteResult = await _sqlite.getRoom(id);
    if (sqliteResult case Ok(:final value)) {
      _logger.d('從 SQLite 讀取房間: $id');
      // 同步到 Hive
      await _hive.updateRoom(value);
      return Result.ok(value);
    }

    // 4. 本地未命中,呼叫 API
    _logger.d('本地未命中,從 API 讀取房間: $id');
    final responseResult = await _api.get(api_endpoints.roomDetailPath(id));

    return responseResult.foldAsync(
      onOk: (response) async {
        final dto = RoomDto.fromJson(response.data);
        final room = RoomMapper.toDomain(dto);

        // 5. 同時更新 Hive 和 SQLite
        await Future.wait([
          _hive.updateRoom(room),
          _sqlite.updateRoom(room),
        ]);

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

        // 2. 清除 Hive 和 SQLite 快取 (因為列表已變更)
        await Future.wait([
          _hive.clearRooms(),
          _sqlite.clearRooms(),
        ]);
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

        // 2. 同時更新 Hive 和 SQLite
        await Future.wait([
          _hive.updateRoom(updatedRoom),
          _sqlite.updateRoom(updatedRoom),
        ]);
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
        // 從 Hive 和 SQLite 刪除
        await Future.wait([
          _hive.deleteRoom(id),
          _sqlite.deleteRoom(id),
        ]);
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

        // 同時更新 Hive 和 SQLite
        await Future.wait([
          _hive.saveRooms(rooms),
          _sqlite.saveRooms(rooms),
        ]);
        _logger.d('背景更新 Hive + SQLite 完成 (${rooms.length} 個房間)');
      } else if (result case Error(:final error)) {
        _logger.w('背景更新失敗: $error');
      }
    });
  }

  /// 處理 MQTT 訊息更新
  ///
  /// 策略:
  /// 1. 解析 MQTT payload 中的房間統計資訊
  /// 2. 從 Hive 快取讀取房間列表
  /// 3. 更新對應房間的統計資訊 (activeCount, offlineCount)
  /// 4. 更新 Hive 和 SQLite 並返回完整列表
  Future<List<Room>> _processRoomUpdate(
    MqttMessage message, {
    List<Room>? cachedRooms,
  }) async {
    try {
      // 1. 解析 MQTT payload
      final json = message.json;
      final roomId = message.topic.split('/')[1];

      _logger.d('收到 MQTT 房間更新: $roomId');

      // 2. 從 Hive 快取讀取房間列表
      List<Room> roomsSource;
      if (cachedRooms != null) {
        roomsSource = cachedRooms;
      } else {
        final hiveResult = await _hive.getRooms();
        roomsSource = hiveResult.fold(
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

      // 4. 同時更新 Hive 和 SQLite
      await Future.wait([
        _hive.saveRooms(roomsSnapshot),
        _sqlite.saveRooms(roomsSnapshot),
      ]);

      _logger.d('MQTT 更新房間統計: $roomId');
      return roomsSnapshot;
    } catch (e) {
      _logger.e('處理 MQTT 房間訊息失敗: $e');

      // 拋出連線異常,讓 Stream 監聽者處理
      throw const ConnectivityException('MQTT 訊息處理失敗');
    }
  }

  /// 在 API 失敗時回退到 SQLite 離線資料,若無資料則返回錯誤。
  Future<Result<List<Room>>> _fallbackToSqliteResult(Exception error) async {
    _logger.w('API 讀取失敗,嘗試使用 SQLite 離線資料: $error');
    final sqliteResult = await _sqlite.getRooms();

    if (sqliteResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('使用 SQLite 離線資料 (${value.length} 個房間)');
      return Result.ok(value);
    }

    if (error is ConnectivityException) {
      return Result.error(error);
    }

    return const Result.error(ConnectivityException('無法讀取房間列表,請檢查網路連線'));
  }
}
