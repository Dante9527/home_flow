/// CacheService 集合快取測試
///
/// 驗證各集合 (devices/rooms/scenes/automations) 的儲存、更新、過期與清除邏輯
///
/// ## 測試涵蓋範圍
/// - devices 保存/更新/clear 與 timestamp 過期判斷
/// - rooms save/get/update/clear 與 timestamp/空資料處理
/// - scenes/automations 序列化還原、過期與 json 錯誤處理
/// - clearAll 會清除所有集合與時間戳
/// - 損毀或過期資料應回傳空列表
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/utils/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CacheService - 集合快取', () {
    late CacheService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      service = CacheService();
      await service.init();
    });

    group('Devices', () {
      test('saveDevices/getDevices 應保存資料與時間戳', () async {
        final devices = TestData.deviceList(count: 2);

        await service.saveDevices(devices);
        final result = await service.getDevices();
        final prefs = await SharedPreferences.getInstance();

        expect(result, isA<Ok<List>>());
        final stored = (result as Ok<List>).value;
        expect(stored, hasLength(2));
        expect(stored.first.id, devices.first.id);
        expect(prefs.getInt('devices_timestamp'), isNotNull);
      });

      test('過期 devices 快取應返回空列表', () async {
        final expired =
            DateTime.now().millisecondsSinceEpoch - CacheService.devicesTtl - 1;
        SharedPreferences.setMockInitialValues({
          'devices': '[]',
          'devices_timestamp': expired,
        });

        service = CacheService();
        await service.init();

        final result = await service.getDevices();
        expect(result, isA<Ok<List>>());
        expect((result as Ok<List>).value, isEmpty);
      });

      test('getDevice 找不到應返回 null，更新不存在的設備會追加', () async {
        final device = TestData.fixedDevice();

        final notFoundResult = await service.getDevice(device.id);
        expect(notFoundResult, isA<Error>());

        // 先保存一個空的可變列表,避免不可變列表問題
        await service.saveDevices([]);

        await service.updateDevice(device);
        final loadedResult = await service.getDevice(device.id);

        expect(loadedResult, isA<Ok>());
        expect((loadedResult as Ok).value.name, device.name);
      });

      test('clearDevices 應移除設備相關欄位', () async {
        await service.saveDevices(TestData.deviceList(count: 1));
        await service.clearDevices();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('devices'), isNull);
        expect(prefs.getInt('devices_timestamp'), isNull);
      });
    });

    group('Rooms', () {
      test('saveRooms/getRoom/updateRoom 應維持最新資料', () async {
        final rooms = TestData.roomList(count: 1);
        final target = rooms.first;
        await service.saveRooms(rooms);

        final getResult = await service.getRoom(target.id);
        expect(getResult, isA<Ok>());

        final updated = Room(
          id: target.id,
          name: 'updated-name',
          deviceIds: target.deviceIds,
          favorite: !target.favorite,
          iconKey: target.iconKey,
          activeCount: target.activeCount,
          offlineCount: target.offlineCount,
        );

        await service.updateRoom(updated);
        final storedResult = await service.getRoom(target.id);

        expect(storedResult, isA<Ok>());
        final stored = (storedResult as Ok).value;
        expect(stored.name, 'updated-name');
        expect(stored.favorite, updated.favorite);
      });

      test('過期 rooms/清除快取應回傳空集合', () async {
        final expired =
            DateTime.now().millisecondsSinceEpoch - CacheService.roomsTtl - 1;
        SharedPreferences.setMockInitialValues({
          'rooms': '[]',
          'rooms_timestamp': expired,
        });

        service = CacheService();
        await service.init();

        final result = await service.getRooms();
        expect(result, isA<Ok<List>>());
        expect((result as Ok<List>).value, isEmpty);

        await service.clearRooms();
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('rooms'), isNull);
        expect(prefs.getInt('rooms_timestamp'), isNull);
      });

      test('rooms 快取存在 timestamp 但缺值時回傳空列表', () async {
        final now = DateTime.now().millisecondsSinceEpoch;
        SharedPreferences.setMockInitialValues({'rooms_timestamp': now});

        service = CacheService();
        await service.init();

        final result = await service.getRooms();
        expect(result, isA<Ok<List>>());
        expect((result as Ok<List>).value, isEmpty);
      });
    });

    group('Scenes', () {
      test('saveScenes/getScenes 應保持順序與資料', () async {
        final scenes = TestData.sceneList(count: 2);

        await service.saveScenes(scenes);
        final result = await service.getScenes();

        expect(result, isA<Ok<List>>());
        final stored = (result as Ok<List>).value;
        expect(stored, hasLength(2));
        expect(stored.first.id, scenes.first.id);
        expect(
          stored.first.actions.first.command,
          scenes.first.actions.first.command,
        );
      });

      test('過期或損毀的 scenes 應返回空列表', () async {
        final expired =
            DateTime.now().millisecondsSinceEpoch - CacheService.scenesTtl - 1;
        SharedPreferences.setMockInitialValues({
          'scenes': 'not-json',
          'scenes_timestamp': expired,
        });

        service = CacheService();
        await service.init();

        final result = await service.getScenes();
        expect(result, isA<Ok<List>>());
        expect((result as Ok<List>).value, isEmpty);
      });
    });

    group('Automations', () {
      test('saveAutomations/getAutomations 應序列化完整資料', () async {
        final automations = TestData.automationList(count: 1);

        await service.saveAutomations(automations);
        final result = await service.getAutomations();

        expect(result, isA<Ok<List>>());
        final stored = (result as Ok<List>).value;
        expect(stored, hasLength(1));
        expect(stored.first.name, automations.first.name);
        expect(stored.first.triggers, isA<List<Trigger>>());
      });

      test('automations 過期或 JSON 解析錯誤時回傳空列表', () async {
        final expired =
            DateTime.now().millisecondsSinceEpoch -
            CacheService.automationsTtl -
            1;
        SharedPreferences.setMockInitialValues({
          'automations': '{invalid json]',
          'automations_timestamp': expired,
        });

        service = CacheService();
        await service.init();

        final result = await service.getAutomations();
        expect(result, isA<Ok<List>>());
        expect((result as Ok<List>).value, isEmpty);
      });

      test('clearAutomations 應清除自動化集合與時間戳', () async {
        await service.saveAutomations(TestData.automationList(count: 1));

        await service.clearAutomations();
        final prefs = await SharedPreferences.getInstance();

        expect(prefs.getString('automations'), isNull);
        expect(prefs.getInt('automations_timestamp'), isNull);
      });
    });

    test('clearAll 應清掉所有集合與時間戳', () async {
      final device = TestData.fixedDevice();
      final room = TestData.randomRoom();
      final scene = TestData.randomScene();
      final automation = TestData.randomAutomation();

      await service.saveDevices([device]);
      await service.saveRooms([room]);
      await service.saveScenes([scene]);
      await service.saveAutomations([automation]);

      await service.clearAll();
      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getString('devices'), isNull);
      expect(prefs.getString('rooms'), isNull);
      expect(prefs.getString('scenes'), isNull);
      expect(prefs.getString('automations'), isNull);
      expect(prefs.getInt('devices_timestamp'), isNull);
      expect(prefs.getInt('rooms_timestamp'), isNull);
      expect(prefs.getInt('scenes_timestamp'), isNull);
      expect(prefs.getInt('automations_timestamp'), isNull);
    });

    test('破損 JSON 或過期快取應回傳空列表', () async {
      SharedPreferences.setMockInitialValues({
        'devices': 'not-json',
        'devices_timestamp':
            DateTime.now().millisecondsSinceEpoch - CacheService.devicesTtl - 1,
        'rooms': 'not-json',
        'rooms_timestamp':
            DateTime.now().millisecondsSinceEpoch - CacheService.roomsTtl - 1,
      });

      service = CacheService();
      await service.init();

      final devicesResult = await service.getDevices();
      expect(devicesResult, isA<Ok<List>>());
      expect((devicesResult as Ok<List>).value, isEmpty);

      final roomsResult = await service.getRooms();
      expect(roomsResult, isA<Ok<List>>());
      expect((roomsResult as Ok<List>).value, isEmpty);
    });
  });
}
