/// 假房間 Repository (開發用)
///
/// 提供模擬的房間資料，用於開發和測試環境
///
/// 不需要後端 API 或 MQTT 連線，完全離線運作
library;

import 'dart:async';

import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/domain/repositories/room_repository.dart';
import 'package:home_flow/utils/result.dart';

/// 假房間 Repository 實作
///
/// 開發環境使用，提供以下功能：
/// - 預設 2 個假房間（客廳、臥室）
/// - 模擬房間 CRUD 操作
/// - 模擬即時更新 Stream
/// - 不需要後端 API 或 MQTT
///
/// 假房間列表：
/// - 客廳 (living-room): 3 個設備
/// - 臥室 (bedroom): 2 個設備
class FakeRoomRepository implements RoomRepository {
  /// 內部房間狀態
  final List<Room> _rooms = [
    const Room(
      id: 'living-room',
      name: '客廳',
      deviceIds: ['light-1', 'thermostat-1', 'sensor-1'],
      favorite: true,
      iconKey: 'living_room',
      activeCount: 2,
      offlineCount: 0,
    ),
    const Room(
      id: 'bedroom',
      name: '臥室',
      deviceIds: ['light-2', 'plug-1'],
      favorite: false,
      iconKey: 'bedroom',
      activeCount: 0,
      offlineCount: 0,
    ),
  ];

  /// 房間更新 Stream Controller
  final StreamController<List<Room>> _roomsController =
      StreamController<List<Room>>.broadcast();

  /// 自動遞增 ID 計數器
  int _idCounter = 1;

  @override
  Future<Result<List<Room>>> getRooms() async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 返回房間列表的複本
    return Result.ok(List<Room>.from(_rooms));
  }

  @override
  Stream<List<Room>> watchRooms() {
    return _roomsController.stream;
  }

  @override
  Future<Result<Room>> getRoom(String id) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 200));

    // 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('房間 ID 不可為空'));
    }

    // 查找房間
    final index = _rooms.indexWhere((r) => r.id == id);
    if (index == -1) {
      return Result.error(NotFoundException('房間不存在: $id'));
    }

    return Result.ok(_rooms[index]);
  }

  @override
  Future<Result<Room>> addRoom(Room room) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證名稱
    if (room.name.trim().isEmpty) {
      return const Result.error(ValidationException('房間名稱不可為空'));
    }

    // 產生新 ID
    final newId = 'room-${_idCounter++}';
    final newRoom = room.copyWith(id: newId);

    // 新增到列表
    _rooms.add(newRoom);

    // 發送更新事件
    _roomsController.add(List<Room>.from(_rooms));

    return Result.ok(newRoom);
  }

  @override
  Future<Result<Room>> updateRoom(Room room) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證名稱
    if (room.name.trim().isEmpty) {
      return const Result.error(ValidationException('房間名稱不可為空'));
    }

    // 查找房間
    final index = _rooms.indexWhere((r) => r.id == room.id);
    if (index == -1) {
      return Result.error(NotFoundException('房間不存在: ${room.id}'));
    }

    // 更新房間
    _rooms[index] = room;

    // 發送更新事件
    _roomsController.add(List<Room>.from(_rooms));

    return Result.ok(room);
  }

  @override
  Future<Result<void>> deleteRoom(String id) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('房間 ID 不可為空'));
    }

    // 查找房間
    final index = _rooms.indexWhere((r) => r.id == id);
    if (index == -1) {
      return Result.error(NotFoundException('房間不存在: $id'));
    }

    // 刪除房間
    _rooms.removeAt(index);

    // 發送更新事件
    _roomsController.add(List<Room>.from(_rooms));

    return const Result.ok(null);
  }

  /// 更新房間統計資訊 (供測試使用)
  ///
  /// 模擬 MQTT 更新房間的設備統計資料
  ///
  /// 參數:
  /// - [roomId] 房間 ID
  /// - [activeCount] 啟用設備數
  /// - [offlineCount] 離線設備數
  void updateRoomStats({
    required String roomId,
    int? activeCount,
    int? offlineCount,
  }) {
    final index = _rooms.indexWhere((r) => r.id == roomId);
    if (index != -1) {
      _rooms[index] = _rooms[index].copyWith(
        activeCount: activeCount ?? _rooms[index].activeCount,
        offlineCount: offlineCount ?? _rooms[index].offlineCount,
      );
      _roomsController.add(List<Room>.from(_rooms));
    }
  }

  /// 釋放資源
  void dispose() {
    _roomsController.close();
  }
}
