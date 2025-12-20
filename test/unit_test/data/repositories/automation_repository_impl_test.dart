/// AutomationRepositoryImpl 測試
///
/// 驗證自動化資料的快取策略、排程/取消 API 呼叫與例外處理
///
/// ## 測試涵蓋範圍
/// - getAutomations: 快取命中/未命中、API 錯誤 fallback (expired cache)、多種失敗情境
/// - schedule: valid case 會呼叫 POST/PUT、空 id/triggers/actions 與 Connectivity/DomainException 處理
/// - cancel: 成功刪除並更新快取、id 空值驗證、NotFound/Connectivity 例外
/// - 背景更新失敗應忽略但維持快取內容
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/automation_repository_impl.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'automation_repository_impl_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<ApiService>(),
  MockSpec<HiveService>(),
  MockSpec<SqliteService>(),
  MockSpec<Automation>(),
])
void main() {
  late AutomationRepositoryImpl repository;
  late MockApiService mockApi;
  late MockHiveService mockHive;
  late MockSqliteService mockSqlite;

  setUp(() {
    mockApi = MockApiService();
    mockHive = MockHiveService();
    mockSqlite = MockSqliteService();

    // 提供 dummy values,避免 MissingDummyValueError
    provideDummy<Result<List<Automation>>>(Result.ok([]));
    provideDummy<Result<Automation>>(
      Result.ok(
        Automation(
          id: 'dummy',
          name: 'Dummy Automation',
          triggers: [TimeTrigger(timeOfDay: '00:00', weekdays: const [])],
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

    repository = AutomationRepositoryImpl(mockApi, mockHive, mockSqlite);

    // 預設 SQLite 返回空（模擬本地無資料）
    // 這避免 Mockito 返回 dummy 值干擾 fallback 邏輯
    when(mockSqlite.getAutomations()).thenAnswer((_) async => Result.ok([]));
    when(
      mockSqlite.saveAutomations(any),
    ).thenAnswer((_) async => Result.ok(null));
    when(
      mockSqlite.clearAutomations(),
    ).thenAnswer((_) async => Result.ok(null));
  });

  group('AutomationRepositoryImpl - getAutomations', () {
    final testAutomations = [
      Automation(
        id: 'auto-1',
        name: '早安自動化',
        triggers: [
          TimeTrigger(timeOfDay: '07:00', weekdays: const [1, 2, 3, 4, 5]),
        ],
        actions: [
          SceneAction(
            deviceId: 'device-1',
            command: CommandType.toggle,
            payload: const {},
            order: 0,
            delayMs: 0,
          ),
        ],
        enabled: true,
        conditions: const [],
        timezone: 'Asia/Taipei',
      ),
      Automation(
        id: 'auto-2',
        name: '溫度自動化',
        triggers: [
          SensorThresholdTrigger(
            sensorKey: 'temperature',
            operator: '>',
            value: 30,
          ),
        ],
        actions: [
          SceneAction(
            deviceId: 'device-2',
            command: CommandType.setMode,
            payload: const {'mode': 'cool'},
            order: 0,
            delayMs: 0,
          ),
        ],
        enabled: true,
        conditions: const [],
      ),
    ];

    test('快取命中:應該從快取讀取自動化列表並在背景更新', () async {
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok(testAutomations));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );

      final result = await repository.getAutomations();

      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(2));
      expect(automations[0].id, 'auto-1');
      expect(automations[0].name, '早安自動化');
      expect(automations[1].id, 'auto-2');
      verify(mockHive.getAutomations()).called(1);
    });

    test('快取未命中:應該從 API 讀取並更新快取', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'auto-1',
                'name': '早安自動化',
                'enabled': true,
                'timezone': 'Asia/Taipei',
                'triggers': [
                  {
                    'type': 'time',
                    'time_of_day': '07:00',
                    'weekdays': [1, 2, 3, 4, 5],
                  },
                ],
                'conditions': [],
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
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(
        mockHive.saveAutomations(any),
      ).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getAutomations();

      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(1));
      expect(automations[0].id, 'auto-1');
      expect(automations[0].name, '早安自動化');
      expect(automations[0].triggers, hasLength(1));
      expect(automations[0].triggers[0], isA<TimeTrigger>());
      verify(mockHive.getAutomations()).called(1);
      verify(mockApi.get(any)).called(1);
      verify(mockHive.saveAutomations(any)).called(1);
    });

    test('API 失敗:應該 Fallback 到過期快取', () async {
      // Hive 快取為空
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));

      // SQLite 有過期資料 (fallback 來源)
      when(
        mockSqlite.getAutomations(),
      ).thenAnswer((_) async => Result.ok(testAutomations));

      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(
          ConnectivityException(
            DioException(
              requestOptions: RequestOptions(path: '/automations'),
              type: DioExceptionType.connectionTimeout,
            ).toString(),
          ),
        ),
      );

      final result = await repository.getAutomations();

      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(2));
      expect(automations[0].id, 'auto-1');
    });

    test('無快取且 API 失敗:應該拋出 ConnectivityException', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(
          ConnectivityException(
            DioException(
              requestOptions: RequestOptions(path: '/automations'),
              type: DioExceptionType.connectionTimeout,
            ).toString(),
          ),
        ),
      );

      final result = await repository.getAutomations();
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('快取命中時背景更新失敗應被忽略', () async {
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok(testAutomations));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(const ConnectivityException('bg')),
      );

      final result = await repository.getAutomations();
      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(2));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });

    test('快取命中時背景更新失敗應被忽略', () async {
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok(testAutomations));
      when(mockApi.get(any)).thenAnswer(
        (_) async =>
            Result.error(const ConnectivityException('background fail')),
      );

      final result = await repository.getAutomations();
      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(2));
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });

    test('不同 Trigger 類型序列化:應該正確解析 TimeTrigger', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'auto-time',
                'name': '時間觸發',
                'enabled': true,
                'timezone': null,
                'triggers': [
                  {
                    'type': 'time',
                    'time_of_day': '08:30',
                    'weekdays': [6, 7],
                  },
                ],
                'conditions': [],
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
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(
        mockHive.saveAutomations(any),
      ).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getAutomations();

      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(1));
      final trigger = automations[0].triggers[0];
      expect(trigger, isA<TimeTrigger>());
      final timeTrigger = trigger as TimeTrigger;
      expect(timeTrigger.timeOfDay, '08:30');
      expect(timeTrigger.weekdays, [6, 7]);
    });

    test('不同 Trigger 類型序列化:應該正確解析 CronTrigger', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'auto-cron',
                'name': 'Cron 觸發',
                'enabled': true,
                'timezone': null,
                'triggers': [
                  {'type': 'cron', 'expression': '0 9 * * 1-5'},
                ],
                'conditions': [],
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
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(
        mockHive.saveAutomations(any),
      ).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getAutomations();

      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(1));
      final trigger = automations[0].triggers[0];
      expect(trigger, isA<CronTrigger>());
      final cronTrigger = trigger as CronTrigger;
      expect(cronTrigger.expression, '0 9 * * 1-5');
    });

    test('不同 Trigger 類型序列化:應該正確解析 SensorThresholdTrigger', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'auto-sensor',
                'name': '感測器觸發',
                'enabled': true,
                'timezone': null,
                'triggers': [
                  {
                    'type': 'sensorThreshold',
                    'sensor_key': 'humidity',
                    'operator': '<',
                    'value': 40,
                  },
                ],
                'conditions': [],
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
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(
        mockHive.saveAutomations(any),
      ).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getAutomations();

      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(1));
      final trigger = automations[0].triggers[0];
      expect(trigger, isA<SensorThresholdTrigger>());
      final sensorTrigger = trigger as SensorThresholdTrigger;
      expect(sensorTrigger.sensorKey, 'humidity');
      expect(sensorTrigger.operator, '<');
      expect(sensorTrigger.value, 40);
    });

    test('動態 Map key 應被轉換為字串', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'auto-map',
                'name': 'map',
                'enabled': true,
                'timezone': null,
                'triggers': [
                  {'type': 'cron', 'expression': '* * * * *'},
                ],
                'conditions': [
                  {
                    'key': 'weather',
                    'expected': {0: 'rain'},
                  },
                ],
                'actions': [
                  {
                    'device_id': 'device-1',
                    'command': 'toggle',
                    'payload': {1: 'value'},
                    'order': 0,
                    'delay_ms': 0,
                  },
                ],
              },
            ],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(
        mockHive.saveAutomations(any),
      ).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getAutomations();

      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations.single.conditions.first.key, 'weather');
      expect(automations.single.actions.first.payload['1'], 'value');
    });
  });

  group('AutomationRepositoryImpl - schedule', () {
    final testAutomation = Automation(
      id: 'auto-new',
      name: '新自動化',
      triggers: [
        TimeTrigger(timeOfDay: '09:00', weekdays: const [1, 2, 3, 4, 5]),
      ],
      actions: [
        SceneAction(
          deviceId: 'device-1',
          command: CommandType.toggle,
          payload: const {},
          order: 0,
          delayMs: 0,
        ),
      ],
      enabled: true,
      conditions: const [],
    );

    test('新增自動化:應該 POST 到 API 並清除快取', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'auto-new',
              'name': '新自動化',
              'enabled': true,
              'timezone': null,
              'triggers': [
                {
                  'type': 'time',
                  'time_of_day': '09:00',
                  'weekdays': [1, 2, 3, 4, 5],
                },
              ],
              'conditions': [],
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
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(
        mockHive.clearAutomations(),
      ).thenAnswer((_) async => Result.ok(null));

      final result = await repository.createAutomation(testAutomation);

      expect(result.isOk, isTrue);
      final automation = result.getOrThrow();
      expect(automation.id, 'auto-new');
      expect(automation.name, '新自動化');
      verify(mockApi.post(any, data: anyNamed('data'))).called(1);
      // createAutomation 成功後清除快取
      verify(mockHive.clearAutomations()).called(1);
      verify(mockSqlite.clearAutomations()).called(1);
    });

    test('更新自動化:應該 PUT 到 API 並更新快取', () async {
      final existingAutomation = testAutomation.copyWith(id: 'auto-existing');
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok([existingAutomation]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'auto-existing',
              'name': '新自動化',
              'enabled': true,
              'timezone': null,
              'triggers': [
                {
                  'type': 'time',
                  'time_of_day': '09:00',
                  'weekdays': [1, 2, 3, 4, 5],
                },
              ],
              'conditions': [],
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
            requestOptions: RequestOptions(path: '/automations/auto-existing'),
          ),
        ),
      );
      when(
        mockHive.saveAutomations(any),
      ).thenAnswer((_) async => Result.ok(null));

      final result = await repository.updateAutomation(existingAutomation);

      expect(result.isOk, isTrue);
      final automation = result.getOrThrow();
      expect(automation.id, 'auto-existing');
      verify(mockApi.put(any, data: anyNamed('data'))).called(1);
      // updateAutomation 成功後更新快取
      verify(mockHive.saveAutomations(any)).called(1);
      verify(mockSqlite.saveAutomations(any)).called(1);
    });

    test('ID 為空:應該拋出 ValidationException', () async {
      // 由於 Automation 使用 Freezed @Assert, 直接建立 invalid 物件會先丟 AssertionError。
      // 將建立與呼叫包在 expect 裡,並同時接受 AssertionError/ValidationException 皆視為驗證失敗。
      expect(
        () => repository.createAutomation(testAutomation.copyWith(id: '')),
        throwsA(anyOf(isA<ValidationException>(), isA<AssertionError>())),
      );

      verifyNever(mockApi.post(any, data: anyNamed('data')));
      verifyNever(mockApi.put(any, data: anyNamed('data')));
    });

    test('無觸發器:應該拋出 ValidationException', () async {
      expect(
        () =>
            repository.createAutomation(testAutomation.copyWith(triggers: [])),
        throwsA(anyOf(isA<ValidationException>(), isA<AssertionError>())),
      );
    });

    test('無動作:應該拋出 ValidationException', () async {
      expect(
        () => repository.createAutomation(testAutomation.copyWith(actions: [])),
        throwsA(anyOf(isA<ValidationException>(), isA<AssertionError>())),
      );
    });

    test('API 失敗:應該拋出 ConnectivityException', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.error(
          ConnectivityException(
            DioException(
              requestOptions: RequestOptions(path: '/automations'),
              type: DioExceptionType.connectionTimeout,
            ).toString(),
          ),
        ),
      );

      final result = await repository.createAutomation(testAutomation);
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('DomainException 應被重新拋出', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => const Result.error(ConflictException('conflict')),
      );

      final result = await repository.createAutomation(testAutomation);
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConflictException>()),
      );
    });

    test('ConnectivityException 應觸發日誌並重新拋出', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => const Result.error(ConnectivityException('net')),
      );

      final result = await repository.createAutomation(testAutomation);
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  group('AutomationRepositoryImpl - deleteAutomation', () {
    final existingAutomation = Automation(
      id: 'auto-1',
      name: '早安自動化',
      triggers: [TimeTrigger(timeOfDay: '07:00', weekdays: const [])],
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

    test('成功取消:應該 DELETE 並更新快取', () async {
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok([existingAutomation]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(mockApi.delete(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            statusCode: 204,
            requestOptions: RequestOptions(path: '/automations/auto-1'),
          ),
        ),
      );
      when(
        mockHive.saveAutomations(any),
      ).thenAnswer((_) async => Result.ok(null));

      final result = await repository.deleteAutomation('auto-1');

      expect(result.isOk, isTrue);
      verify(mockApi.delete(any)).called(1);
      // deleteAutomation 成功後更新快取
      verify(mockHive.saveAutomations(any)).called(1);
      verify(mockSqlite.saveAutomations(any)).called(1);
    });

    test('ID 為空:應該拋出 ValidationException', () async {
      final result = await repository.deleteAutomation('');
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
      verifyNever(mockApi.delete(any));
    });

    test('自動化不存在:應該拋出 NotFoundException', () async {
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok([existingAutomation]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );

      final result = await repository.deleteAutomation('invalid-id');
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<NotFoundException>()),
      );
      verifyNever(mockApi.delete(any));
    });

    test('API 失敗:應該拋出 ConnectivityException', () async {
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok([existingAutomation]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(mockApi.delete(any)).thenAnswer(
        (_) async => Result.error(
          ConnectivityException(
            DioException(
              requestOptions: RequestOptions(path: '/automations/auto-1'),
              type: DioExceptionType.connectionTimeout,
            ).toString(),
          ),
        ),
      );

      final result = await repository.deleteAutomation('auto-1');
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('deleteAutomation - API 拋出 NotFoundException 時應特別處理', () async {
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok([existingAutomation]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(mockApi.delete(any)).thenAnswer(
        (_) async => const Result.error(NotFoundException('找不到自動化')),
      );

      final result = await repository.deleteAutomation('auto-1');
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<NotFoundException>()),
      );
    });
  });

  group('AutomationRepositoryImpl - getAutomations Fallback 測試', () {
    test('ConnectivityException 應使用快取 fallback', () async {
      final cachedAutomations = [
        Automation(
          id: 'cached-1',
          name: '快取的自動化',
          triggers: [
            TimeTrigger(timeOfDay: '08:00', weekdays: const [1, 2, 3]),
          ],
          actions: [
            SceneAction(
              deviceId: 'device-1',
              command: CommandType.toggle,
              payload: const {},
              order: 0,
              delayMs: 0,
            ),
          ],
          enabled: true,
          conditions: const [],
        ),
      ];
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok(cachedAutomations));
      when(mockApi.get(any)).thenAnswer(
        (_) async => const Result.error(ConnectivityException('網絡錯誤')),
      );

      final result = await repository.getAutomations();

      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(1));
      expect(automations.first.id, 'cached-1');
    });

    test('其他 DomainException 且快取為空時應包裝為 ConnectivityException', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => const Result.error(AuthenticationException('未授權')),
      );

      final result = await repository.getAutomations();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          // 當快取為空時，非 ConnectivityException 會被包裝為 ConnectivityException
          expect(e, isA<ConnectivityException>());
          expect((e as ConnectivityException).message, contains('無法讀取自動化列表'));
        },
      );
    });

    test('通用 Exception 應包裝為 ConnectivityException 並使用 fallback', () async {
      final cachedAutomations = [
        Automation(
          id: 'cached-2',
          name: '快取的自動化 2',
          triggers: [
            TimeTrigger(timeOfDay: '09:00', weekdays: const [1]),
          ],
          actions: [
            SceneAction(
              deviceId: 'device-2',
              command: CommandType.toggle,
              payload: const {},
              order: 0,
              delayMs: 0,
            ),
          ],
          enabled: true,
          conditions: const [],
        ),
      ];
      // Hive 返回空 (觸發 SQLite 檢查)
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      // SQLite: 第一次返回空 (觸發 API), 第二次 (fallback) 返回快取
      var sqliteCallCount = 0;
      when(mockSqlite.getAutomations()).thenAnswer((_) async {
        sqliteCallCount++;
        if (sqliteCallCount == 1) return Result.ok([]);
        return Result.ok(cachedAutomations);
      });
      // API 返回錯誤
      when(mockApi.get(any)).thenAnswer(
        (_) async => const Result.error(ConnectivityException('未知錯誤')),
      );

      final result = await repository.getAutomations();

      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(1));
      expect(automations.first.id, 'cached-2');
    });
  });

  group('AutomationRepositoryImpl - createAutomation API 失敗測試', () {
    test('createAutomation - API post 失敗時應返回錯誤', () async {
      final automation = Automation(
        id: 'auto-test',
        name: '測試自動化',
        triggers: [
          TimeTrigger(timeOfDay: '10:00', weekdays: const [1]),
        ],
        actions: [
          SceneAction(
            deviceId: 'device-1',
            command: CommandType.toggle,
            payload: const {},
            order: 0,
            delayMs: 0,
          ),
        ],
        enabled: true,
        conditions: const [],
      );
      // API post 返回錯誤
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => const Result.error(ConnectivityException('API 失敗')),
      );

      final result = await repository.createAutomation(automation);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<DomainException>()),
      );
    });
  });

  group('AutomationRepositoryImpl - createAutomation ConflictException 測試', () {
    test('createAutomation - API 拋出 ConflictException 應正確處理', () async {
      final automation = Automation(
        id: 'auto-conflict',
        name: '衝突自動化',
        triggers: [
          TimeTrigger(timeOfDay: '10:00', weekdays: const [1]),
        ],
        actions: [
          SceneAction(
            deviceId: 'device-1',
            command: CommandType.toggle,
            payload: const {},
            order: 0,
            delayMs: 0,
          ),
        ],
        enabled: true,
        conditions: const [],
      );
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      // 返回 ConflictException 錯誤 (模擬 API Service 已經轉換過的異常)
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => const Result.error(ConflictException('自動化規則已存在')),
      );

      final result = await repository.createAutomation(automation);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<ConflictException>());
          expect((e as ConflictException).message, contains('已存在'));
        },
      );
    });
  });

  group('AutomationRepositoryImpl - getAutomation', () {
    final testAutomations = [
      Automation(
        id: 'auto-1',
        name: '早安自動化',
        triggers: [
          TimeTrigger(timeOfDay: '07:00', weekdays: const [1, 2, 3, 4, 5]),
        ],
        actions: [
          SceneAction(
            deviceId: 'device-1',
            command: CommandType.toggle,
            payload: const {},
            order: 0,
            delayMs: 0,
          ),
        ],
        enabled: true,
        conditions: const [],
      ),
    ];

    test('ID 為空:應該返回 ValidationException', () async {
      final result = await repository.getAutomation('');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
    });

    test('快取命中:應該從快取讀取自動化', () async {
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok(testAutomations));

      final result = await repository.getAutomation('auto-1');

      expect(result.isOk, isTrue);
      final automation = result.getOrThrow();
      expect(automation.id, 'auto-1');
      expect(automation.name, '早安自動化');
    });

    test('快取未命中但 API 成功:應該從 API 讀取', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'auto-1',
                'name': '早安自動化',
                'enabled': true,
                'timezone': null,
                'triggers': [
                  {
                    'type': 'time',
                    'time_of_day': '07:00',
                    'weekdays': [1, 2, 3, 4, 5],
                  },
                ],
                'conditions': [],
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
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(
        mockHive.saveAutomations(any),
      ).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getAutomation('auto-1');

      expect(result.isOk, isTrue);
      final automation = result.getOrThrow();
      expect(automation.id, 'auto-1');
    });

    test('自動化不存在:應該返回 NotFoundException', () async {
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok(testAutomations));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(
        mockHive.saveAutomations(any),
      ).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getAutomation('non-existent');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<NotFoundException>());
          expect((e as NotFoundException).message, contains('non-existent'));
        },
      );
    });

    test('getAutomations 錯誤:應該傳播錯誤', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(const ConnectivityException('網路錯誤')),
      );

      final result = await repository.getAutomation('auto-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  group('AutomationRepositoryImpl - _mapAutomations 驗證', () {
    test('資料非 List:應該觸發 DomainException 並回退快取', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: 'not-a-list', // 非 List
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );

      final result = await repository.getAutomations();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('項目非 Map:應該觸發 DomainException 並回退快取', () async {
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: ['not-a-map'], // 項目非 Map
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );

      final result = await repository.getAutomations();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  group(
    'AutomationRepositoryImpl - createAutomation/updateAutomation DomainException',
    () {
      final testAutomation = Automation(
        id: 'auto-test',
        name: '測試自動化',
        triggers: [
          TimeTrigger(timeOfDay: '10:00', weekdays: const [1]),
        ],
        actions: [
          SceneAction(
            deviceId: 'device-1',
            command: CommandType.toggle,
            payload: const {},
            order: 0,
            delayMs: 0,
          ),
        ],
        enabled: true,
        conditions: const [],
      );

      test('createAutomation - 回應解析失敗:應該返回 DomainException', () async {
        when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
          (_) async => Result.ok(
            Response(
              data: 'invalid-data', // 非 Map
              statusCode: 201,
              requestOptions: RequestOptions(path: '/automations'),
            ),
          ),
        );

        final result = await repository.createAutomation(testAutomation);

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, isA<ValidationException>()),
        );
      });

      test('updateAutomation - 回應解析失敗:應該返回 DomainException', () async {
        when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
          (_) async => Result.ok(
            Response(
              data: 'invalid-data', // 非 Map
              statusCode: 200,
              requestOptions: RequestOptions(path: '/automations/auto-test'),
            ),
          ),
        );

        final result = await repository.updateAutomation(testAutomation);

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, isA<ValidationException>()),
        );
      });

      test('updateAutomation - API 錯誤:應該返回錯誤', () async {
        when(
          mockApi.put(any, data: anyNamed('data')),
        ).thenAnswer((_) async => Result.error(const NotFoundException('找不到')));

        final result = await repository.updateAutomation(testAutomation);

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, isA<NotFoundException>()),
        );
      });
    },
  );

  group('AutomationRepositoryImpl - 背景更新 Error 分支', () {
    test('背景更新 mapping 失敗:應該記錄警告但不影響結果', () async {
      final testAutomations = [
        Automation(
          id: 'auto-1',
          name: '早安自動化',
          triggers: [
            TimeTrigger(timeOfDay: '07:00', weekdays: const [1, 2, 3, 4, 5]),
          ],
          actions: [
            SceneAction(
              deviceId: 'device-1',
              command: CommandType.toggle,
              payload: const {},
              order: 0,
              delayMs: 0,
            ),
          ],
          enabled: true,
          conditions: const [],
        ),
      ];

      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok(testAutomations));
      // 背景更新返回無效格式
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: 'invalid-data', // 會觸發 catch 分支
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );

      final result = await repository.getAutomations();

      expect(result.isOk, isTrue);
      final automations = result.getOrThrow();
      expect(automations, hasLength(1));

      // 等待背景更新完成
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
  });

  group('AutomationRepositoryImpl - deleteAutomation 錯誤傳播測試', () {
    test('deleteAutomation - getAutomations 返回錯誤時應傳播該錯誤', () async {
      // 快取返回空，API 返回錯誤
      when(mockHive.getAutomations()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => const Result.error(ConnectivityException('API 失敗')),
      );

      final result = await repository.deleteAutomation('auto-test');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<DomainException>());
        },
      );
    });

    test('deleteAutomation - API 拋出 DomainException 應正確處理', () async {
      final existingAutomations = [
        Automation(
          id: 'auto-existing',
          name: '現有自動化',
          triggers: [
            TimeTrigger(timeOfDay: '10:00', weekdays: const [1]),
          ],
          actions: [
            SceneAction(
              deviceId: 'device-1',
              command: CommandType.toggle,
              payload: const {},
              order: 0,
              delayMs: 0,
            ),
          ],
          enabled: true,
          conditions: const [],
        ),
      ];
      when(
        mockHive.getAutomations(),
      ).thenAnswer((_) async => Result.ok(existingAutomations));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );
      when(mockApi.delete(any)).thenAnswer(
        (_) async => const Result.error(AuthenticationException('認證失敗')),
      );

      final result = await repository.deleteAutomation('auto-existing');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<AuthenticationException>());
          expect((e as AuthenticationException).message, contains('認證失敗'));
        },
      );
    });
  });

  group('AutomationRepositoryImpl - 快取 fallback 路徑', () {
    final testAutomation = Automation(
      id: 'auto-test',
      name: '測試自動化',
      triggers: [
        TimeTrigger(timeOfDay: '10:00', weekdays: const [1]),
      ],
      actions: [
        SceneAction(
          deviceId: 'device-1',
          command: CommandType.toggle,
          payload: const {},
          order: 0,
          delayMs: 0,
        ),
      ],
      enabled: true,
      conditions: const [],
    );

    test('createAutomation - cache.getAutomations 返回錯誤時應使用空列表並繼續', () async {
      // cache.getAutomations() 返回 Error
      when(mockHive.getAutomations()).thenAnswer(
        (_) async => Result.error(const ConnectivityException('快取讀取錯誤')),
      );
      when(
        mockHive.clearAutomations(),
      ).thenAnswer((_) async => Result.ok(null));
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'auto-test',
              'name': '測試自動化',
              'enabled': true,
              'timezone': null,
              'triggers': [
                {
                  'type': 'time',
                  'time_of_day': '10:00',
                  'weekdays': [1],
                },
              ],
              'conditions': [],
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
            requestOptions: RequestOptions(path: '/automations'),
          ),
        ),
      );

      final result = await repository.createAutomation(testAutomation);

      expect(result.isOk, isTrue);
      final created = result.getOrThrow();
      expect(created.id, 'auto-test');
      // 應該仍然成功，使用空列表作為 fallback
      verify(mockHive.clearAutomations()).called(1);
      verify(mockSqlite.clearAutomations()).called(1);
    });

    test('updateAutomation - cache.getAutomations 返回錯誤時應使用空列表並繼續', () async {
      // cache.getAutomations() 返回 Error
      when(mockHive.getAutomations()).thenAnswer(
        (_) async => Result.error(const ConnectivityException('快取讀取錯誤')),
      );
      when(
        mockHive.saveAutomations(any),
      ).thenAnswer((_) async => Result.ok(null));
      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'auto-test',
              'name': '更新後的自動化',
              'enabled': true,
              'timezone': null,
              'triggers': [
                {
                  'type': 'time',
                  'time_of_day': '10:00',
                  'weekdays': [1],
                },
              ],
              'conditions': [],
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
            requestOptions: RequestOptions(path: '/automations/auto-test'),
          ),
        ),
      );

      final result = await repository.updateAutomation(testAutomation);

      expect(result.isOk, isTrue);
      final updated = result.getOrThrow();
      expect(updated.name, '更新後的自動化');
      // 應該仍然成功，使用空列表作為 fallback
      verify(mockHive.saveAutomations(any)).called(1);
      verify(mockSqlite.saveAutomations(any)).called(1);
    });

    test(
      'deleteAutomation - cache.getAutomations 返回錯誤時應使用空列表導致 NotFoundException',
      () async {
        // cache.getAutomations() 返回 Error，導致 automations 為空列表
        when(mockHive.getAutomations()).thenAnswer(
          (_) async => Result.error(const ConnectivityException('快取讀取錯誤')),
        );

        final result = await repository.deleteAutomation('auto-test');

        // 由於快取錯誤導致列表為空，找不到指定的自動化
        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, isA<NotFoundException>()),
        );
        verifyNever(mockApi.delete(any));
      },
    );
  });
}
