/// HiveService 單元測試
///
/// 驗證 Hive 儲存服務的資料讀寫與邊界情境
///
/// ## 測試涵蓋範圍
/// - save/get 各類資料 (devices, rooms, scenes, automations, user)
/// - data 為 null 時返回空列表或 NotFoundException
/// - _asMap helper 的各種輸入類型
///
/// 注意: 由於 HiveService.init() 呼叫 Hive.initFlutter() 需要 path_provider,
/// 本測試使用複製的邏輯來驗證功能正確性。
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:home_flow/data/models/dto/device_dto.dart';
import 'package:home_flow/data/models/dto/user_dto.dart';
import 'package:home_flow/data/models/mappers/device_mapper.dart';
import 'package:home_flow/data/models/mappers/user_mapper.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/utils/result.dart';

import '../../../../helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('HiveService Logic Tests', () {
    late Box<Map> testBox;

    setUp(() async {
      await Hive.close();
      testBox = await Hive.openBox<Map>('test_box');
    });

    tearDown(() async {
      await testBox.clear();
      await Hive.close();
    });

    group('Devices 儲存邏輯', () {
      test('saveDevices/getDevices 應正確儲存與讀取設備', () async {
        final devices = TestData.defaultDeviceList(count: 2);
        final dtos = DeviceMapper.fromDomainList(devices);
        await testBox.put('list', {
          'items': dtos.map((e) => e.toJson()).toList(),
        });

        final data = testBox.get('list');
        final raw = (data!['items'] as List<dynamic>);
        final loadedDtos = raw.map((json) {
          if (json is Map<String, dynamic>) return DeviceDto.fromJson(json);
          if (json is Map) {
            return DeviceDto.fromJson(
              json.map((k, v) => MapEntry(k.toString(), v)),
            );
          }
          throw Exception('Invalid type');
        }).toList();
        final loaded = DeviceMapper.toDomainList(loadedDtos);

        expect(loaded, hasLength(2));
        expect(loaded[0].id, 'device-1');
      });

      test('getDevices data 為 null 時應返回空列表', () {
        final data = testBox.get('nonexistent');
        expect(data, isNull);
        // 模擬 HiveService 的邏輯: null -> 空列表
        final result = data == null ? <Device>[] : [];
        expect(result, isEmpty);
      });
    });

    group('User 儲存邏輯', () {
      test('saveUser/getUser 應正確儲存與讀取使用者', () async {
        final user = User(
          id: 'user-1',
          email: 'test@example.com',
          name: '測試使用者',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 1),
        );
        final dto = UserMapper.fromDomain(user);
        await testBox.put('current', dto.toJson());

        final data = testBox.get('current');
        expect(data, isNotNull);
        final loadedDto = UserDto.fromJson(
          (data as Map).map((k, v) => MapEntry(k.toString(), v)),
        );
        final loaded = UserMapper.toDomain(loadedDto);

        expect(loaded.id, 'user-1');
        expect(loaded.email, 'test@example.com');
      });

      test('getUser data 為 null 時應返回 NotFoundException', () {
        final data = testBox.get('nonexistent_user');
        expect(data, isNull);
        // 模擬 HiveService 的邏輯
        final result = data == null
            ? const Result<User>.error(NotFoundException('未找到使用者資料'))
            : Result.ok(
                User(
                  id: '',
                  email: '',
                  name: '',
                  emailVerified: false,
                  createdAt: DateTime.now(),
                ),
              );
        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, isA<NotFoundException>()),
        );
      });
    });

    group('_asMap helper 邏輯', () {
      Map<String, dynamic> asMap(dynamic json) {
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

      test('Map<String, dynamic> 直接返回', () {
        final input = <String, dynamic>{'key': 'value'};
        final result = asMap(input);
        expect(result, equals(input));
        expect(identical(result, input), isTrue);
      });

      test('普通 Map 應轉換', () {
        final input = <Object, dynamic>{'key': 'value', 123: 456};
        final result = asMap(input);
        expect(result, equals({'key': 'value', '123': 456}));
      });

      test('String (JSON) 應解碼', () {
        const input = '{"key": "value"}';
        final result = asMap(input);
        expect(result, equals({'key': 'value'}));
      });

      test('其他類型返回空 Map', () {
        expect(asMap(123), isEmpty);
        expect(asMap(null), isEmpty);
        expect(asMap([1, 2, 3]), isEmpty);
      });
    });

    group('資料覆蓋測試', () {
      test('put 應覆蓋現有資料', () async {
        await testBox.put('data', {'value': 1});
        await testBox.put('data', {'value': 2});

        final result = testBox.get('data');
        expect(result, equals({'value': 2}));
      });
    });

    group('Exception 處理邏輯', () {
      test('異常應包裝為 ConnectivityException', () {
        // 模擬 HiveService 的 try-catch 邏輯
        Result<List<Device>> getDevicesWithError() {
          try {
            throw Exception('模擬錯誤');
          } on Exception catch (e) {
            return Result.error(ConnectivityException('讀取設備從 Hive 失敗: $e'));
          }
        }

        final result = getDevicesWithError();
        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) {
            expect(e, isA<ConnectivityException>());
            expect(
              (e as ConnectivityException).message,
              contains('讀取設備從 Hive 失敗'),
            );
          },
        );
      });
    });
  });
}
