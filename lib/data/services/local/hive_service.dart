/// Hive 本地儲存服務
///
/// 提供 Hive NoSQL 資料庫的初始化、CRUD 操作與資料持久化功能
library;

import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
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
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'hive_service.g.dart';

/// Hive Service Provider
///
/// 初始化 Hive 並回傳服務實例，供 Repository 或 CacheService 使用
///
/// 拋出:
/// - [ConnectivityException] 當初始化失敗時
@riverpod
Future<HiveService> hiveService(Ref ref) async {
  final service = HiveService();
  final result = await service.init();
  if (result case Error(:final error)) {
    throw error;
  }
  return service;
}

/// Hive 本地儲存服務
///
/// 以 Hive 作為持久化快取層，序列化 Domain Model 為 DTO JSON 後寫入 Box
/// 目前支援設備、房間、場景、自動化、使用者資料。
class HiveService {
  static const _devicesBox = 'devices_box';
  static const _roomsBox = 'rooms_box';
  static const _scenesBox = 'scenes_box';
  static const _automationsBox = 'automations_box';
  static const _userBox = 'user_box';

  /// 初始化 Hive（僅需呼叫一次）
  ///
  /// 返回:
  /// - [Result.ok] 當初始化成功時
  /// - [Result.error] 當初始化失敗時
  Future<Result<void>> init() async {
    try {
      await Hive.initFlutter();
      await Future.wait([
        Hive.openBox<Map>(_devicesBox),
        Hive.openBox<Map>(_roomsBox),
        Hive.openBox<Map>(_scenesBox),
        Hive.openBox<Map>(_automationsBox),
        Hive.openBox<Map>(_userBox),
      ]);
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('初始化 Hive 失敗: $e'));
    }
  }

  // ============== Device ==============

  /// 儲存設備列表
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveDevices(List<Device> devices) async {
    try {
      final box = Hive.box<Map>(_devicesBox);
      final dtos = DeviceMapper.fromDomainList(devices);
      await box.put('list', {'items': dtos.map((e) => e.toJson()).toList()});
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存設備到 Hive 失敗: $e'));
    }
  }

  /// 讀取設備列表
  ///
  /// 返回:
  /// - [Result.ok] 包含設備列表
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Device>>> getDevices() async {
    try {
      final box = Hive.box<Map>(_devicesBox);
      final data = box.get('list');
      if (data == null) return const Result.ok([]);
      final raw = (data['items'] as List<dynamic>?) ?? [];
      final dtos = raw.map((json) => DeviceDto.fromJson(_asMap(json))).toList();
      return Result.ok(DeviceMapper.toDomainList(dtos));
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取設備從 Hive 失敗: $e'));
    }
  }

  // ============== Room ==============

  /// 儲存房間列表
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveRooms(List<Room> rooms) async {
    try {
      final box = Hive.box<Map>(_roomsBox);
      final dtos = RoomMapper.fromDomainList(rooms);
      await box.put('list', {'items': dtos.map((e) => e.toJson()).toList()});
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存房間到 Hive 失敗: $e'));
    }
  }

  /// 讀取房間列表
  ///
  /// 返回:
  /// - [Result.ok] 包含房間列表
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Room>>> getRooms() async {
    try {
      final box = Hive.box<Map>(_roomsBox);
      final data = box.get('list');
      if (data == null) return const Result.ok([]);
      final raw = (data['items'] as List<dynamic>?) ?? [];
      final dtos = raw.map((json) => RoomDto.fromJson(_asMap(json))).toList();
      return Result.ok(RoomMapper.toDomainList(dtos));
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取房間從 Hive 失敗: $e'));
    }
  }

  // ============== Scene ==============

  /// 儲存場景列表
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveScenes(List<Scene> scenes) async {
    try {
      final box = Hive.box<Map>(_scenesBox);
      final dtos = SceneMapper.fromDomainList(scenes);
      await box.put('list', {'items': dtos.map((e) => e.toJson()).toList()});
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存場景到 Hive 失敗: $e'));
    }
  }

  /// 讀取場景列表
  ///
  /// 返回:
  /// - [Result.ok] 包含場景列表
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Scene>>> getScenes() async {
    try {
      final box = Hive.box<Map>(_scenesBox);
      final data = box.get('list');
      if (data == null) return const Result.ok([]);
      final raw = (data['items'] as List<dynamic>?) ?? [];
      final dtos = raw.map((json) => SceneDto.fromJson(_asMap(json))).toList();
      return Result.ok(SceneMapper.toDomainList(dtos));
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取場景從 Hive 失敗: $e'));
    }
  }

  // ============== Automation ==============

  /// 儲存自動化列表
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveAutomations(List<Automation> automations) async {
    try {
      final box = Hive.box<Map>(_automationsBox);
      final dtos = AutomationMapper.fromDomainList(automations);
      await box.put('list', {'items': dtos.map((e) => e.toJson()).toList()});
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存自動化到 Hive 失敗: $e'));
    }
  }

  /// 讀取自動化列表
  ///
  /// 返回:
  /// - [Result.ok] 包含自動化列表
  /// - [Result.error] 當讀取失敗時
  Future<Result<List<Automation>>> getAutomations() async {
    try {
      final box = Hive.box<Map>(_automationsBox);
      final data = box.get('list');
      if (data == null) return const Result.ok([]);
      final raw = (data['items'] as List<dynamic>?) ?? [];
      final dtos = raw
          .map((json) => AutomationDto.fromJson(_asMap(json)))
          .toList();
      return Result.ok(AutomationMapper.toDomainList(dtos));
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取自動化從 Hive 失敗: $e'));
    }
  }

  // ============== User ==============

  /// 儲存使用者資料
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  Future<Result<void>> saveUser(User user) async {
    try {
      final box = Hive.box<Map>(_userBox);
      final dto = UserMapper.fromDomain(user);
      await box.put('current', dto.toJson());
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存使用者到 Hive 失敗: $e'));
    }
  }

  /// 讀取使用者資料
  ///
  /// 返回:
  /// - [Result.ok] 包含使用者資料
  /// - [Result.error] 包含 NotFoundException 當找不到時
  Future<Result<User>> getUser() async {
    try {
      final box = Hive.box<Map>(_userBox);
      final data = box.get('current');
      if (data == null) {
        return const Result.error(NotFoundException('未找到使用者資料'));
      }
      final dto = UserDto.fromJson(_asMap(data));
      return Result.ok(UserMapper.toDomain(dto));
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取使用者從 Hive 失敗: $e'));
    }
  }

  // ============== Helpers ==============

  Map<String, dynamic> _asMap(dynamic json) {
    if (json is Map<String, dynamic>) return json;
    if (json is Map) {
      return json.map((key, value) => MapEntry(key.toString(), value));
    }
    if (json is String) {
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      return decoded;
    }
    return <String, dynamic>{};
  }
}
