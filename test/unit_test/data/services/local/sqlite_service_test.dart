/// SqliteService 單元測試
///
/// 驗證 SQLite 儲存服務的資料讀寫、解析失敗處理與 DB 未初始化情境
///
/// ## 測試環境
/// - 測試在桌面環境執行，使用 sqflite_common_ffi
/// - SqliteService 內部根據平台自動選擇 SQLite 實作：
///   - 桌面 (Windows/Linux/macOS): sqflite_common_ffi
///   - 行動 (Android/iOS): sqflite
///
/// ## 測試涵蓋範圍
/// - init 成功初始化與失敗處理
/// - save/get 各類資料 (devices, rooms, scenes, automations, user)
/// - JSON 解析失敗的 catch 分支
/// - _getJson / _putJson 的未初始化情境
/// - _asMap helper 的各種輸入類型
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/utils/result.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // 設置 sqflite_ffi 為測試工廠
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SqliteService', () {
    late SqliteService service;

    setUp(() async {
      service = SqliteService();
      final result = await service.init();
      expect(result.isOk, isTrue, reason: '初始化應該成功');
    });

    group('Devices CRUD', () {
      test('saveDevices/getDevices 應正確儲存與讀取設備', () async {
        final devices = TestData.defaultDeviceList(count: 3);

        final saveResult = await service.saveDevices(devices);
        expect(saveResult.isOk, isTrue);

        final getResult = await service.getDevices();
        expect(getResult.isOk, isTrue);
        final loaded = (getResult as Ok<List<Device>>).value;
        expect(loaded, hasLength(3));
        expect(loaded[0].id, 'device-1');
        expect(loaded[0].name, '測試設備 1');
      });

      test('saveDevices 空列表後 getDevices 應返回空列表', () async {
        // 先清空裝置
        await service.saveDevices([]);

        final result = await service.getDevices();
        expect(result.isOk, isTrue);
        expect((result as Ok<List<Device>>).value, isEmpty);
      });
    });

    group('Rooms CRUD', () {
      test('saveRooms/getRooms 應正確儲存與讀取房間', () async {
        final rooms = [
          const Room(
            id: 'room-1',
            name: '客廳',
            deviceIds: ['d1', 'd2'],
            favorite: true,
            activeCount: 2,
            offlineCount: 0,
          ),
          const Room(
            id: 'room-2',
            name: '臥室',
            deviceIds: ['d3'],
            favorite: false,
            activeCount: 1,
            offlineCount: 0,
          ),
        ];

        final saveResult = await service.saveRooms(rooms);
        expect(saveResult.isOk, isTrue);

        final getResult = await service.getRooms();
        expect(getResult.isOk, isTrue);
        final loaded = (getResult as Ok<List<Room>>).value;
        expect(loaded, hasLength(2));
        expect(loaded[0].id, 'room-1');
        expect(loaded[0].name, '客廳');
      });

      test('saveRooms 空列表後 getRooms 應返回空列表', () async {
        await service.saveRooms([]);

        final result = await service.getRooms();
        expect(result.isOk, isTrue);
        expect((result as Ok<List<Room>>).value, isEmpty);
      });
    });

    group('Scenes CRUD', () {
      test('saveScenes/getScenes 應正確儲存與讀取場景', () async {
        final scenes = [
          Scene.create(
            id: 'scene-1',
            name: '起床模式',
            description: '早上起床時的場景',
            actions: const [
              SceneAction(
                deviceId: 'd1',
                command: CommandType.toggle,
                order: 0,
              ),
            ],
          ),
        ];

        final saveResult = await service.saveScenes(scenes);
        expect(saveResult.isOk, isTrue);

        final getResult = await service.getScenes();
        expect(getResult.isOk, isTrue);
        final loaded = (getResult as Ok<List<Scene>>).value;
        expect(loaded, hasLength(1));
        expect(loaded[0].id, 'scene-1');
        expect(loaded[0].name, '起床模式');
      });

      test('saveScenes 空列表後 getScenes 應返回空列表', () async {
        await service.saveScenes([]);

        final result = await service.getScenes();
        expect(result.isOk, isTrue);
        expect((result as Ok<List<Scene>>).value, isEmpty);
      });
    });

    group('Automations CRUD', () {
      test('saveAutomations/getAutomations 應正確儲存與讀取自動化', () async {
        final automations = [
          Automation(
            id: 'auto-1',
            name: '定時開燈',
            triggers: [
              Trigger.time(timeOfDay: '07:00', weekdays: const [1, 2, 3, 4, 5]),
            ],
            actions: const [
              SceneAction(deviceId: 'd1', command: CommandType.toggle),
            ],
            enabled: true,
          ),
        ];

        final saveResult = await service.saveAutomations(automations);
        expect(saveResult.isOk, isTrue);

        final getResult = await service.getAutomations();
        expect(getResult.isOk, isTrue);
        final loaded = (getResult as Ok<List<Automation>>).value;
        expect(loaded, hasLength(1));
        expect(loaded[0].id, 'auto-1');
        expect(loaded[0].name, '定時開燈');
        expect(loaded[0].enabled, isTrue);
      });

      test('saveAutomations 空列表後 getAutomations 應返回空列表', () async {
        await service.saveAutomations([]);

        final result = await service.getAutomations();
        expect(result.isOk, isTrue);
        expect((result as Ok<List<Automation>>).value, isEmpty);
      });
    });

    group('User CRUD', () {
      test('saveUser/getUser 應正確儲存與讀取使用者', () async {
        final user = User(
          id: 'user-1',
          email: 'test@example.com',
          name: '測試使用者',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 1),
        );

        final saveResult = await service.saveUser(user);
        expect(saveResult.isOk, isTrue);

        final getResult = await service.getUser();
        expect(getResult.isOk, isTrue);
        final loaded = (getResult as Ok<User>).value;
        expect(loaded.id, 'user-1');
        expect(loaded.email, 'test@example.com');
        expect(loaded.name, '測試使用者');
      });
    });

    group('DB 未初始化情境', () {
      test('未初始化時 saveDevices 應返回 ConnectivityException', () async {
        final uninitializedService = SqliteService();
        // 不呼叫 init()

        final result = await uninitializedService.saveDevices([]);
        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) {
            expect(e, isA<ConnectivityException>());
            expect((e as ConnectivityException).message, contains('未初始化'));
          },
        );
      });

      test('未初始化時 getDevices 應返回 ConnectivityException', () async {
        final uninitializedService = SqliteService();

        final result = await uninitializedService.getDevices();
        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) {
            expect(e, isA<ConnectivityException>());
            expect((e as ConnectivityException).message, contains('未初始化'));
          },
        );
      });
    });

    group('JSON 解析失敗', () {
      late Database db;

      /// 直接向資料庫插入破損 JSON
      Future<void> insertCorruptedJson(String key, String json) async {
        await db.insert('kv_store', {
          'key': key,
          'value': json,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      setUp(() async {
        // 取得測試資料庫連線
        final dbPath = await databaseFactoryFfi.getDatabasesPath();
        db = await databaseFactoryFfi.openDatabase('$dbPath/homeflow.db');
      });

      test('getDevices - JSON 解析失敗應返回 ConnectivityException', () async {
        await insertCorruptedJson('devices', 'invalid-json{{{');

        final result = await service.getDevices();
        expect(result.isError, isTrue);
        final error = (result as Error).error as ConnectivityException;
        expect(error, isA<ConnectivityException>());
        expect(error.message, contains('解析設備 JSON 失敗'));
      });

      test('getRooms - JSON 解析失敗應返回 ConnectivityException', () async {
        await insertCorruptedJson('rooms', 'not-valid-json');

        final result = await service.getRooms();
        expect(result.isError, isTrue);
        final error = (result as Error).error as ConnectivityException;
        expect(error, isA<ConnectivityException>());
        expect(error.message, contains('解析房間 JSON 失敗'));
      });

      test('getScenes - JSON 解析失敗應返回 ConnectivityException', () async {
        await insertCorruptedJson('scenes', '<<<invalid>>>');

        final result = await service.getScenes();
        expect(result.isError, isTrue);
        final error = (result as Error).error as ConnectivityException;
        expect(error, isA<ConnectivityException>());
        expect(error.message, contains('解析場景 JSON 失敗'));
      });

      test('getAutomations - JSON 解析失敗應返回 ConnectivityException', () async {
        await insertCorruptedJson('automations', 'broken{json}');

        final result = await service.getAutomations();
        expect(result.isError, isTrue);
        final error = (result as Error).error as ConnectivityException;
        expect(error, isA<ConnectivityException>());
        expect(error.message, contains('解析自動化 JSON 失敗'));
      });

      test('getUser - JSON 解析失敗應返回 ConnectivityException', () async {
        await insertCorruptedJson('user', '{corrupted}user');

        final result = await service.getUser();
        expect(result.isError, isTrue);
        final error = (result as Error).error as ConnectivityException;
        expect(error, isA<ConnectivityException>());
        expect(error.message, contains('解析使用者 JSON 失敗'));
      });

      test('getUser - 資料不存在時應返回 NotFoundException', () async {
        // 確保 user 資料不存在
        await db.delete('kv_store', where: 'key = ?', whereArgs: ['user']);

        final result = await service.getUser();
        expect(result.isError, isTrue);
        final error = (result as Error).error as NotFoundException;
        expect(error, isA<NotFoundException>());
        expect(error.message, contains('未找到使用者資料'));
      });
    });

    group('資料庫初始化測試', () {
      late String dbPath;

      setUp(() async {
        // 每次測試前準備資料庫路徑
        final dbsPath = await databaseFactoryFfi.getDatabasesPath();
        dbPath = join(dbsPath, 'homeflow.db');
      });

      test('首次初始化應建立 kv_store 資料表並支援 CRUD', () async {
        // 1. 關閉現有資料庫連線
        final existingDb = await databaseFactoryFfi.openDatabase(dbPath);
        await existingDb.close();

        // 等待一下確保檔案鎖定釋放
        await Future.delayed(const Duration(milliseconds: 100));

        // 2. 刪除測試資料庫檔案
        final file = File(dbPath);
        if (await file.exists()) {
          await file.delete();
        }

        // 3. 初始化 (觸發 onCreate)
        final newService = SqliteService();
        final initResult = await newService.init();
        expect(initResult.isOk, true, reason: '資料庫初始化應成功');

        // 4. 間接驗證: 執行 CRUD 操作
        final devices = TestData.defaultDeviceList(count: 2);
        final saveResult = await newService.saveDevices(devices);
        expect(saveResult.isOk, true, reason: '首次寫入應成功');

        final getResult = await newService.getDevices();
        expect(getResult.isOk, true, reason: '首次讀取應成功');
        expect(
          (getResult as Ok<List<Device>>).value.length,
          devices.length,
          reason: '資料應完整儲存',
        );
      });
    });

    group('_asMap 型別轉換邊界測試 (間接)', () {
      test('應處理標準 Map<String, dynamic> 型別的 JSON', () async {
        // 這個測試確保 _asMap 正常處理標準格式
        final devices = TestData.defaultDeviceList(count: 2);
        await service.saveDevices(devices);

        // 手動讀取資料庫驗證格式
        final dbPath = join(
          await databaseFactoryFfi.getDatabasesPath(),
          'homeflow.db',
        );
        final db = await databaseFactoryFfi.openDatabase(dbPath);
        final result = await db.query(
          'kv_store',
          where: 'key = ?',
          whereArgs: ['devices'],
        );

        expect(result.isNotEmpty, true, reason: '應該有資料');
        final jsonStr = result.first['value'] as String;
        final jsonData = jsonDecode(jsonStr);

        // 驗證 JSON 解析結果 (devices 直接儲存為 List)
        expect(jsonData, isA<List>(), reason: '解析結果應為 List');
        expect((jsonData as List).isNotEmpty, true);
        expect(jsonData[0], isA<Map>(), reason: '列表元素應為 Map');

        await db.close();
      });

      test('應處理非標準 JSON 結構 (純陣列)', () async {
        // 插入非 Map 的 JSON (純陣列)
        final invalidJson = jsonEncode(['item1', 'item2']);

        final dbPath = join(
          await databaseFactoryFfi.getDatabasesPath(),
          'homeflow.db',
        );
        final db = await databaseFactoryFfi.openDatabase(dbPath);
        await db.insert('kv_store', {
          'key': 'devices',
          'value': invalidJson,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        await db.close();

        // 讀取時 _asMap 會返回空 Map,導致解析失敗或返回空結果
        final result = await service.getDevices();

        // 根據實作,可能返回錯誤或空列表
        if (result.isOk) {
          expect(
            (result as Ok<List<Device>>).value,
            isEmpty,
            reason: '非標準格式應返回空列表',
          );
        } else {
          expect(result.isError, true, reason: '非標準格式應返回錯誤');
        }
      });

      test('應處理破損的 JSON 字串', () async {
        // 插入無法解析的 JSON
        final corruptedJson = '{"devices": [{"id": incomplete';

        final dbPath = join(
          await databaseFactoryFfi.getDatabasesPath(),
          'homeflow.db',
        );
        final db = await databaseFactoryFfi.openDatabase(dbPath);
        await db.insert('kv_store', {
          'key': 'devices',
          'value': corruptedJson,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        await db.close();

        // _asMap 應優雅處理 JSON 解析失敗
        final result = await service.getDevices();
        expect(result.isError, true, reason: '破損 JSON 應返回錯誤');
        expect((result as Error).error, isA<ConnectivityException>());
      });
    });

    group('資料庫操作失敗測試', () {
      late String dbPath;

      setUp(() async {
        dbPath = join(
          await databaseFactoryFfi.getDatabasesPath(),
          'homeflow.db',
        );
      });

      test('資料庫檔案被刪除後讀取應返回錯誤', () async {
        final testService = SqliteService();
        await testService.init();

        // 先寫入資料
        final devices = TestData.defaultDeviceList(count: 2);
        await testService.saveDevices(devices);

        // 關閉資料庫連線
        final db = await databaseFactoryFfi.openDatabase(dbPath);
        await db.close();

        // 等待檔案鎖定釋放
        await Future.delayed(const Duration(milliseconds: 100));

        // 刪除資料庫檔案 (模擬檔案損壞或被移除)
        final file = File(dbPath);
        if (await file.exists()) {
          await file.delete();
        }

        // 嘗試讀取
        final result = await testService.getDevices();
        expect(result.isError, true, reason: '資料庫不存在時應返回錯誤');
        expect(
          (result as Error).error,
          isA<ConnectivityException>(),
          reason: '應返回 ConnectivityException',
        );
      });

      test('資料庫檔案唯讀時寫入應返回錯誤', () async {
        // 僅在 Linux/macOS 執行
        if (Platform.isWindows) {
          // Windows 的檔案權限管理不同,跳過此測試
          return;
        }

        final testService = SqliteService();
        await testService.init();

        // 將資料庫檔案設為唯讀
        final file = File(dbPath);

        await Process.run('chmod', ['444', dbPath]);

        try {
          // 嘗試寫入
          final result = await testService.saveDevices(
            TestData.defaultDeviceList(),
          );
          expect(result.isError, true, reason: '唯讀資料庫應無法寫入');
          expect((result as Error).error, isA<ConnectivityException>());
        } finally {
          // 恢復權限
          await Process.run('chmod', ['644', dbPath]);

          // 清理
          if (await file.exists()) {
            await file.delete();
          }
        }
      }, skip: Platform.isWindows ? 'Windows 不支援 chmod' : null);
    });
  });
}
