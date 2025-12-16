/// SharedPreferences 快取服務
///
/// 提供通用快取功能,支援 TTL (過期時間) 管理與 JSON 序列化
library;

import 'dart:convert';

import 'package:home_flow/data/models/dto/automation_dto.dart';
import 'package:home_flow/data/models/dto/device_dto.dart';
import 'package:home_flow/data/models/dto/room_dto.dart';
import 'package:home_flow/data/models/dto/scene_dto.dart';
import 'package:home_flow/data/models/dto/user_dto.dart';
import 'package:home_flow/data/models/mappers/automation_mapper.dart';
import 'package:home_flow/data/models/mappers/device_mapper.dart';
import 'package:home_flow/data/models/mappers/room_mapper.dart';
import 'package:home_flow/data/models/mappers/scene_mapper.dart';
import 'package:home_flow/data/models/mappers/user_mapper.dart';
import 'package:home_flow/data/services/local/shared_preferences_wrapper.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/utils/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'cache_service.g.dart';

/// Cache Service Provider
///
/// 提供本地快取服務實例
///
/// 拋出:
/// - [ConnectivityException] 當初始化失敗時
@riverpod
Future<CacheService> cacheService(Ref ref) async {
  final service = CacheService();
  final result = await service.init();
  if (result case Error(:final error)) {
    throw error;
  }
  return service;
}

/// 本地快取服務
///
/// 使用 SharedPreferences + DTO 提供簡單的 JSON 序列化快取
///
/// 功能:
/// - 快取設備資料 (使用 DeviceDto)
/// - 快取使用者資料 (使用 UserDto)
/// - 快取房間資料 (使用 RoomDto)
/// - 快取場景資料 (使用 SceneDto)
/// - 快取自動化資料 (使用 AutomationDto)
/// - TTL (Time To Live) 快取失效機制
/// - 時間戳管理
///
/// 架構說明:
/// - 所有實體: Domain Model → DTO → JSON → SharedPreferences
/// - 讀取時反向轉換: SharedPreferences → JSON → DTO → Domain Model
///
/// 測試支援:
/// - 可注入 [SharedPreferencesWrapper] 來測試異常處理路徑
class CacheService {
  /// 建構快取服務
  ///
  /// 參數:
  /// - [wrapper] 可選的 SharedPreferencesWrapper，用於測試注入
  CacheService({SharedPreferencesWrapper? wrapper}) : _wrapper = wrapper;

  SharedPreferencesWrapper? _wrapper;

  /// 快取 TTL (毫秒)
  static const int devicesTtl = 5 * 60 * 1000; // 5 分鐘
  static const int roomsTtl = 5 * 60 * 1000; // 5 分鐘
  static const int scenesTtl = 10 * 60 * 1000; // 10 分鐘
  static const int automationsTtl = 15 * 60 * 1000; // 15 分鐘
  static const int userTtl = 24 * 60 * 60 * 1000; // 24 小時

  /// 初始化 SharedPreferences
  ///
  /// 如果已注入 wrapper 則直接返回成功，否則初始化 SharedPreferences。
  ///
  /// 返回:
  /// - [Result.ok] 當初始化成功時
  /// - [Result.error] 當初始化失敗時
  Future<Result<void>> init() async {
    // 如果已注入 wrapper，直接返回成功
    if (_wrapper != null) {
      return const Result.ok(null);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      _wrapper = DefaultSharedPreferencesWrapper(prefs);
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('初始化快取服務失敗: $e'));
    }
  }

  /// 取得 wrapper (內部使用)
  SharedPreferencesWrapper get _prefs {
    if (_wrapper == null) {
      throw StateError('CacheService 尚未初始化，請先呼叫 init()');
    }
    return _wrapper!;
  }

  // ================== Devices ==================

  /// 獲取快取的設備列表
  ///
  /// 返回:
  /// - [Result.ok] 包含設備列表 (如果快取過期則為空列表)
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Device>>> getDevices() async {
    try {
      if (!_isCacheValid('devices_timestamp', devicesTtl)) {
        return const Result.ok([]);
      }

      final jsonString = _prefs.getString('devices');
      if (jsonString == null) return const Result.ok([]);

      final List<dynamic> jsonList = jsonDecode(jsonString);
      final dtos = jsonList.map((json) => DeviceDto.fromJson(json)).toList();
      return Result.ok(DeviceMapper.toDomainList(dtos));
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取設備快取失敗: $e'));
    }
  }

  /// 儲存設備列表到快取
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveDevices(List<Device> devices) async {
    try {
      final dtos = DeviceMapper.fromDomainList(devices);
      final jsonList = dtos.map((dto) => dto.toJson()).toList();
      final jsonString = jsonEncode(jsonList);

      await _prefs.setString('devices', jsonString);
      await _prefs.setInt(
        'devices_timestamp',
        DateTime.now().millisecondsSinceEpoch,
      );
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存設備快取失敗: $e'));
    }
  }

  /// 獲取單個設備
  ///
  /// 返回:
  /// - [Result.ok] 包含設備
  /// - [Result.error] 包含 NotFoundException 當找不到時
  Future<Result<Device>> getDevice(String id) async {
    final devicesResult = await getDevices();
    return devicesResult.fold(
      onOk: (devices) {
        final device = devices.where((d) => d.id == id).firstOrNull;
        if (device == null) {
          return Result.error(NotFoundException('找不到設備: $id'));
        }
        return Result.ok(device);
      },
      onError: Result.error,
    );
  }

  /// 更新單個設備
  ///
  /// 返回:
  /// - [Result.ok] 當更新成功時
  /// - [Result.error] 當更新失敗時
  Future<Result<void>> updateDevice(Device device) async {
    final devicesResult = await getDevices();
    return devicesResult.foldAsync(
      onOk: (devices) async {
        final index = devices.indexWhere((d) => d.id == device.id);

        if (index != -1) {
          devices[index] = device;
        } else {
          devices.add(device);
        }

        return saveDevices(devices);
      },
      onError: (error) async => Result.error(error),
    );
  }

  /// 從快取中移除設備
  ///
  /// 從快取的設備列表中移除指定 ID 的設備。
  ///
  /// 參數:
  /// - [id] 要移除的設備 ID
  ///
  /// 返回:
  /// - [Result.ok] 當移除成功時
  /// - [Result.error] 當移除失敗時
  Future<Result<void>> removeDevice(String id) async {
    final devicesResult = await getDevices();
    return devicesResult.foldAsync(
      onOk: (devices) async {
        devices.removeWhere((device) => device.id == id);
        return saveDevices(devices);
      },
      onError: (error) async => Result.error(error),
    );
  }

  // ================== Rooms ==================

  /// 獲取快取的房間列表
  ///
  /// 返回:
  /// - [Result.ok] 包含房間列表 (如果快取過期則為空列表)
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Room>>> getRooms() async {
    try {
      if (!_isCacheValid('rooms_timestamp', roomsTtl)) {
        return const Result.ok([]);
      }

      final jsonString = _prefs.getString('rooms');
      if (jsonString == null) return const Result.ok([]);

      final List<dynamic> jsonList = jsonDecode(jsonString);
      final dtos = jsonList.map((json) => RoomDto.fromJson(json)).toList();
      return Result.ok(RoomMapper.toDomainList(dtos));
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取房間快取失敗: $e'));
    }
  }

  /// 儲存房間列表到快取
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveRooms(List<Room> rooms) async {
    try {
      final dtos = RoomMapper.fromDomainList(rooms);
      final jsonList = dtos.map((dto) => dto.toJson()).toList();
      final jsonString = jsonEncode(jsonList);

      await _prefs.setString('rooms', jsonString);
      await _prefs.setInt(
        'rooms_timestamp',
        DateTime.now().millisecondsSinceEpoch,
      );
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存房間快取失敗: $e'));
    }
  }

  /// 清除房間快取
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearRooms() async {
    try {
      await _prefs.remove('rooms');
      await _prefs.remove('rooms_timestamp');
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('清除房間快取失敗: $e'));
    }
  }

  /// 獲取單個房間
  ///
  /// 從快取的房間列表中查找指定 ID 的房間。
  ///
  /// 參數:
  /// - [id] 房間 ID
  ///
  /// 返回:
  /// - [Result.ok] 包含房間物件
  /// - [Result.error] 包含 NotFoundException 當找不到時
  Future<Result<Room>> getRoom(String id) async {
    final roomsResult = await getRooms();
    return roomsResult.fold(
      onOk: (rooms) {
        final room = rooms.where((r) => r.id == id).firstOrNull;
        if (room == null) {
          return Result.error(NotFoundException('找不到房間: $id'));
        }
        return Result.ok(room);
      },
      onError: Result.error,
    );
  }

  /// 更新單個房間
  ///
  /// 更新快取中的特定房間。如果房間不存在則新增。
  ///
  /// 參數:
  /// - [room] 要更新的房間物件
  ///
  /// 返回:
  /// - [Result.ok] 當更新成功時
  /// - [Result.error] 當更新失敗時
  Future<Result<void>> updateRoom(Room room) async {
    final roomsResult = await getRooms();
    return roomsResult.foldAsync(
      onOk: (rooms) async {
        final index = rooms.indexWhere((r) => r.id == room.id);

        if (index != -1) {
          rooms[index] = room;
        } else {
          rooms.add(room);
        }

        return saveRooms(rooms);
      },
      onError: (error) async => Result.error(error),
    );
  }

  /// 從快取中刪除單個房間
  ///
  /// 從快取的房間列表中移除指定 ID 的房間。
  ///
  /// 參數:
  /// - [id] 要刪除的房間 ID
  ///
  /// 返回:
  /// - [Result.ok] 當刪除成功時
  /// - [Result.error] 當刪除失敗時
  Future<Result<void>> deleteRoom(String id) async {
    final roomsResult = await getRooms();
    return roomsResult.foldAsync(
      onOk: (rooms) async {
        rooms.removeWhere((room) => room.id == id);
        return saveRooms(rooms);
      },
      onError: (error) async => Result.error(error),
    );
  }

  // ================== Scenes ==================

  /// 獲取快取的場景列表
  ///
  /// 返回:
  /// - [Result.ok] 包含場景列表 (如果快取過期則為空列表)
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Scene>>> getScenes() async {
    try {
      if (!_isCacheValid('scenes_timestamp', scenesTtl)) {
        return const Result.ok([]);
      }

      final jsonString = _prefs.getString('scenes');
      if (jsonString == null) return const Result.ok([]);

      final List<dynamic> jsonList = jsonDecode(jsonString);
      final dtos = jsonList.map((json) => SceneDto.fromJson(json)).toList();
      return Result.ok(SceneMapper.toDomainList(dtos));
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取場景快取失敗: $e'));
    }
  }

  /// 儲存場景列表到快取
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveScenes(List<Scene> scenes) async {
    try {
      final dtos = SceneMapper.fromDomainList(scenes);
      final jsonList = dtos.map((dto) => dto.toJson()).toList();
      final jsonString = jsonEncode(jsonList);

      await _prefs.setString('scenes', jsonString);
      await _prefs.setInt(
        'scenes_timestamp',
        DateTime.now().millisecondsSinceEpoch,
      );
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存場景快取失敗: $e'));
    }
  }

  /// 清除場景快取
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearScenes() async {
    try {
      await _prefs.remove('scenes');
      await _prefs.remove('scenes_timestamp');
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('清除場景快取失敗: $e'));
    }
  }

  // ================== Automations ==================

  /// 獲取快取的自動化列表
  ///
  /// 返回:
  /// - [Result.ok] 包含自動化列表 (如果快取過期則為空列表)
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Automation>>> getAutomations() async {
    try {
      if (!_isCacheValid('automations_timestamp', automationsTtl)) {
        return const Result.ok([]);
      }

      final jsonString = _prefs.getString('automations');
      if (jsonString == null) return const Result.ok([]);

      final List<dynamic> jsonList = jsonDecode(jsonString);
      final dtos = jsonList
          .map((json) => AutomationDto.fromJson(json))
          .toList();
      return Result.ok(AutomationMapper.toDomainList(dtos));
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取自動化快取失敗: $e'));
    }
  }

  /// 儲存自動化列表到快取
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveAutomations(List<Automation> automations) async {
    try {
      final dtos = AutomationMapper.fromDomainList(automations);
      final jsonList = dtos.map((dto) => dto.toJson()).toList();
      final jsonString = jsonEncode(jsonList);

      await _prefs.setString('automations', jsonString);
      await _prefs.setInt(
        'automations_timestamp',
        DateTime.now().millisecondsSinceEpoch,
      );
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存自動化快取失敗: $e'));
    }
  }

  /// 清除自動化快取
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearAutomations() async {
    try {
      await _prefs.remove('automations');
      await _prefs.remove('automations_timestamp');
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('清除自動化快取失敗: $e'));
    }
  }

  // ================== User ==================

  /// 獲取快取的使用者資料
  ///
  /// 返回:
  /// - [Result.ok] 包含使用者資料
  /// - [Result.error] 包含 NotFoundException 當快取過期或不存在時
  Future<Result<User>> getUser() async {
    try {
      if (!_isCacheValid('user_timestamp', userTtl)) {
        return const Result.error(NotFoundException('使用者快取已過期'));
      }

      final jsonString = _prefs.getString('user');
      if (jsonString == null) {
        return const Result.error(NotFoundException('未找到使用者快取'));
      }

      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      final dto = UserDto.fromJson(json);
      return Result.ok(UserMapper.toDomain(dto));
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取使用者快取失敗: $e'));
    }
  }

  /// 儲存使用者資料到快取
  ///
  /// 參數:
  /// - [user] 使用者資料
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveUser(User user) async {
    try {
      final dto = UserMapper.fromDomain(user);
      final jsonString = jsonEncode(dto.toJson());

      await _prefs.setString('user', jsonString);
      await _prefs.setInt(
        'user_timestamp',
        DateTime.now().millisecondsSinceEpoch,
      );
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存使用者快取失敗: $e'));
    }
  }

  /// 清除使用者快取
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearUser() async {
    try {
      await _prefs.remove('user');
      await _prefs.remove('user_timestamp');
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('清除使用者快取失敗: $e'));
    }
  }

  // ================== 工具方法 ==================

  /// 檢查快取是否有效 (未過期)
  ///
  /// 參數:
  /// - [timestampKey] 時間戳鍵名
  /// - [ttl] 快取有效期 (毫秒)
  ///
  /// 返回 true 如果快取有效,否則返回 false
  bool _isCacheValid(String timestampKey, int ttl) {
    final timestamp = _prefs.getInt(timestampKey);
    if (timestamp == null) return false;

    final age = DateTime.now().millisecondsSinceEpoch - timestamp;
    return age <= ttl;
  }

  /// 清除所有快取
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearAll() async {
    try {
      await _prefs.remove('devices');
      await _prefs.remove('devices_timestamp');
      await _prefs.remove('rooms');
      await _prefs.remove('rooms_timestamp');
      await _prefs.remove('scenes');
      await _prefs.remove('scenes_timestamp');
      await _prefs.remove('automations');
      await _prefs.remove('automations_timestamp');
      await _prefs.remove('user');
      await _prefs.remove('user_timestamp');
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('清除所有快取失敗: $e'));
    }
  }

  /// 清除設備快取
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearDevices() async {
    try {
      await _prefs.remove('devices');
      await _prefs.remove('devices_timestamp');
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('清除設備快取失敗: $e'));
    }
  }
}
