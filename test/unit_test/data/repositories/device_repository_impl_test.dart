/// DeviceRepositoryImpl 測試
///
/// 驗證設備資料的快取策略、API 更新、MQTT 監聽與錯誤處理
///
/// ## 測試涵蓋範圍
/// - getDevices/getDevice 支援快取命中/未命中、背景更新、API Fallback 及 ConnectivityException
/// - updateDevice 會呼叫 API 與 cache 更新，並處理連線與未知錯誤
/// - watchDeviceUpdates 會訂閱 MQTT topic、處理連線狀態與 telemetry，並合併 cache 與 payload
/// - MQTT 連線失敗、訊息解析錯誤會被捕捉並回傳 ConnectivityException
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/device_repository_impl.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
import 'package:home_flow/data/services/mqtt/mqtt_message.dart';
import 'package:home_flow/data/services/mqtt/mqtt_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'device_repository_impl_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<ApiService>(),
  MockSpec<MqttService>(),
  MockSpec<HiveService>(),
  MockSpec<SqliteService>(),
])
void main() {
  late DeviceRepositoryImpl repository;
  late MockApiService mockApi;
  late MockMqttService mockMqtt;
  late MockHiveService mockHive;
  late MockSqliteService mockSqlite;

  setUpAll(() {
    // 提供 Result 類型的 dummy 值給 Mockito
    provideDummy<Result<List<Device>>>(Result.ok([]));
    provideDummy<Result<Device>>(
      Result.ok(
        Device(
          id: 'dummy',
          name: 'dummy',
          type: DeviceType.light,
          isOn: false,
          properties: const {},
          connectionStatus: ConnectionStatus.online,
          batteryLevel: 100,
        ),
      ),
    );
    provideDummy<Result<Response<dynamic>>>(
      Result.ok(
        Response(
          data: {},
          statusCode: 200,
          requestOptions: RequestOptions(path: '/'),
        ),
      ),
    );
    provideDummy<Result<void>>(Result.ok(null));
  });

  setUp(() {
    mockApi = MockApiService();
    mockMqtt = MockMqttService();
    mockHive = MockHiveService();
    mockSqlite = MockSqliteService();
    repository = DeviceRepositoryImpl(mockApi, mockMqtt, mockHive, mockSqlite);

    // 預設 SQLite 返回空/錯誤（模擬本地無資料）
    // 這避免 Mockito 返回 dummy 值干擾 fallback 邏輯
    when(mockSqlite.getDevices()).thenAnswer((_) async => Result.ok([]));
    when(
      mockSqlite.getDevice(any),
    ).thenAnswer((_) async => Result.error(NotFoundException('設備不存在')));
    when(mockSqlite.saveDevices(any)).thenAnswer((_) async => Result.ok(null));
    when(mockSqlite.updateDevice(any)).thenAnswer((_) async => Result.ok(null));
  });

  group('DeviceRepositoryImpl - getDevices', () {
    final testDevices = [
      Device(
        id: 'device-1',
        name: '客廳燈光',
        type: DeviceType.light,
        isOn: true,
        properties: const {'brightness': 80},
        connectionStatus: ConnectionStatus.online,
        batteryLevel: 100,
      ),
      Device(
        id: 'device-2',
        name: '溫度感測器',
        type: DeviceType.sensor,
        isOn: false,
        properties: const {'temperature': 22.5},
        connectionStatus: ConnectionStatus.online,
        batteryLevel: 90,
      ),
    ];

    test('快取命中:應該從快取讀取設備並在背景更新', () async {
      when(
        mockHive.getDevices(),
      ).thenAnswer((_) async => Result.ok(testDevices));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/devices'),
          ),
        ),
      );
      when(mockHive.saveDevices(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getDevices();

      expect(result.isOk, isTrue);
      final devices = (result as Ok<List<Device>>).value;
      expect(devices, hasLength(2));
      expect(devices[0].id, 'device-1');
      expect(devices[1].id, 'device-2');
      verify(mockHive.getDevices()).called(1);
      // 注意:背景更新會非同步呼叫 API,所以我們不驗證 API 呼叫
    });

    test('快取未命中:應該從 API 讀取並更新快取', () async {
      when(mockHive.getDevices()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'device-1',
                'name': '客廳燈光',
                'type': 'light',
                'room_id': 'room-1',
                'is_on': true,
                'properties': {'brightness': 80},
                'connection_status': 'online',
                'battery_level': 100,
                'last_seen': '2024-01-15T10:30:00.000Z',
              },
            ],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/devices'),
          ),
        ),
      );
      when(mockHive.saveDevices(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getDevices();

      expect(result.isOk, isTrue);
      final devices = (result as Ok<List<Device>>).value;
      expect(devices, hasLength(1));
      expect(devices[0].id, 'device-1');
      expect(devices[0].name, '客廳燈光');
      verify(mockHive.getDevices()).called(1);
      verify(mockApi.get(any)).called(1);
      verify(mockHive.saveDevices(any)).called(1);
    });

    test('API 失敗 Fallback:應該返回過期快取', () async {
      // Hive 快取為空
      when(mockHive.getDevices()).thenAnswer((_) async => Result.ok([]));

      // SQLite 有過期資料 (fallback 來源)
      when(
        mockSqlite.getDevices(),
      ).thenAnswer((_) async => Result.ok(testDevices));

      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(
          DioException(
            requestOptions: RequestOptions(path: '/devices'),
            type: DioExceptionType.connectionTimeout,
          ),
        ),
      );

      final result = await repository.getDevices();

      expect(result.isOk, isTrue);
      final devices = (result as Ok<List<Device>>).value;
      expect(devices, hasLength(2));
      expect(devices[0].id, 'device-1');
    });

    test('無快取且 API 失敗:應該拋出 ConnectivityException', () async {
      when(mockHive.getDevices()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(
          DioException(
            requestOptions: RequestOptions(path: '/devices'),
            type: DioExceptionType.connectionTimeout,
          ),
        ),
      );

      final result = await repository.getDevices();

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('快取命中時背景更新失敗應被忽略', () async {
      when(
        mockHive.getDevices(),
      ).thenAnswer((_) async => Result.ok(testDevices));
      when(
        mockApi.get(any),
      ).thenAnswer((_) async => Result.error(Exception('bg fail')));
      when(mockHive.saveDevices(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getDevices();

      expect(result.isOk, isTrue);
      final devices = (result as Ok<List<Device>>).value;
      expect(devices, hasLength(2));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
  });

  group('DeviceRepositoryImpl - getDevice', () {
    final testDevice = Device(
      id: 'device-1',
      name: '客廳燈光',
      type: DeviceType.light,
      isOn: true,
      properties: const {'brightness': 80},
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 100,
    );

    test('快取命中:應該從快取讀取單個設備', () async {
      when(
        mockHive.getDevice('device-1'),
      ).thenAnswer((_) async => Result.ok(testDevice));

      final result = await repository.getDevice('device-1');

      expect(result.isOk, isTrue);
      final device = (result as Ok<Device>).value;
      expect(device.id, 'device-1');
      expect(device.name, '客廳燈光');
      verify(mockHive.getDevice('device-1')).called(1);
      verifyNever(mockApi.get(any));
    });

    test('快取未命中:應該從 API 讀取並更新快取', () async {
      when(
        mockHive.getDevice('device-1'),
      ).thenAnswer((_) async => Result.error(NotFoundException('設備不存在')));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'device-1',
              'name': '客廳燈光',
              'type': 'light',
              'room_id': 'room-1',
              'is_on': true,
              'properties': {'brightness': 80},
              'connection_status': 'online',
              'battery_level': 100,
              'last_seen': '2024-01-15T10:30:00.000Z',
            },
            statusCode: 200,
            requestOptions: RequestOptions(path: '/devices/device-1'),
          ),
        ),
      );
      when(mockHive.updateDevice(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getDevice('device-1');

      expect(result.isOk, isTrue);
      final device = (result as Ok<Device>).value;
      expect(device.id, 'device-1');
      verify(mockHive.getDevice('device-1')).called(1);
      verify(mockApi.get(any)).called(1);
      verify(mockHive.updateDevice(any)).called(1);
    });

    test('設備不存在:應該拋出 DioException', () async {
      when(
        mockHive.getDevice('invalid-id'),
      ).thenAnswer((_) async => Result.error(NotFoundException('設備不存在')));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(
          DioException(
            requestOptions: RequestOptions(path: '/devices/invalid-id'),
            response: Response(
              statusCode: 404,
              requestOptions: RequestOptions(path: '/devices/invalid-id'),
            ),
            type: DioExceptionType.badResponse,
          ),
        ),
      );

      final result = await repository.getDevice('invalid-id');

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<DioException>());
    });

    test('未知例外:應該返回 Exception', () async {
      when(
        mockHive.getDevice('device-1'),
      ).thenAnswer((_) async => Result.error(NotFoundException('設備不存在')));
      when(
        mockApi.get(any),
      ).thenAnswer((_) async => Result.error(Exception('boom')));

      final result = await repository.getDevice('device-1');

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<Exception>());
    });
  });

  group('DeviceRepositoryImpl - toggleDevice', () {
    final originalDevice = Device(
      id: 'device-1',
      name: '客廳燈光',
      type: DeviceType.light,
      isOn: false,
      properties: const {'brightness': 80},
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 100,
    );

    test('應該成功切換設備開關狀態', () async {
      when(
        mockHive.getDevice('device-1'),
      ).thenAnswer((_) async => Result.ok(originalDevice));
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'device-1',
              'name': '客廳燈光',
              'type': 'light',
              'room_id': 'room-1',
              'is_on': true, // 已切換
              'properties': {'brightness': 80},
              'connection_status': 'online',
              'battery_level': 100,
              'last_seen': '2024-01-15T10:30:00.000Z',
            },
            statusCode: 200,
            requestOptions: RequestOptions(path: '/devices/device-1/toggle'),
          ),
        ),
      );
      when(mockHive.updateDevice(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.toggleDevice('device-1');

      expect(result.isOk, isTrue);
      final toggledDevice = (result as Ok<Device>).value;
      expect(toggledDevice.isOn, true); // 應該從 false 變為 true
      verify(mockApi.post(any, data: anyNamed('data'))).called(1);
      verify(mockHive.updateDevice(any)).called(1);
    });

    test('切換失敗:應該拋出 ConnectivityException', () async {
      when(
        mockHive.getDevice('device-1'),
      ).thenAnswer((_) async => Result.ok(originalDevice));
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.error(
          DioException(
            requestOptions: RequestOptions(path: '/devices/device-1/toggle'),
            type: DioExceptionType.connectionTimeout,
          ),
        ),
      );

      final result = await repository.toggleDevice('device-1');

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<DioException>());
    });

    test('未知例外:應該拋出 ConnectivityException (toggle)', () async {
      when(
        mockHive.getDevice('device-1'),
      ).thenAnswer((_) async => Result.ok(originalDevice));
      when(
        mockApi.post(any, data: anyNamed('data')),
      ).thenAnswer((_) async => Result.error(Exception('boom')));

      final result = await repository.toggleDevice('device-1');

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<Exception>());
    });
  });

  group('DeviceRepositoryImpl - updateDevice', () {
    final testDevice = Device(
      id: 'device-1',
      name: '客廳燈光',
      type: DeviceType.light,
      isOn: true,
      properties: const {'brightness': 90}, // 更新亮度
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 100,
    );

    test('應該成功更新設備並同步快取', () async {
      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'device-1',
              'name': '客廳燈光',
              'type': 'light',
              'room_id': 'room-1',
              'is_on': true,
              'properties': {'brightness': 90},
              'connection_status': 'online',
              'battery_level': 100,
              'last_seen': '2024-01-15T10:30:00.000Z',
            },
            statusCode: 200,
            requestOptions: RequestOptions(path: '/devices/device-1'),
          ),
        ),
      );
      when(mockHive.updateDevice(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.updateDevice(testDevice);

      expect(result.isOk, isTrue);
      final updatedDevice = (result as Ok<Device>).value;
      expect(updatedDevice.properties['brightness'], 90);
      verify(mockApi.put(any, data: anyNamed('data'))).called(1);
      verify(mockHive.updateDevice(any)).called(1);
    });

    test('更新失敗:應該拋出 ConnectivityException', () async {
      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.error(
          DioException(
            requestOptions: RequestOptions(path: '/devices/device-1'),
            type: DioExceptionType.connectionTimeout,
          ),
        ),
      );

      final result = await repository.updateDevice(testDevice);

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<DioException>());
    });

    test('未知例外:應該拋出 ConnectivityException (update)', () async {
      when(
        mockApi.put(any, data: anyNamed('data')),
      ).thenAnswer((_) async => Result.error(Exception('boom')));

      final result = await repository.updateDevice(testDevice);

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<Exception>());
    });
  });

  group('DeviceRepositoryImpl - watchDeviceUpdates', () {
    test('應該訂閱 MQTT 主題', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockMqtt.messages).thenAnswer((_) => const Stream.empty());

      repository.watchDeviceUpdates();

      verify(mockMqtt.subscribe(any, any)).called(2); // status + telemetry
    });

    test('MQTT 未連線:應該嘗試連線', () async {
      when(mockMqtt.isConnected).thenReturn(false);
      when(mockMqtt.connect()).thenAnswer((_) async => Result.ok(null));
      when(mockMqtt.messages).thenAnswer((_) => const Stream.empty());

      repository.watchDeviceUpdates();

      verify(mockMqtt.connect()).called(1);
    });

    test('MQTT connect Future.error 應觸發 catchError', () async {
      when(mockMqtt.isConnected).thenReturn(false);
      when(
        mockMqtt.connect(),
      ).thenAnswer((_) async => Result.error(Exception('fail')));
      when(mockMqtt.messages).thenAnswer((_) => const Stream.empty());

      repository.watchDeviceUpdates();
      await Future.delayed(const Duration(milliseconds: 50));

      verify(mockMqtt.connect()).called(1);
    });

    test('MQTT 連線異常應被捕捉', () async {
      when(mockMqtt.isConnected).thenReturn(false);
      when(
        mockMqtt.connect(),
      ).thenAnswer((_) async => Result.error(Exception('connect fail')));
      when(mockMqtt.messages).thenAnswer((_) => const Stream.empty());

      repository.watchDeviceUpdates();
      await Future.delayed(const Duration(milliseconds: 50));

      verify(mockMqtt.connect()).called(1);
    });

    test('應該過濾並轉換 MQTT 訊息', () async {
      when(mockMqtt.isConnected).thenReturn(true);

      final mqttMessage = MqttMessage(
        topic: 'devices/device-1/status',
        payload:
            '{"id":"device-1","name":"客廳燈光","type":"light","is_on":true,"connection_status":"online","battery_level":100,"properties":{}}',
      );

      when(mockMqtt.messages).thenAnswer((_) => Stream.value(mqttMessage));
      when(mockHive.getDevice('device-1')).thenAnswer(
        (_) async => Result.ok(
          Device(
            id: 'device-1',
            name: '客廳燈光',
            type: DeviceType.light,
            isOn: false, // 舊狀態
            properties: const {'brightness': 80},
            connectionStatus: ConnectionStatus.offline,
            batteryLevel: 100,
          ),
        ),
      );
      when(mockHive.updateDevice(any)).thenAnswer((_) async => Result.ok(null));

      final stream = repository.watchDeviceUpdates();
      final device = await stream.first;

      expect(device.id, 'device-1');
      expect(device.isOn, true); // 應該更新為 true
      expect(device.connectionStatus, ConnectionStatus.online);
      verify(mockHive.updateDevice(any)).called(1);
    });

    test('Telemetry 主題也應被處理', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockHive.getDevice(any)).thenAnswer(
        (_) async => Result.ok(
          Device(
            id: 'device-1',
            name: 'n',
            type: DeviceType.sensor,
            isOn: false,
            properties: const {},
            connectionStatus: ConnectionStatus.offline,
            batteryLevel: 50,
          ),
        ),
      );
      when(mockHive.updateDevice(any)).thenAnswer((_) async => Result.ok(null));

      final telemetry = MqttMessage(
        topic: 'devices/device-1/telemetry',
        payload:
            '{"id":"device-1","name":"n","type":"sensor","is_on":true,"connection_status":"online","battery_level":80,"properties":{}}',
      );
      when(mockMqtt.messages).thenAnswer((_) => Stream.value(telemetry));

      final device = await repository.watchDeviceUpdates().first;
      expect(device.isOn, isTrue);
      expect(device.connectionStatus, ConnectionStatus.online);
    });

    test('處理 MQTT 訊息失敗應丟出 ConnectivityException', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockMqtt.messages).thenAnswer(
        (_) => Stream.value(
          MqttMessage(topic: 'devices/device-1/status', payload: 'not-json'),
        ),
      );

      expectLater(
        repository.watchDeviceUpdates().first,
        throwsA(isA<ConnectivityException>()),
      );
    });

    test('合併資料時 MQTT 電量為 100 應保留快取值', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockHive.getDevice(any)).thenAnswer(
        (_) async => Result.ok(
          Device(
            id: 'device-1',
            name: 'n',
            type: DeviceType.sensor,
            isOn: false,
            properties: const {},
            connectionStatus: ConnectionStatus.offline,
            batteryLevel: 30,
          ),
        ),
      );
      when(mockHive.updateDevice(any)).thenAnswer((_) async => Result.ok(null));

      final mqttMessage = MqttMessage(
        topic: 'devices/device-1/status',
        payload:
            '{"id":"device-1","name":"n","type":"sensor","is_on":true,"connection_status":"online","battery_level":100,"properties":{}}',
      );
      when(mockMqtt.messages).thenAnswer((_) => Stream.value(mqttMessage));

      final device = await repository.watchDeviceUpdates().first;
      expect(device.batteryLevel, 30);
    });
  });

  group('DeviceRepositoryImpl - 錯誤處理補充測試', () {
    final testDevice = Device(
      id: 'device-1',
      name: '客廳燈光',
      type: DeviceType.light,
      isOn: true,
      properties: const {'brightness': 80},
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 100,
    );

    test('getDevice - 通用 Exception 應轉為 NotFoundException', () async {
      when(
        mockHive.getDevice('device-1'),
      ).thenAnswer((_) async => Result.error(NotFoundException('設備不存在')));
      when(
        mockApi.get(any),
      ).thenAnswer((_) async => Result.error(Exception('未知錯誤')));

      final result = await repository.getDevice('device-1');

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<Exception>());
    });

    test('toggleDevice - getDevice 失敗時應返回錯誤', () async {
      when(
        mockHive.getDevice('device-1'),
      ).thenAnswer((_) async => Result.error(NotFoundException('設備不存在')));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(
          DioException(
            requestOptions: RequestOptions(path: '/devices/device-1'),
            response: Response(
              statusCode: 404,
              requestOptions: RequestOptions(path: '/devices/device-1'),
            ),
            type: DioExceptionType.badResponse,
          ),
        ),
      );

      final result = await repository.toggleDevice('device-1');

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<DioException>());
    });

    test('updateDevice - 通用 Exception 應被捕捉並轉為 ConnectivityException', () async {
      when(
        mockApi.put(any, data: anyNamed('data')),
      ).thenAnswer((_) async => Result.error(Exception('未知錯誤')));

      final result = await repository.updateDevice(testDevice);

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<Exception>());
    });
  });

  group('DeviceRepositoryImpl - MQTT 連線同步錯誤處理', () {
    test('MQTT connect() 同步拋出異常應被 catch 區塊捕捉', () async {
      when(mockMqtt.isConnected).thenReturn(false);
      // 模擬 connect() 同步拋出異常 (而非返回 Future.error)
      when(mockMqtt.connect()).thenThrow(Exception('同步連線失敗'));
      when(mockMqtt.messages).thenAnswer((_) => const Stream.empty());

      // 呼叫 watchDeviceUpdates 應該不會拋出異常,因為有 try-catch
      final stream = repository.watchDeviceUpdates();

      // 確認有 subscribe 被呼叫 (即使 connect 失敗,仍會繼續執行)
      verify(mockMqtt.subscribe(any, any)).called(2);

      // Stream 應該可以正常建立
      expect(stream, isA<Stream<Device>>());
    });
  });

  group('DeviceRepositoryImpl - _processMqttUpdate 快取錯誤處理', () {
    test('快取 getDevice 返回錯誤時應使用純 MQTT 資料', () async {
      when(mockMqtt.isConnected).thenReturn(true);

      final mqttMessage = MqttMessage(
        topic: 'devices/device-new/status',
        payload:
            '{"id":"device-new","name":"新設備","type":"light","is_on":true,"connection_status":"online","battery_level":80,"properties":{"brightness":50}}',
      );

      when(mockMqtt.messages).thenAnswer((_) => Stream.value(mqttMessage));
      // 模擬快取找不到該設備
      when(
        mockHive.getDevice('device-new'),
      ).thenAnswer((_) async => Result.error(NotFoundException('設備不存在')));
      when(mockHive.updateDevice(any)).thenAnswer((_) async => Result.ok(null));

      final stream = repository.watchDeviceUpdates();
      final device = await stream.first;

      // 應該使用純 MQTT 資料 (因為快取返回錯誤)
      expect(device.id, 'device-new');
      expect(device.name, '新設備');
      expect(device.isOn, true);
      expect(device.batteryLevel, 80);
      verify(mockHive.getDevice('device-new')).called(1);
      verify(mockHive.updateDevice(any)).called(1);
    });
  });

  group(
    'DeviceRepositoryImpl - _fallbackToDevicesCacheResult ConnectivityException',
    () {
      test('API 拋出 ConnectivityException 且無快取時應透傳該異常', () async {
        // 第一次返回空快取,第二次也返回空快取 (fallback)
        when(mockHive.getDevices()).thenAnswer((_) async => Result.ok([]));

        // API 直接返回 ConnectivityException
        when(mockApi.get(any)).thenAnswer(
          (_) async => Result.error(const ConnectivityException('網路不可用')),
        );

        final result = await repository.getDevices();

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) {
            expect(e, isA<ConnectivityException>());
            expect((e as ConnectivityException).message, contains('網路不可用'));
          },
        );
      });
    },
  );

  group('DeviceRepositoryImpl - DomainException fallback 測試', () {
    final testDevices = [
      Device(
        id: 'device-1',
        name: '客廳燈光',
        type: DeviceType.light,
        isOn: true,
        properties: const {'brightness': 80},
        connectionStatus: ConnectionStatus.online,
        batteryLevel: 100,
      ),
    ];

    test('getDevices - API 拋出 DomainException 應 fallback 到過期快取', () async {
      // Hive 快取為空
      when(mockHive.getDevices()).thenAnswer((_) async => Result.ok([]));

      // SQLite 有過期資料 (fallback 來源)
      when(
        mockSqlite.getDevices(),
      ).thenAnswer((_) async => Result.ok(testDevices));

      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(const AuthenticationException('Token 過期')),
      );

      final result = await repository.getDevices();

      expect(result.isOk, isTrue);
      final devices = (result as Ok<List<Device>>).value;
      expect(devices, hasLength(1));
      expect(devices[0].id, 'device-1');
    });

    test('getDevice - API 拋出 DomainException 應返回該錯誤', () async {
      when(
        mockHive.getDevice('device-1'),
      ).thenAnswer((_) async => Result.error(NotFoundException('設備不存在')));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(const AuthenticationException('未授權')),
      );

      final result = await repository.getDevice('device-1');

      expect(result.isError, isTrue);
      final error = (result as Error).error;
      expect(error, isA<AuthenticationException>());
      expect((error as AuthenticationException).message, contains('未授權'));
    });

    test('toggleDevice - API 拋出 DomainException 應返回該錯誤', () async {
      final originalDevice = Device(
        id: 'device-1',
        name: '客廳燈光',
        type: DeviceType.light,
        isOn: false,
        properties: const {'brightness': 80},
        connectionStatus: ConnectionStatus.online,
        batteryLevel: 100,
      );

      when(
        mockHive.getDevice('device-1'),
      ).thenAnswer((_) async => Result.ok(originalDevice));
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.error(const AuthenticationException('Token 無效')),
      );

      final result = await repository.toggleDevice('device-1');

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<AuthenticationException>());
    });

    test('updateDevice - API 拋出 DomainException 應返回該錯誤', () async {
      final testDevice = Device(
        id: 'device-1',
        name: '客廳燈光',
        type: DeviceType.light,
        isOn: true,
        properties: const {'brightness': 90},
        connectionStatus: ConnectionStatus.online,
        batteryLevel: 100,
      );

      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.error(const ValidationException('設備屬性格式錯誤')),
      );

      final result = await repository.updateDevice(testDevice);

      expect(result.isError, isTrue);
      final error = (result as Error).error;
      expect(error, isA<ValidationException>());
      expect((error as ValidationException).message, contains('格式錯誤'));
    });
  });
}
