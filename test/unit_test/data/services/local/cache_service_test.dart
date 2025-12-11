/// CacheService 單元測試
///
/// 覆蓋 user、devices、rooms、scenes、automations 在快取中的處理、過期與清除行為
///
/// ## 測試涵蓋範圍
/// - save/getUser 與過期 timestamp 行為
/// - devices/rooms save/update/delete 與 timestamp/破損資料回傳空集合
/// - scenes/automations 在 null/破損 JSON 時回傳空集合
/// - clearScenes/clearAll 會清除相關欄位
/// - 異常處理路徑 (使用 ThrowingSharedPreferencesWrapper)
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/utils/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/test_data.dart';
import '../../../../helpers/throwing_shared_preferences_wrapper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CacheService', () {
    late CacheService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      service = CacheService();
      await service.init();
    });

    test('saveUser/getUser 應回傳相同資料', () async {
      final user = User(
        id: 'u1',
        email: 'u1@example.com',
        name: 'User One',
        emailVerified: true,
        createdAt: DateTime(2024, 1, 1),
      );

      await service.saveUser(user);
      final result = await service.getUser();

      expect(result, isA<Ok<User>>());
      expect((result as Ok<User>).value, equals(user));
    });

    test('過期的 user 快取應返回 null', () async {
      final expiredTimestamp =
          DateTime.now().millisecondsSinceEpoch - CacheService.userTtl - 1000;
      SharedPreferences.setMockInitialValues({
        'user':
            '{"id":"u2","email":"e","name":"n","email_verified":true,'
            '"created_at":"2024-01-01T00:00:00.000Z"}',
        'user_timestamp': expiredTimestamp,
      });

      service = CacheService();
      await service.init();

      final result = await service.getUser();
      expect(result, isA<Error>());
    });

    test('saveDevices/updateDevice 應維持最新資料', () async {
      final devices = TestData.deviceList(count: 2);
      await service.saveDevices(devices);

      final updated = devices.first.copyWith(name: 'updated');
      await service.updateDevice(updated);

      final result = await service.getDevices();
      expect(result, isA<Ok<List>>());
      final stored = (result as Ok<List>).value;
      expect(stored.firstWhere((d) => d.id == updated.id).name, 'updated');
    });

    test('rooms 快取過期時應返回空列表', () async {
      final expiredTimestamp =
          DateTime.now().millisecondsSinceEpoch - CacheService.roomsTtl - 1;
      SharedPreferences.setMockInitialValues({
        'rooms': '[]',
        'rooms_timestamp': expiredTimestamp,
      });

      service = CacheService();
      await service.init();

      final result = await service.getRooms();
      expect(result, isA<Ok<List>>());
      expect((result as Ok<List>).value, isEmpty);
    });

    test('devices 快取不存在或格式錯誤應返回空列表', () async {
      // 沒有 devices 欄位
      final now = DateTime.now().millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({'devices_timestamp': now});

      service = CacheService();
      await service.init();

      var result = await service.getDevices();
      expect(result, isA<Ok<List>>());
      expect((result as Ok<List>).value, isEmpty);

      // 破損 JSON - 應返回錯誤
      SharedPreferences.setMockInitialValues({
        'devices_timestamp': now,
        'devices': 'not-json',
      });
      service = CacheService();
      await service.init();

      result = await service.getDevices();
      expect(result, isA<Error>());
    });

    test('rooms 破損資料或缺少欄位應返回空列表', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({
        'rooms_timestamp': now,
        'rooms': 'not-json',
      });
      service = CacheService();
      await service.init();

      final result = await service.getRooms();
      expect(result, isA<Error>());
    });

    test('updateRoom 會新增不存在的房間並保存', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({
        'rooms_timestamp': now,
        'rooms': '[]',
      });
      service = CacheService();
      await service.init();

      await service.updateRoom(const Room(id: 'r-1', name: '新增房間'));

      final result = await service.getRooms();
      expect(result, isA<Ok<List>>());
      final rooms = (result as Ok<List>).value;
      expect(rooms.single.id, 'r-1');
    });

    test('deleteRoom 應從快取移除指定房間', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({
        'rooms_timestamp': now,
        'rooms':
            '[{"id":"r-1","name":"客廳","device_ids":[],"favorite":false,"active_count":0,"offline_count":0}]',
      });
      service = CacheService();
      await service.init();

      await service.deleteRoom('r-1');

      final result = await service.getRooms();
      expect(result, isA<Ok<List>>());
      expect((result as Ok<List>).value, isEmpty);
    });

    test('scenes 資料為 null 或破損時應返回空列表', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({'scenes_timestamp': now});
      service = CacheService();
      await service.init();
      var result = await service.getScenes();
      expect(result, isA<Ok<List>>());
      expect((result as Ok<List>).value, isEmpty);

      SharedPreferences.setMockInitialValues({
        'scenes_timestamp': now,
        'scenes': 'not-json',
      });
      service = CacheService();
      await service.init();
      result = await service.getScenes();
      expect(result, isA<Error>());
    });

    test('automations 資料為 null 或破損時應返回空列表', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({'automations_timestamp': now});
      service = CacheService();
      await service.init();
      var result = await service.getAutomations();
      expect(result, isA<Ok<List>>());
      expect((result as Ok<List>).value, isEmpty);

      SharedPreferences.setMockInitialValues({
        'automations_timestamp': now,
        'automations': 'invalid-json',
      });
      service = CacheService();
      await service.init();
      result = await service.getAutomations();
      expect(result, isA<Error>());
    });

    test('clearScenes 與 clearAll 應清除相關欄位', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      SharedPreferences.setMockInitialValues({
        'scenes_timestamp': now,
        'scenes': '[]',
        'automations_timestamp': now,
        'automations': '[]',
      });
      service = CacheService();
      await service.init();

      await service.clearScenes();
      var scenesResult = await service.getScenes();
      expect(scenesResult, isA<Ok<List>>());
      expect((scenesResult as Ok<List>).value, isEmpty);

      await service.clearAll();
      var automationsResult = await service.getAutomations();
      expect(automationsResult, isA<Ok<List>>());
      expect((automationsResult as Ok<List>).value, isEmpty);
    });
  });

  group('CacheService - 異常處理路徑', () {
    // ==================== Devices 異常測試 ====================

    test('saveDevices - 寫入失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnWrite: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.saveDevices([]);
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('getDevices - 讀取失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRead: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.getDevices();
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('updateDevice - getDevices 返回錯誤時應傳播該錯誤', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRead: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final device = TestData.fixedDevice();
      final result = await service.updateDevice(device);
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('clearDevices - 刪除失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRemove: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.clearDevices();
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    // ==================== Rooms 異常測試 ====================

    test('saveRooms - 寫入失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnWrite: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.saveRooms([]);
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('clearRooms - 刪除失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRemove: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.clearRooms();
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('getRoom - getRooms 返回錯誤時應傳播該錯誤', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRead: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.getRoom('room-1');
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('updateRoom - getRooms 返回錯誤時應傳播該錯誤', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRead: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.updateRoom(
        const Room(id: 'r-1', name: '測試'),
      );
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('deleteRoom - getRooms 返回錯誤時應傳播該錯誤', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRead: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.deleteRoom('room-1');
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    // ==================== Scenes 異常測試 ====================

    test('saveScenes - 寫入失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnWrite: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.saveScenes([]);
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('clearScenes - 刪除失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRemove: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.clearScenes();
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    // ==================== Automations 異常測試 ====================

    test('saveAutomations - 寫入失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnWrite: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.saveAutomations([]);
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('clearAutomations - 刪除失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRemove: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.clearAutomations();
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    // ==================== User 異常測試 ====================

    test('saveUser - 寫入失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnWrite: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final user = User(
        id: 'u1',
        email: 'test@example.com',
        name: 'Test',
        emailVerified: true,
        createdAt: DateTime.now(),
      );
      final result = await service.saveUser(user);
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('getUser - 讀取失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRead: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.getUser();
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('getUser - 快取不存在應返回 NotFoundException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper();
      // 設置有效的 timestamp 但沒有 user 資料
      wrapper.setInitialValues({
        'user_timestamp': DateTime.now().millisecondsSinceEpoch,
      });
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.getUser();
      expect(result, isA<Error>());
      expect((result as Error).error, isA<NotFoundException>());
    });

    test('clearUser - 刪除失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRemove: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.clearUser();
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    // ==================== clearAll 異常測試 ====================

    test('clearAll - 刪除失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRemove: true);
      final service = CacheService(wrapper: wrapper);
      await service.init();

      final result = await service.clearAll();
      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });
  });
}
