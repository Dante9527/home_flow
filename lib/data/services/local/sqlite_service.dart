/// SQLite 本地資料庫服務
///
/// 提供 SQLite 關聯式資料庫的初始化、查詢與事務管理功能。
/// 支援多平台：
/// - 行動平台 (Android/iOS): 使用 sqflite
/// - 桌面平台 (Windows/Linux/macOS): 使用 sqflite_common_ffi
library;

import 'dart:convert';
import 'dart:io' show Platform;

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
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/utils/result.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sqflite/sqflite.dart' as sqflite_mobile;
import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as sqflite_ffi;

part 'sqlite_service.g.dart';

/// SQLite Service Provider
///
/// 提供跨平台 SQLite 服務，本地保存核心資料。
/// 根據平台自動選擇適當的 SQLite 實作：
/// - Android/iOS: 使用 sqflite
/// - Windows/Linux/macOS: 使用 sqflite_common_ffi
///
/// 拋出:
/// - [ConnectivityException] 當初始化失敗時
@riverpod
Future<SqliteService> sqliteService(Ref ref) async {
  final service = SqliteService();
  final result = await service.init();
  if (result case Error(:final error)) {
    throw error;
  }
  return service;
}

/// SQLite 本地儲存服務
///
/// 以 key-value JSON 形式保存資料列表，方便日後擴展為離線模式或同步策略
class SqliteService {
  static const _dbName = 'homeflow.db';
  static const _table = 'kv_store';

  Database? _db;

  /// 初始化資料庫與基本表
  ///
  /// 根據平台自動選擇適當的初始化方式：
  /// - 桌面平台 (Windows/Linux/macOS): 使用 sqflite_common_ffi
  /// - 行動平台 (Android/iOS): 使用 sqflite
  ///
  /// 返回:
  /// - [Result.ok] 當初始化成功時
  /// - [Result.error] 當初始化失敗時
  Future<Result<void>> init() async {
    try {
      final DatabaseFactory factory;

      // 根據平台選擇適當的 DatabaseFactory
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        // 桌面平台需要初始化 FFI
        sqflite_ffi.sqfliteFfiInit();
        factory = sqflite_ffi.databaseFactoryFfi;
      } else {
        // 行動平台使用原生 SQLite
        factory = sqflite_mobile.databaseFactory;
      }

      final dbPath = await factory.getDatabasesPath();
      final path = p.join(dbPath, _dbName);

      _db = await factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''
            CREATE TABLE $_table(
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');
          },
        ),
      );
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('初始化 SQLite 失敗: $e'));
    }
  }

  // ============== Device ==============

  /// 儲存設備列表
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveDevices(List<Device> devices) async {
    return _putJson(
      'devices',
      jsonEncode(
        DeviceMapper.fromDomainList(devices).map((e) => e.toJson()).toList(),
      ),
    );
  }

  /// 讀取設備列表
  ///
  /// 返回:
  /// - [Result.ok] 包含設備列表
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Device>>> getDevices() async {
    final jsonResult = await _getJson('devices');
    return jsonResult.fold(
      onOk: (jsonStr) {
        if (jsonStr == null) return const Result.ok([]);
        try {
          final raw = jsonDecode(jsonStr) as List<dynamic>;
          final dtos = raw.map((e) => DeviceDto.fromJson(_asMap(e))).toList();
          return Result.ok(DeviceMapper.toDomainList(dtos));
        } on Exception catch (e) {
          return Result.error(ConnectivityException('解析設備 JSON 失敗: $e'));
        }
      },
      onError: Result.error,
    );
  }

  /// 獲取單個設備
  ///
  /// 參數:
  /// - [id] 設備 ID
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
  /// 參數:
  /// - [device] 要更新的設備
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

  /// 移除單個設備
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

  /// 清除設備資料
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearDevices() async {
    return _deleteJson('devices');
  }

  // ============== Room ==============

  /// 儲存房間列表
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveRooms(List<Room> rooms) async {
    return _putJson(
      'rooms',
      jsonEncode(
        RoomMapper.fromDomainList(rooms).map((e) => e.toJson()).toList(),
      ),
    );
  }

  /// 讀取房間列表
  ///
  /// 返回:
  /// - [Result.ok] 包含房間列表
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Room>>> getRooms() async {
    final jsonResult = await _getJson('rooms');
    return jsonResult.fold(
      onOk: (jsonStr) {
        if (jsonStr == null) return const Result.ok([]);
        try {
          final raw = jsonDecode(jsonStr) as List<dynamic>;
          final dtos = raw.map((e) => RoomDto.fromJson(_asMap(e))).toList();
          return Result.ok(RoomMapper.toDomainList(dtos));
        } on Exception catch (e) {
          return Result.error(ConnectivityException('解析房間 JSON 失敗: $e'));
        }
      },
      onError: Result.error,
    );
  }

  /// 獲取單個房間
  ///
  /// 參數:
  /// - [id] 房間 ID
  ///
  /// 返回:
  /// - [Result.ok] 包含房間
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
  /// 參數:
  /// - [room] 要更新的房間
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

  /// 刪除單個房間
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

  /// 清除房間資料
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearRooms() async {
    return _deleteJson('rooms');
  }

  // ============== Scene ==============

  /// 儲存場景列表
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveScenes(List<Scene> scenes) async {
    return _putJson(
      'scenes',
      jsonEncode(
        SceneMapper.fromDomainList(scenes).map((e) => e.toJson()).toList(),
      ),
    );
  }

  /// 讀取場景列表
  ///
  /// 返回:
  /// - [Result.ok] 包含場景列表
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Scene>>> getScenes() async {
    final jsonResult = await _getJson('scenes');
    return jsonResult.fold(
      onOk: (jsonStr) {
        if (jsonStr == null) return const Result.ok([]);
        try {
          final raw = jsonDecode(jsonStr) as List<dynamic>;
          final dtos = raw.map((e) => SceneDto.fromJson(_asMap(e))).toList();
          return Result.ok(SceneMapper.toDomainList(dtos));
        } on Exception catch (e) {
          return Result.error(ConnectivityException('解析場景 JSON 失敗: $e'));
        }
      },
      onError: Result.error,
    );
  }

  /// 清除場景資料
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearScenes() async {
    return _deleteJson('scenes');
  }

  // ============== Automation ==============

  /// 儲存自動化列表
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveAutomations(List<Automation> automations) async {
    return _putJson(
      'automations',
      jsonEncode(
        AutomationMapper.fromDomainList(
          automations,
        ).map((e) => e.toJson()).toList(),
      ),
    );
  }

  /// 讀取自動化列表
  ///
  /// 返回:
  /// - [Result.ok] 包含自動化列表
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Automation>>> getAutomations() async {
    final jsonResult = await _getJson('automations');
    return jsonResult.fold(
      onOk: (jsonStr) {
        if (jsonStr == null) return const Result.ok([]);
        try {
          final raw = jsonDecode(jsonStr) as List<dynamic>;
          final dtos = raw
              .map((e) => AutomationDto.fromJson(_asMap(e)))
              .toList();
          return Result.ok(AutomationMapper.toDomainList(dtos));
        } on Exception catch (e) {
          return Result.error(ConnectivityException('解析自動化 JSON 失敗: $e'));
        }
      },
      onError: Result.error,
    );
  }

  /// 清除自動化資料
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearAutomations() async {
    return _deleteJson('automations');
  }

  // ============== User ==============

  /// 儲存使用者資料
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveUser(User user) async {
    return _putJson('user', jsonEncode(UserMapper.fromDomain(user).toJson()));
  }

  /// 讀取使用者資料
  ///
  /// 返回:
  /// - [Result.ok] 包含使用者資料
  /// - [Result.error] 包含 NotFoundException 當找不到時
  Future<Result<User>> getUser() async {
    final jsonResult = await _getJson('user');
    return jsonResult.fold(
      onOk: (jsonStr) {
        if (jsonStr == null) {
          return const Result.error(NotFoundException('未找到使用者資料'));
        }
        try {
          final dto = UserDto.fromJson(_asMap(jsonDecode(jsonStr)));
          return Result.ok(UserMapper.toDomain(dto));
        } on Exception catch (e) {
          return Result.error(ConnectivityException('解析使用者 JSON 失敗: $e'));
        }
      },
      onError: Result.error,
    );
  }

  /// 清除使用者資料
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearUser() async {
    return _deleteJson('user');
  }

  // ============== Clear All ==============

  /// 清除所有資料
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearAll() async {
    try {
      final db = _db;
      if (db == null) {
        return const Result.error(ConnectivityException('SQLite 資料庫未初始化'));
      }

      await db.delete(_table);
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('清除所有資料失敗: $e'));
    }
  }

  // ============== Helpers ==============

  Future<Result<void>> _putJson(String key, String json) async {
    try {
      final db = _db;
      if (db == null) {
        return const Result.error(ConnectivityException('SQLite 資料庫未初始化'));
      }

      await db.insert(_table, {
        'key': key,
        'value': json,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('寫入 SQLite 失敗: $e'));
    }
  }

  Future<Result<String?>> _getJson(String key) async {
    try {
      final db = _db;
      if (db == null) {
        return const Result.error(ConnectivityException('SQLite 資料庫未初始化'));
      }

      final result = await db.query(
        _table,
        columns: ['value'],
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );

      if (result.isEmpty) return const Result.ok(null);
      return Result.ok(result.first['value'] as String?);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取 SQLite 失敗: $e'));
    }
  }

  Future<Result<void>> _deleteJson(String key) async {
    try {
      final db = _db;
      if (db == null) {
        return const Result.error(ConnectivityException('SQLite 資料庫未初始化'));
      }

      await db.delete(_table, where: 'key = ?', whereArgs: [key]);
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('刪除 SQLite 資料失敗: $e'));
    }
  }

  Map<String, dynamic> _asMap(dynamic json) {
    if (json is Map<String, dynamic>) return json;
    if (json is Map) {
      return json.map((key, value) => MapEntry(key.toString(), value));
    }
    return <String, dynamic>{};
  }
}
