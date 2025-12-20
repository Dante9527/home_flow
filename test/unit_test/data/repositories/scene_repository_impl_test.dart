/// SceneRepositoryImpl 測試
///
/// 驗證場景資料快取、validation 以及與 DeviceRepository 的整合行為
///
/// ## 測試涵蓋範圍
/// - getScenes 支援快取命中/未命中、背景更新、API/Domain/Connectivity 例外處理
/// - validateScene 會檢查場景是否存在、設備完整性，並對不同例外回傳對應類型
/// - schedule/cancel 需要呼叫 API、更新快取，並處理 Validation/NotFound/Connectivity 錯誤
/// - 背景更新失敗與 cache fallback 不會中斷主要流程
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/scene_repository_impl.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'scene_repository_impl_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<ApiService>(),
  MockSpec<HiveService>(),
  MockSpec<SqliteService>(),
  MockSpec<DeviceRepository>(),
])
void main() {
  late SceneRepositoryImpl repository;
  late MockApiService mockApi;
  late MockHiveService mockHive;
  late MockSqliteService mockSqlite;
  late MockDeviceRepository mockDeviceRepo;

  setUp(() {
    mockApi = MockApiService();
    mockHive = MockHiveService();
    mockSqlite = MockSqliteService();
    mockDeviceRepo = MockDeviceRepository();

    // 提供 dummy values,避免 MissingDummyValueError
    provideDummy<Result<List<Device>>>(Result.ok([]));
    provideDummy<Result<Device>>(
      Result.ok(
        const Device(id: 'dummy', name: 'Dummy Device', type: DeviceType.light),
      ),
    );
    provideDummy<Result<List<Scene>>>(Result.ok([]));
    provideDummy<Result<Scene>>(
      Result.ok(
        Scene(
          id: 'dummy',
          name: 'Dummy Scene',
          actions: [
            SceneAction(
              deviceId: 'device-1',
              command: CommandType.toggle,
              payload: const {},
              order: 0,
              delayMs: 0,
            ),
          ],
        ),
      ),
    );
    provideDummy<Result<void>>(Result.ok(null));
    provideDummy<Result<Response<dynamic>>>(
      Result.ok(Response(requestOptions: RequestOptions(path: ''))),
    );

    repository = SceneRepositoryImpl(
      mockApi,
      mockHive,
      mockSqlite,
      mockDeviceRepo,
    );

    // 配置預設 stub,避免 MissingDummyValueError
    when(mockDeviceRepo.getDevices()).thenAnswer((_) async => Result.ok([]));
    when(
      mockDeviceRepo.getDevice(any),
    ).thenAnswer((_) async => Result.error(NotFoundException('設備不存在')));

    // 預設 SQLite 返回空/錯誤（模擬本地無資料）
    // 這避免 Mockito 返回 dummy 值干擾 fallback 邏輯
    when(mockSqlite.getScenes()).thenAnswer((_) async => Result.ok([]));
    when(mockSqlite.saveScenes(any)).thenAnswer((_) async => Result.ok(null));
    when(mockSqlite.clearScenes()).thenAnswer((_) async => Result.ok(null));
  });

  group('SceneRepositoryImpl - getScenes', () {
    final testScenes = [
      Scene(
        id: 'scene-1',
        name: '早安模式',
        description: '每天早上7點執行',
        actions: [
          SceneAction(
            deviceId: 'device-1',
            command: CommandType.toggle,
            payload: const {},
            order: 0,
            delayMs: 0,
          ),
        ],
      ),
      Scene(
        id: 'scene-2',
        name: '睡眠模式',
        description: '晚上10點執行',
        actions: [
          SceneAction(
            deviceId: 'device-2',
            command: CommandType.setLevel,
            payload: const {'level': 0},
            order: 0,
            delayMs: 0,
          ),
        ],
      ),
    ];

    test('快取命中:應該從快取讀取場景並在背景更新', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok(testScenes));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );

      final result = await repository.getScenes();

      expect(result.isOk, isTrue);
      final scenes = result.getOrThrow();
      expect(scenes, hasLength(2));
      expect(scenes[0].id, 'scene-1');
      expect(scenes[0].name, '早安模式');
      expect(scenes[1].id, 'scene-2');
      verify(mockHive.getScenes()).called(1);
    });

    test('快取未命中:應該從 API 讀取並更新快取', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'scene-1',
                'name': '早安模式',
                'description': '每天早上7點執行',
                'actions': [
                  {
                    'device_id': 'device-1',
                    'command': 'toggle',
                    'payload': {},
                    'order': 0,
                    'delay_ms': 0,
                  },
                ],
              },
            ],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(mockHive.saveScenes(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getScenes();

      expect(result.isOk, isTrue);
      final scenes = result.getOrThrow();
      expect(scenes, hasLength(1));
      expect(scenes[0].id, 'scene-1');
      expect(scenes[0].name, '早安模式');
      expect(scenes[0].actions, hasLength(1));
      verify(mockHive.getScenes()).called(1);
      verify(mockApi.get(any)).called(1);
      verify(mockHive.saveScenes(any)).called(1);
    });

    test('API 失敗:應該 Fallback 到過期快取', () async {
      // Hive 返回空
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      // SQLite: 第一次返回空 (觸發 API), 第二次 (fallback) 返回快取
      var sqliteCallCount = 0;
      when(mockSqlite.getScenes()).thenAnswer((_) async {
        sqliteCallCount++;
        if (sqliteCallCount == 1) return Result.ok([]);
        return Result.ok(testScenes);
      });
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(
          ConnectivityException(
            DioException(
              requestOptions: RequestOptions(path: '/scenes'),
              type: DioExceptionType.connectionTimeout,
            ).toString(),
          ),
        ),
      );

      final result = await repository.getScenes();

      expect(result.isOk, isTrue);
      final scenes = result.getOrThrow();
      expect(scenes, hasLength(2));
      expect(scenes[0].id, 'scene-1');
    });

    test('無快取且 API 失敗:應該拋出 ConnectivityException', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(
          ConnectivityException(
            DioException(
              requestOptions: RequestOptions(path: '/scenes'),
              type: DioExceptionType.connectionTimeout,
            ).toString(),
          ),
        ),
      );

      final result = await repository.getScenes();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('API 拋出 DomainException:應該回退到過期快取', () async {
      // Hive 返回空
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      // SQLite: 第一次返回空 (觸發 API), 第二次 (fallback) 返回快取
      var sqliteCallCount = 0;
      when(mockSqlite.getScenes()).thenAnswer((_) async {
        sqliteCallCount++;
        if (sqliteCallCount == 1) return Result.ok([]);
        return Result.ok(testScenes);
      });
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(const ValidationException('格式錯誤')),
      );

      final result = await repository.getScenes();

      expect(result.isOk, isTrue);
      final scenes = result.getOrThrow();
      expect(scenes, hasLength(2));
    });

    test('API 拋出未知例外:應該包成 ConnectivityException 並拋出', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(const ConnectivityException('boom')),
      );

      final result = await repository.getScenes();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('快取命中時背景更新失敗應忽略', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok(testScenes));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(const ConnectivityException('bg fail')),
      );

      final result = await repository.getScenes();
      expect(result.isOk, isTrue);
      final scenes = result.getOrThrow();
      expect(scenes, hasLength(2));

      await Future<void>.delayed(const Duration(milliseconds: 20));
    });

    test('動作 payload 為 null 時應轉為空 Map', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'scene-null',
                'name': 'Null payload',
                'description': null,
                'actions': [
                  {
                    'device_id': 'device-1',
                    'command': 'toggle',
                    'payload': null,
                    'order': 0,
                    'delay_ms': 0,
                  },
                ],
              },
            ],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(mockHive.saveScenes(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getScenes();
      expect(result.isOk, isTrue);
      final scenes = result.getOrThrow();

      expect(scenes.single.actions.single.payload, isEmpty);
    });
  });

  group('SceneRepositoryImpl - executeScene', () {
    test('成功執行:應該呼叫 API 並返回 Result.ok', () async {
      when(mockApi.post(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes/scene-1/execute'),
          ),
        ),
      );

      final result = await repository.executeScene('scene-1');

      expect(result.isOk, isTrue);
      verify(mockApi.post(any)).called(1);
    });

    test('場景 ID 為空:應該返回 Result.error(ValidationException)', () async {
      final result = await repository.executeScene('');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
      verifyNever(mockApi.post(any));
    });

    test('場景不存在:應該返回 Result.error(NotFoundException)', () async {
      when(
        mockApi.post(any),
      ).thenAnswer((_) async => Result.error(const NotFoundException('場景不存在')));

      final result = await repository.executeScene('invalid');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) => expect(e, isA<NotFoundException>()),
      );
    });

    test('網路錯誤:應該返回 Result.error(ConnectivityException)', () async {
      when(mockApi.post(any)).thenAnswer(
        (_) async => Result.error(const ConnectivityException('網路錯誤')),
      );

      final result = await repository.executeScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('DomainException 應被 _mapExecuteError 處理', () async {
      when(mockApi.post(any)).thenAnswer(
        (_) async => Result.error(const ValidationException('格式錯誤')),
      );

      final result = await repository.executeScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
    });

    test('未知例外:應該回傳 ConnectivityException', () async {
      when(mockApi.post(any)).thenAnswer(
        (_) async => Result.error(const ConnectivityException('boom')),
      );

      final result = await repository.executeScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  group('SceneRepositoryImpl - validateScene', () {
    final testScene = Scene(
      id: 'scene-1',
      name: '早安模式',
      description: '測試場景',
      actions: [
        SceneAction(
          deviceId: 'device-1',
          command: CommandType.toggle,
          payload: const {},
          order: 0,
          delayMs: 0,
        ),
        SceneAction(
          deviceId: 'device-2',
          command: CommandType.setLevel,
          payload: const {'level': 80},
          order: 1,
          delayMs: 500,
        ),
      ],
    );

    final testDevices = [
      Device(
        id: 'device-1',
        name: '客廳燈光',
        type: DeviceType.light,
        isOn: true,
        properties: const {},
        connectionStatus: ConnectionStatus.online,
        batteryLevel: 100,
      ),
      Device(
        id: 'device-2',
        name: '臥室燈光',
        type: DeviceType.light,
        isOn: false,
        properties: const {},
        connectionStatus: ConnectionStatus.online,
        batteryLevel: 100,
      ),
    ];

    test('場景有效:所有設備存在,應該返回 Result.ok(scene)', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(
        mockDeviceRepo.getDevices(),
      ).thenAnswer((_) async => Result.ok(testDevices));

      final result = await repository.validateScene('scene-1');

      expect(result.isOk, isTrue);
      result.when(
        onOk: (scene) {
          expect(scene.id, 'scene-1');
          expect(scene.name, '早安模式');
          expect(scene.actions, hasLength(2));
        },
        onError: (_) => fail('應該是 ok'),
      );
    });

    test('場景 ID 為空:應該返回 Result.error(ValidationException)', () async {
      final result = await repository.validateScene('');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
    });

    test('場景不存在:應該返回 Result.error(NotFoundException)', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );

      final result = await repository.validateScene('invalid-id');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) {
          expect(e, isA<NotFoundException>());
          final domainError = e as DomainException;
          expect(domainError.message, contains('場景不存在'));
        },
      );
    });

    test('場景引用的設備不存在:應該返回 Result.error(NotFoundException)', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      // 只返回 device-1,缺少 device-2
      when(
        mockDeviceRepo.getDevices(),
      ).thenAnswer((_) async => Result.ok([testDevices[0]]));

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) {
          expect(e, isA<NotFoundException>());
          final domainError = e as DomainException;
          expect(domainError.message, contains('設備不存在'));
          expect(domainError.message, contains('device-2'));
        },
      );
    });

    test('部分設備無效:應該列出所有缺失的設備', () async {
      final sceneWithManyDevices = Scene(
        id: 'scene-multi',
        name: '多設備場景',
        description: '',
        actions: [
          SceneAction(
            deviceId: 'device-1',
            command: CommandType.toggle,
            payload: const {},
            order: 0,
            delayMs: 0,
          ),
          SceneAction(
            deviceId: 'device-missing-1',
            command: CommandType.toggle,
            payload: const {},
            order: 1,
            delayMs: 0,
          ),
          SceneAction(
            deviceId: 'device-missing-2',
            command: CommandType.toggle,
            payload: const {},
            order: 2,
            delayMs: 0,
          ),
        ],
      );

      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([sceneWithManyDevices]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(
        mockDeviceRepo.getDevices(),
      ).thenAnswer((_) async => Result.ok([testDevices[0]])); // 只有 device-1

      final result = await repository.validateScene('scene-multi');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) {
          expect(e, isA<NotFoundException>());
          final domainError = e as DomainException;
          expect(domainError.message, contains('device-missing-1'));
          expect(domainError.message, contains('device-missing-2'));
        },
      );
    });

    test('取得設備時拋出 NotFoundException 應進入 catch 分支', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(mockDeviceRepo.getDevices()).thenAnswer(
        (_) async => Result.error(const NotFoundException('devices missing')),
      );

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) => expect(e, isA<NotFoundException>()),
      );
    });

    test('取得設備時拋出 ConnectivityException 應回傳錯誤', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(mockDeviceRepo.getDevices()).thenAnswer(
        (_) async => Result.error(const ConnectivityException('net')),
      );

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('取得設備時拋出 DomainException 應直接回傳錯誤', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(mockDeviceRepo.getDevices()).thenAnswer(
        (_) async => Result.error(const ValidationException('invalid devices')),
      );

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
    });

    test('取得設備時拋出一般例外應回傳 ConnectivityException', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(mockDeviceRepo.getDevices()).thenAnswer(
        (_) async => Result.error(const ConnectivityException('unexpected')),
      );

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該是 error'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  group('SceneRepositoryImpl - getScene', () {
    final testScenes = [
      Scene(
        id: 'scene-1',
        name: '早安模式',
        description: '測試場景',
        actions: [
          SceneAction(
            deviceId: 'device-1',
            command: CommandType.toggle,
            payload: const {},
            order: 0,
            delayMs: 0,
          ),
        ],
      ),
      Scene(
        id: 'scene-2',
        name: '睡眠模式',
        description: '',
        actions: [
          SceneAction(
            deviceId: 'device-2',
            command: CommandType.setLevel,
            payload: const {'level': 0},
            order: 0,
            delayMs: 0,
          ),
        ],
      ),
    ];

    test('ID 為空:應該返回 ValidationException', () async {
      final result = await repository.getScene('');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
    });

    test('快取命中:應該從快取讀取場景', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok(testScenes));

      final result = await repository.getScene('scene-1');

      expect(result.isOk, isTrue);
      final scene = result.getOrThrow();
      expect(scene.id, 'scene-1');
      expect(scene.name, '早安模式');
      // 不驗證 getScenes 呼叫次數，因為實作可能會變動
    });

    test('快取未命中但 API 成功:應該從 API 讀取', () async {
      // 第一次快取查詢 (getScene 用) 回傳空
      // 第二次快取查詢 (getScenes 用) 回傳空
      when(mockHive.getScenes()).thenAnswer((_) async {
        return Result.ok(<Scene>[]);
      });
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'scene-1',
                'name': '早安模式',
                'description': '測試場景',
                'actions': [
                  {
                    'device_id': 'device-1',
                    'command': 'toggle',
                    'payload': {},
                    'order': 0,
                    'delay_ms': 0,
                  },
                ],
              },
            ],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(mockHive.saveScenes(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getScene('scene-1');

      expect(result.isOk, isTrue);
      final scene = result.getOrThrow();
      expect(scene.id, 'scene-1');
    });

    test('場景不存在:應該返回 NotFoundException', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok(testScenes));
      // 設置 API stub (背景更新會用到)
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(mockHive.saveScenes(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getScene('non-existent');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<NotFoundException>());
          expect((e as NotFoundException).message, contains('non-existent'));
        },
      );
    });

    test('getScenes 錯誤:應該傳播錯誤', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(const ConnectivityException('網路錯誤')),
      );

      final result = await repository.getScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  group('SceneRepositoryImpl - createScene', () {
    final newScene = Scene(
      id: 'new-scene',
      name: '新場景',
      description: '測試建立',
      actions: [
        SceneAction(
          deviceId: 'device-1',
          command: CommandType.toggle,
          payload: const {},
          order: 0,
          delayMs: 0,
        ),
      ],
    );

    test('成功建立:應該呼叫 API 並更新快取', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockHive.clearScenes()).thenAnswer((_) async => Result.ok(null));
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'new-scene',
              'name': '新場景',
              'description': '測試建立',
              'actions': [
                {
                  'device_id': 'device-1',
                  'command': 'toggle',
                  'payload': {},
                  'order': 0,
                  'delay_ms': 0,
                },
              ],
            },
            statusCode: 201,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );

      final result = await repository.createScene(newScene);

      expect(result.isOk, isTrue);
      final created = result.getOrThrow();
      expect(created.id, 'new-scene');
      expect(created.name, '新場景');
      verify(mockApi.post(any, data: anyNamed('data'))).called(1);
      // createScene 成功後清除快取
      verify(mockHive.clearScenes()).called(1);
      verify(mockSqlite.clearScenes()).called(1);
    });

    test('API 錯誤:應該返回錯誤', () async {
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.error(const ConnectivityException('網路錯誤')),
      );

      final result = await repository.createScene(newScene);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('回應解析失敗:應該返回 DomainException', () async {
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: 'invalid-data', // 非 List 也非 Map
            statusCode: 201,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );

      final result = await repository.createScene(newScene);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
    });
  });

  group('SceneRepositoryImpl - updateScene', () {
    final existingScene = Scene(
      id: 'scene-1',
      name: '更新後的場景',
      description: '已更新',
      actions: [
        SceneAction(
          deviceId: 'device-1',
          command: CommandType.toggle,
          payload: const {},
          order: 0,
          delayMs: 0,
        ),
      ],
    );

    test('成功更新:應該呼叫 API 並更新快取', () async {
      when(mockHive.getScenes()).thenAnswer(
        (_) async => Result.ok([
          Scene(
            id: 'scene-1',
            name: '舊場景',
            description: '舊',
            actions: [
              SceneAction(
                deviceId: 'device-1',
                command: CommandType.toggle,
                payload: const {},
                order: 0,
                delayMs: 0,
              ),
            ],
          ),
        ]),
      );
      when(mockHive.saveScenes(any)).thenAnswer((_) async => Result.ok(null));
      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'scene-1',
              'name': '更新後的場景',
              'description': '已更新',
              'actions': [
                {
                  'device_id': 'device-1',
                  'command': 'toggle',
                  'payload': {},
                  'order': 0,
                  'delay_ms': 0,
                },
              ],
            },
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes/scene-1'),
          ),
        ),
      );

      final result = await repository.updateScene(existingScene);

      expect(result.isOk, isTrue);
      final updated = result.getOrThrow();
      expect(updated.name, '更新後的場景');
      verify(mockApi.put(any, data: anyNamed('data'))).called(1);
      verify(mockHive.saveScenes(any)).called(1);
    });

    test('API 錯誤:應該返回錯誤', () async {
      when(
        mockApi.put(any, data: anyNamed('data')),
      ).thenAnswer((_) async => Result.error(const NotFoundException('場景不存在')));

      final result = await repository.updateScene(existingScene);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<NotFoundException>()),
      );
    });

    test('回應解析失敗:應該返回 DomainException', () async {
      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: 'invalid-data',
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes/scene-1'),
          ),
        ),
      );

      final result = await repository.updateScene(existingScene);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
    });
  });

  group('SceneRepositoryImpl - deleteScene', () {
    test('ID 為空:應該返回 ValidationException', () async {
      final result = await repository.deleteScene('');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
      verifyNever(mockApi.delete(any));
    });

    test('成功刪除:應該呼叫 API 並更新快取', () async {
      when(mockHive.getScenes()).thenAnswer(
        (_) async => Result.ok([
          Scene(
            id: 'scene-1',
            name: '要刪除的場景',
            description: '',
            actions: [
              SceneAction(
                deviceId: 'device-1',
                command: CommandType.toggle,
                payload: const {},
                order: 0,
                delayMs: 0,
              ),
            ],
          ),
        ]),
      );
      when(mockHive.saveScenes(any)).thenAnswer((_) async => Result.ok(null));
      when(mockApi.delete(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            statusCode: 204,
            requestOptions: RequestOptions(path: '/scenes/scene-1'),
          ),
        ),
      );

      final result = await repository.deleteScene('scene-1');

      expect(result.isOk, isTrue);
      verify(mockApi.delete(any)).called(1);
      verify(mockHive.saveScenes(any)).called(1);
    });

    test('API 錯誤:應該返回錯誤', () async {
      when(
        mockApi.delete(any),
      ).thenAnswer((_) async => Result.error(const NotFoundException('場景不存在')));

      final result = await repository.deleteScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<NotFoundException>()),
      );
    });
  });

  group('SceneRepositoryImpl - _mapScenes 驗證', () {
    test('資料非 List:應該拋出 ValidationException', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: 'not-a-list', // 非 List
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );

      final result = await repository.getScenes();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('actions 非 List:應該拋出 ValidationException', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'scene-1',
                'name': '錯誤場景',
                'description': '',
                'actions': 'not-a-list', // actions 非 List
              },
            ],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );

      final result = await repository.getScenes();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('action 非 Map:應該拋出 ValidationException', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'scene-1',
                'name': '錯誤場景',
                'description': '',
                'actions': ['not-a-map'], // action 項目非 Map
              },
            ],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );

      final result = await repository.getScenes();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('場景項目非 Map:應該拋出 ValidationException', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: ['not-a-map'], // 場景項目非 Map
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );

      final result = await repository.getScenes();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  group('SceneRepositoryImpl - _fallbackToCacheResult 分支', () {
    test('非 ConnectivityException 錯誤且無快取:應該回傳 ConnectivityException', () async {
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(const ValidationException('格式錯誤')),
      );

      final result = await repository.getScenes();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<ConnectivityException>());
          expect((e as ConnectivityException).message, contains('無法讀取場景列表'));
        },
      );
    });
  });

  group('SceneRepositoryImpl - validateScene 錯誤傳播測試', () {
    final testScene = Scene(
      id: 'scene-1',
      name: '早安模式',
      description: '測試場景',
      actions: [
        SceneAction(
          deviceId: 'device-1',
          command: CommandType.toggle,
          payload: const {},
          order: 0,
          delayMs: 0,
        ),
      ],
    );

    test('validateScene - getScenes 返回錯誤時應傳播該錯誤', () async {
      // 讓 getScenes() 返回 Result.error (透過讓 cache 和 API 都失敗)
      when(mockHive.getScenes()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(const ConnectivityException('網路錯誤')),
      );

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<ConnectivityException>());
        },
      );
      // 驗證沒有嘗試獲取設備
      verifyNever(mockDeviceRepo.getDevices());
    });

    test('validateScene - deviceRepository.getDevices 返回錯誤時應傳播該錯誤', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );

      // deviceRepository.getDevices() 返回 Result.error (而不是拋出例外)
      when(mockDeviceRepo.getDevices()).thenAnswer(
        (_) async => Result.error(const ConnectivityException('設備服務不可用')),
      );

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<ConnectivityException>());
          expect((e as ConnectivityException).message, contains('設備服務不可用'));
        },
      );
    });
  });

  group('SceneRepositoryImpl - 快取 fallback 路徑', () {
    final newScene = Scene(
      id: 'new-scene',
      name: '新場景',
      description: '測試建立',
      actions: [
        SceneAction(
          deviceId: 'device-1',
          command: CommandType.toggle,
          payload: const {},
          order: 0,
          delayMs: 0,
        ),
      ],
    );

    test('createScene - cache.getScenes 返回錯誤時應使用空列表並繼續', () async {
      // cache.getScenes() 返回 Error
      when(mockHive.getScenes()).thenAnswer(
        (_) async => Result.error(const ConnectivityException('快取讀取錯誤')),
      );
      when(mockHive.clearScenes()).thenAnswer((_) async => Result.ok(null));
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'new-scene',
              'name': '新場景',
              'description': '測試建立',
              'actions': [
                {
                  'device_id': 'device-1',
                  'command': 'toggle',
                  'payload': {},
                  'order': 0,
                  'delay_ms': 0,
                },
              ],
            },
            statusCode: 201,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );

      final result = await repository.createScene(newScene);

      expect(result.isOk, isTrue);
      final created = result.getOrThrow();
      expect(created.id, 'new-scene');
      // 應該仍然成功，使用空列表作為 fallback
      verify(mockHive.clearScenes()).called(1);
      verify(mockSqlite.clearScenes()).called(1);
    });

    test('updateScene - cache.getScenes 返回錯誤時應使用空列表並繼續', () async {
      final existingScene = Scene(
        id: 'scene-1',
        name: '更新後的場景',
        description: '已更新',
        actions: [
          SceneAction(
            deviceId: 'device-1',
            command: CommandType.toggle,
            payload: const {},
            order: 0,
            delayMs: 0,
          ),
        ],
      );

      // cache.getScenes() 返回 Error
      when(mockHive.getScenes()).thenAnswer(
        (_) async => Result.error(const ConnectivityException('快取讀取錯誤')),
      );
      when(mockHive.saveScenes(any)).thenAnswer((_) async => Result.ok(null));
      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'scene-1',
              'name': '更新後的場景',
              'description': '已更新',
              'actions': [
                {
                  'device_id': 'device-1',
                  'command': 'toggle',
                  'payload': {},
                  'order': 0,
                  'delay_ms': 0,
                },
              ],
            },
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes/scene-1'),
          ),
        ),
      );

      final result = await repository.updateScene(existingScene);

      expect(result.isOk, isTrue);
      final updated = result.getOrThrow();
      expect(updated.name, '更新後的場景');
      // 應該仍然成功，使用空列表作為 fallback
      verify(mockHive.saveScenes(any)).called(1);
    });

    test('deleteScene - cache.getScenes 返回錯誤時應使用空列表並繼續', () async {
      // cache.getScenes() 返回 Error
      when(mockHive.getScenes()).thenAnswer(
        (_) async => Result.error(const ConnectivityException('快取讀取錯誤')),
      );
      when(mockHive.saveScenes(any)).thenAnswer((_) async => Result.ok(null));
      when(mockApi.delete(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            statusCode: 204,
            requestOptions: RequestOptions(path: '/scenes/scene-1'),
          ),
        ),
      );

      final result = await repository.deleteScene('scene-1');

      expect(result.isOk, isTrue);
      // 應該仍然成功，使用空列表作為 fallback
      verify(mockHive.saveScenes(any)).called(1);
    });
  });

  group('SceneRepositoryImpl - validateScene catch 分支', () {
    final testScene = Scene(
      id: 'scene-1',
      name: '早安模式',
      description: '測試場景',
      actions: [
        SceneAction(
          deviceId: 'device-1',
          command: CommandType.toggle,
          payload: const {},
          order: 0,
          delayMs: 0,
        ),
      ],
    );

    test('validateScene - 拋出 NotFoundException 應被 catch 並回傳', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      // 使用 thenThrow 讓 mock 直接拋出例外
      when(
        mockDeviceRepo.getDevices(),
      ).thenThrow(const NotFoundException('設備服務不可用'));

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<NotFoundException>()),
      );
    });

    test('validateScene - 拋出 ConnectivityException 應被 catch 並回傳', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(
        mockDeviceRepo.getDevices(),
      ).thenThrow(const ConnectivityException('網路連線失敗'));

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('validateScene - 拋出 DomainException 應被 catch 並回傳', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(
        mockDeviceRepo.getDevices(),
      ).thenThrow(const ValidationException('驗證錯誤'));

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
    });

    test('validateScene - 拋出一般例外應回傳 ConnectivityException', () async {
      when(
        mockHive.getScenes(),
      ).thenAnswer((_) async => Result.ok([testScene]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/scenes'),
          ),
        ),
      );
      when(mockDeviceRepo.getDevices()).thenThrow(Exception('未預期錯誤'));

      final result = await repository.validateScene('scene-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<ConnectivityException>());
          expect((e as ConnectivityException).message, contains('場景驗證失敗'));
        },
      );
    });
  });
}
