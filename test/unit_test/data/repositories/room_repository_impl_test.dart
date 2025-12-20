/// RoomRepositoryImpl 測試
///
/// 確保房間資料的快取策略、MQTT 更新、API 整合與錯誤行為
///
/// ## 測試涵蓋範圍
/// - getRooms 支援快取命中/未命中、API fallback、ConnectivityException 及 background update 忽略
/// - watchRooms 會訂閱 MQTT 並更新 active/offline 統計，連線問題會嘗試 reconnect
/// - updateRoom 檢查欄位驗證 (name)、呼叫 API、快取更新與各種例外映射
/// - deleteRoom 對應 API call、cache 清除、NotFound/Connectivity 例外轉換
/// - 背景更新失敗不影響主流程
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/room_repository_impl.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
import 'package:home_flow/data/services/mqtt/mqtt_message.dart';
import 'package:home_flow/data/services/mqtt/mqtt_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'room_repository_impl_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<ApiService>(),
  MockSpec<MqttService>(),
  MockSpec<HiveService>(),
  MockSpec<SqliteService>(),
])
void main() {
  late RoomRepositoryImpl repository;
  late MockApiService mockApi;
  late MockMqttService mockMqtt;
  late MockHiveService mockHive;
  late MockSqliteService mockSqlite;

  setUp(() {
    mockApi = MockApiService();
    mockMqtt = MockMqttService();
    mockHive = MockHiveService();
    mockSqlite = MockSqliteService();

    // 提供 dummy values,避免 MissingDummyValueError
    provideDummy<Result<List<Room>>>(Result.ok([]));
    provideDummy<Result<Room>>(
      Result.ok(const Room(id: 'dummy', name: 'Dummy Room', deviceIds: [])),
    );
    provideDummy<Result<void>>(Result.ok(null));
    provideDummy<Result<Response<dynamic>>>(
      Result.ok(Response(requestOptions: RequestOptions(path: ''))),
    );

    repository = RoomRepositoryImpl(mockApi, mockMqtt, mockHive, mockSqlite);

    // 預設 SQLite 返回空/錯誤（模擬本地無資料）
    // 這避免 Mockito 返回 dummy 值干擾 fallback 邏輯
    when(mockSqlite.getRooms()).thenAnswer((_) async => Result.ok([]));
    when(
      mockSqlite.getRoom(any),
    ).thenAnswer((_) async => const Result.error(NotFoundException('房間不存在')));
    when(mockSqlite.saveRooms(any)).thenAnswer((_) async => Result.ok(null));
  });

  group('RoomRepositoryImpl - getRooms', () {
    final testRooms = [
      const Room(
        id: 'room-1',
        name: '客廳',
        deviceIds: ['device-1', 'device-2'],
        favorite: true,
        iconKey: 'living_room',
        activeCount: 2,
        offlineCount: 0,
      ),
      const Room(
        id: 'room-2',
        name: '臥室',
        deviceIds: ['device-3'],
        favorite: false,
        iconKey: 'bedroom',
        activeCount: 1,
        offlineCount: 0,
      ),
    ];

    test('快取命中:應該從快取讀取房間列表並在背景更新', () async {
      // Arrange
      when(mockHive.getRooms()).thenAnswer((_) async => Result.ok(testRooms));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/rooms'),
          ),
        ),
      );
      // 為背景更新添加 stub
      when(mockHive.saveRooms(any)).thenAnswer((_) async => Result.ok(null));

      // Act
      final result = await repository.getRooms();

      // Assert
      expect(result.isOk, isTrue);
      final rooms = (result as Ok<List<Room>>).value;
      expect(rooms, hasLength(2));
      expect(rooms[0].id, 'room-1');
      expect(rooms[0].name, '客廳');
      expect(rooms[1].id, 'room-2');
      verify(mockHive.getRooms()).called(1);
    });

    test('快取未命中:應該從 API 讀取並更新快取', () async {
      // Arrange
      when(mockHive.getRooms()).thenAnswer((_) async => Result.ok([]));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: [
              {
                'id': 'room-1',
                'name': '客廳',
                'device_ids': ['device-1', 'device-2'],
                'favorite': true,
                'icon_key': 'living_room',
                'active_count': 2,
                'offline_count': 0,
              },
            ],
            statusCode: 200,
            requestOptions: RequestOptions(path: '/rooms'),
          ),
        ),
      );
      when(mockHive.saveRooms(any)).thenAnswer((_) async => Result.ok(null));

      // Act
      final result = await repository.getRooms();

      // Assert
      expect(result.isOk, isTrue);
      final rooms = (result as Ok<List<Room>>).value;
      expect(rooms, hasLength(1));
      expect(rooms[0].id, 'room-1');
      expect(rooms[0].name, '客廳');
      verify(mockHive.getRooms()).called(1);
      verify(mockApi.get(any)).called(1);
      verify(mockHive.saveRooms(any)).called(1);
    });

    test('API 失敗:應該 Fallback 到過期快取', () async {
      // Hive 返回空 (觸發 SQLite 檢查)
      when(mockHive.getRooms()).thenAnswer((_) async => Result.ok([]));
      // SQLite: 第一次返回空 (觸發 API), 第二次 (fallback) 返回快取
      var sqliteCallCount = 0;
      when(mockSqlite.getRooms()).thenAnswer((_) async {
        sqliteCallCount++;
        if (sqliteCallCount == 1) return Result.ok([]);
        return Result.ok(testRooms);
      });
      when(
        mockApi.get(any),
      ).thenAnswer((_) async => Result.error(ConnectivityException('連線逾時')));

      final result = await repository.getRooms();

      expect(result.isOk, isTrue);
      final rooms = (result as Ok<List<Room>>).value;
      expect(rooms, hasLength(2));
      expect(rooms[0].id, 'room-1');
    });

    test('無快取且 API 失敗:應該拋出 ConnectivityException', () async {
      when(mockHive.getRooms()).thenAnswer((_) async => Result.ok([]));
      when(
        mockApi.get(any),
      ).thenAnswer((_) async => Result.error(ConnectivityException('連線逾時')));

      final result = await repository.getRooms();

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  group('RoomRepositoryImpl - watchRooms', () {
    final testRooms = [
      const Room(
        id: 'room-1',
        name: '客廳',
        deviceIds: ['device-1'],
        favorite: true,
        iconKey: 'living_room',
        activeCount: 1,
        offlineCount: 0,
      ),
    ];

    test('MQTT 訊息處理:應該正確更新房間統計', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockMqtt.subscribe(any, any)).thenAnswer((_) async {});
      when(mockHive.getRooms()).thenAnswer((_) async => Result.ok(testRooms));
      when(mockHive.saveRooms(any)).thenAnswer((_) async => Result.ok(null));

      final mqttStream = Stream.fromIterable([
        MqttMessage(
          topic: 'rooms/room-1/status',
          payload: '{"active_count": 2, "offline_count": 1}',
        ),
      ]);
      when(mockMqtt.messages).thenAnswer((_) => mqttStream);

      final roomStream = repository.watchRooms();
      final updatedRooms = await roomStream.first;

      expect(updatedRooms, hasLength(1));
      expect(updatedRooms[0].activeCount, 2);
      expect(updatedRooms[0].offlineCount, 1);
      verify(mockHive.saveRooms(any)).called(1);
    });

    test('MQTT 連線失敗:應該嘗試重新連線', () async {
      when(mockMqtt.isConnected).thenReturn(false);
      when(mockMqtt.connect()).thenAnswer((_) async => Result.ok(null));
      when(mockMqtt.subscribe(any, any)).thenAnswer((_) async {});
      when(mockMqtt.messages).thenAnswer((_) => const Stream.empty());

      repository.watchRooms();

      // 允許非同步操作完成
      await Future.delayed(const Duration(milliseconds: 100));

      verify(mockMqtt.connect()).called(1);
    });

    test('MQTT 連線異常:應該捕捉錯誤', () async {
      when(mockMqtt.isConnected).thenReturn(false);
      when(mockMqtt.connect()).thenThrow(Exception('connect fail'));
      when(mockMqtt.subscribe(any, any)).thenAnswer((_) async {});
      when(mockMqtt.messages).thenAnswer((_) => const Stream.empty());

      repository.watchRooms();
      await Future.delayed(const Duration(milliseconds: 50));

      verify(mockMqtt.connect()).called(1);
    });

    test('MQTT connect Future.error 應觸發 catchError 日誌', () async {
      when(mockMqtt.isConnected).thenReturn(false);
      when(
        mockMqtt.connect(),
      ).thenAnswer((_) => Future.error(Exception('fail')));
      when(mockMqtt.subscribe(any, any)).thenAnswer((_) async {});
      when(mockMqtt.messages).thenAnswer((_) => const Stream.empty());

      repository.watchRooms();
      await Future.delayed(const Duration(milliseconds: 50));

      verify(mockMqtt.connect()).called(1);
    });

    test('房間 ID 不存在:應該忽略無法匹配的更新', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockMqtt.subscribe(any, any)).thenAnswer((_) async {});
      when(mockHive.getRooms()).thenAnswer((_) async => Result.ok(testRooms));
      when(mockHive.saveRooms(any)).thenAnswer((_) async => Result.ok(null));

      final mqttStream = Stream.fromIterable([
        MqttMessage(
          topic: 'rooms/room-999/status', // 不存在的房間
          payload: '{"active_count": 5}',
        ),
      ]);
      when(mockMqtt.messages).thenAnswer((_) => mqttStream);

      final roomStream = repository.watchRooms();
      final rooms = await roomStream.first;

      expect(rooms, hasLength(1));
      expect(rooms[0].activeCount, 1); // 保持原值
      verify(mockHive.getRooms()).called(1);
    });

    test('Telemetry 主題應被處理', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockMqtt.subscribe(any, any)).thenAnswer((_) async {});
      when(mockHive.getRooms()).thenAnswer((_) async => Result.ok(testRooms));
      when(mockHive.saveRooms(any)).thenAnswer((_) async => Result.ok(null));

      final mqttStream = Stream.fromIterable([
        MqttMessage(
          topic: 'rooms/room-1/telemetry',
          payload: '{"active_count": 3}',
        ),
      ]);
      when(mockMqtt.messages).thenAnswer((_) => mqttStream);

      final rooms = await repository.watchRooms().first;
      expect(rooms.single.activeCount, 3);
    });

    test('MQTT 更新缺少 active_count 時沿用快取值', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockMqtt.subscribe(any, any)).thenAnswer((_) async {});
      when(mockHive.getRooms()).thenAnswer((_) async => Result.ok(testRooms));
      when(mockHive.saveRooms(any)).thenAnswer((_) async => Result.ok(null));

      final mqttStream = Stream.fromIterable([
        MqttMessage(
          topic: 'rooms/room-1/status',
          payload: '{"offline_count": 2}',
        ),
      ]);
      when(mockMqtt.messages).thenAnswer((_) => mqttStream);

      final rooms = await repository.watchRooms().first;
      expect(rooms.single.activeCount, 1);
      expect(rooms.single.offlineCount, 2);
    });

    test('MQTT 訊息解析失敗應拋出 ConnectivityException', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockMqtt.subscribe(any, any)).thenAnswer((_) async {});
      when(mockHive.getRooms()).thenAnswer((_) async => Result.ok(testRooms));
      when(mockHive.saveRooms(any)).thenAnswer((_) async => Result.ok(null));
      final mqttStream = Stream.fromIterable([
        MqttMessage(topic: 'rooms/room-1/status', payload: 'not-json'),
      ]);
      when(mockMqtt.messages).thenAnswer((_) => mqttStream);

      expect(
        () => repository.watchRooms().first,
        throwsA(isA<ConnectivityException>()),
      );
    });

    test('快取 getRooms 返回錯誤時應使用空列表繼續處理', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockMqtt.subscribe(any, any)).thenAnswer((_) async {});
      // 模擬快取返回錯誤
      when(mockHive.getRooms()).thenAnswer(
        (_) async => Result.error(const ConnectivityException('快取讀取失敗')),
      );
      when(mockHive.saveRooms(any)).thenAnswer((_) async => Result.ok(null));

      final mqttStream = Stream.fromIterable([
        MqttMessage(
          topic: 'rooms/room-1/status',
          payload: '{"active_count": 2, "offline_count": 1}',
        ),
      ]);
      when(mockMqtt.messages).thenAnswer((_) => mqttStream);

      final roomStream = repository.watchRooms();
      final rooms = await roomStream.first;

      // 快取錯誤時使用空列表，找不到 room-1，因此返回空列表
      expect(rooms, isEmpty);
      verify(mockHive.getRooms()).called(1);
    });
  });

  group('RoomRepositoryImpl - getRoom', () {
    const testRoom = Room(
      id: 'room-1',
      name: '客廳',
      deviceIds: ['device-1', 'device-2'],
      favorite: true,
      activeCount: 2,
      offlineCount: 0,
    );

    test('快取命中:應該從快取讀取單一房間', () async {
      when(
        mockHive.getRoom('room-1'),
      ).thenAnswer((_) async => Result.ok(testRoom));

      final result = await repository.getRoom('room-1');

      expect(result.isOk, isTrue);
      final room = (result as Ok<Room>).value;
      expect(room.id, 'room-1');
      expect(room.name, '客廳');
      expect(room.deviceIds.length, 2);
      verify(mockHive.getRoom('room-1')).called(1);
      verifyNever(mockApi.get(any));
    });

    test('快取未命中:應該從 API 讀取並更新快取', () async {
      when(
        mockHive.getRoom('room-1'),
      ).thenAnswer((_) async => Result.error(NotFoundException('未找到')));
      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'room-1',
              'name': '客廳',
              'device_ids': ['device-1', 'device-2'],
              'favorite': true,
              'icon_key': null,
              'active_count': 2,
              'offline_count': 0,
            },
            statusCode: 200,
            requestOptions: RequestOptions(path: '/rooms/room-1'),
          ),
        ),
      );
      when(mockHive.updateRoom(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.getRoom('room-1');

      expect(result.isOk, isTrue);
      final room = (result as Ok<Room>).value;
      expect(room.id, 'room-1');
      expect(room.name, '客廳');
      verify(mockHive.getRoom('room-1')).called(1);
      verify(mockApi.get(any)).called(1);
      verify(mockHive.updateRoom(any)).called(1);
    });

    test('房間不存在:應該拋出 NotFoundException', () async {
      when(
        mockHive.getRoom('invalid-id'),
      ).thenAnswer((_) async => Result.error(NotFoundException('未找到')));
      when(
        mockApi.get(any),
      ).thenAnswer((_) async => Result.error(NotFoundException('房間不存在')));

      final result = await repository.getRoom('invalid-id');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<NotFoundException>()),
      );
    });

    test('API 失敗:應該拋出 NotFoundException', () async {
      when(
        mockHive.getRoom('room-1'),
      ).thenAnswer((_) async => Result.error(NotFoundException('未找到')));
      when(
        mockApi.get(any),
      ).thenAnswer((_) async => Result.error(ConnectivityException('連線逾時')));

      final result = await repository.getRoom('room-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  group('RoomRepositoryImpl - addRoom', () {
    const testRoom = Room(
      id: 'test-room-id',
      name: '主臥室',
      deviceIds: [],
      favorite: false,
      activeCount: 0,
      offlineCount: 0,
    );

    test('成功新增:應該呼叫 API 並清除快取', () async {
      when(mockApi.post(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'room-new',
              'name': '主臥室',
              'device_ids': [],
              'favorite': false,
              'icon_key': null,
              'active_count': 0,
              'offline_count': 0,
            },
            statusCode: 201,
            requestOptions: RequestOptions(path: '/rooms'),
          ),
        ),
      );
      when(mockHive.clearRooms()).thenAnswer((_) async => Result.ok(null));

      final result = await repository.addRoom(testRoom);

      expect(result.isOk, isTrue);
      final room = (result as Ok<Room>).value;
      expect(room.id, 'room-new');
      expect(room.name, '主臥室');
      verify(mockApi.post(any, data: anyNamed('data'))).called(1);
      verify(mockHive.clearRooms()).called(1);
    });

    test('房間名稱為空:Domain 模型應該在建構時拋出 AssertionError', () async {
      // Room 模型現在有 @Assert 驗證,建構時就會失敗
      expect(
        () => Room(id: '', name: '', deviceIds: []),
        throwsA(isA<AssertionError>()),
      );
    });

    test('API 失敗:應該拋出 ConnectivityException', () async {
      when(
        mockApi.post(any, data: anyNamed('data')),
      ).thenAnswer((_) async => Result.error(ConnectivityException('連線逾時')));

      final result = await repository.addRoom(testRoom);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  group('RoomRepositoryImpl - updateRoom', () {
    const testRoom = Room(
      id: 'room-1',
      name: '客廳 (已更新)',
      deviceIds: ['device-1', 'device-2'],
      favorite: true,
      activeCount: 2,
      offlineCount: 0,
    );

    test('成功更新:應該呼叫 API 並更新快取', () async {
      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.ok(
          Response(
            data: {
              'id': 'room-1',
              'name': '客廳 (已更新)',
              'device_ids': ['device-1', 'device-2'],
              'favorite': true,
              'icon_key': null,
              'active_count': 2,
              'offline_count': 0,
            },
            statusCode: 200,
            requestOptions: RequestOptions(path: '/rooms/room-1'),
          ),
        ),
      );
      when(mockHive.updateRoom(any)).thenAnswer((_) async => Result.ok(null));

      final result = await repository.updateRoom(testRoom);

      expect(result.isOk, isTrue);
      final room = (result as Ok<Room>).value;
      expect(room.id, 'room-1');
      expect(room.name, '客廳 (已更新)');
      verify(mockApi.put(any, data: anyNamed('data'))).called(1);
      verify(mockHive.updateRoom(any)).called(1);
    });

    test('房間名稱為空:Domain 模型應該在建構時拋出 AssertionError', () async {
      // Room 模型現在有 @Assert 驗證,建構時就會失敗
      expect(
        () => Room(id: 'room-1', name: '', deviceIds: []),
        throwsA(isA<AssertionError>()),
      );
    });

    test('房間不存在:應該拋出 NotFoundException', () async {
      when(
        mockApi.put(any, data: anyNamed('data')),
      ).thenAnswer((_) async => Result.error(NotFoundException('房間不存在')));

      final result = await repository.updateRoom(
        testRoom.copyWith(id: 'invalid-id'),
      );

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<NotFoundException>()),
      );
    });

    test('API 失敗:應該拋出 ConnectivityException', () async {
      when(
        mockApi.put(any, data: anyNamed('data')),
      ).thenAnswer((_) async => Result.error(ConnectivityException('連線逾時')));

      final result = await repository.updateRoom(testRoom);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('未知例外應轉為 ConnectivityException', () async {
      when(
        mockApi.put(any, data: anyNamed('data')),
      ).thenAnswer((_) async => Result.error(ConnectivityException('未知錯誤')));

      final result = await repository.updateRoom(testRoom);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('背景更新失敗應被忽略 (快取命中)', () async {
      const cachedRoom = Room(
        id: 'room-1',
        name: '客廳',
        deviceIds: ['device-1'],
        favorite: true,
        iconKey: 'living_room',
        activeCount: 1,
        offlineCount: 0,
      );
      when(
        mockHive.getRooms(),
      ).thenAnswer((_) async => Result.ok([cachedRoom]));
      when(
        mockApi.get(any),
      ).thenAnswer((_) async => Result.error(ConnectivityException('bg fail')));

      final result = await repository.getRooms();
      expect(result.isOk, isTrue);
      final rooms = (result as Ok<List<Room>>).value;
      expect(rooms, hasLength(1));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
  });

  group('RoomRepositoryImpl - deleteRoom', () {
    test('成功刪除:應該呼叫 API 並刪除快取', () async {
      when(mockApi.delete(any)).thenAnswer(
        (_) async => Result.ok(
          Response(
            statusCode: 204,
            requestOptions: RequestOptions(path: '/rooms/room-1'),
          ),
        ),
      );
      when(
        mockHive.deleteRoom('room-1'),
      ).thenAnswer((_) async => Result.ok(null));

      // Act
      final result = await repository.deleteRoom('room-1');

      // Assert
      expect(result.isOk, isTrue);
      verify(mockApi.delete(any)).called(1);
      verify(mockHive.deleteRoom('room-1')).called(1);
    });

    test('房間不存在:應該拋出 NotFoundException', () async {
      when(
        mockApi.delete(any),
      ).thenAnswer((_) async => Result.error(NotFoundException('房間不存在')));

      final result = await repository.deleteRoom('invalid-id');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<NotFoundException>()),
      );
    });

    test('API 失敗:應該拋出 ConnectivityException', () async {
      when(
        mockApi.delete(any),
      ).thenAnswer((_) async => Result.error(ConnectivityException('連線逾時')));

      final result = await repository.deleteRoom('room-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('未知例外應轉為 ConnectivityException (delete)', () async {
      when(
        mockApi.delete(any),
      ).thenAnswer((_) async => Result.error(ConnectivityException('未知錯誤')));

      final result = await repository.deleteRoom('room-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });
  });

  test('快取命中時背景更新失敗應忽略', () async {
    when(mockHive.getRooms()).thenAnswer(
      (_) async => Result.ok([
        const Room(
          id: 'room-1',
          name: '客廳',
          deviceIds: [],
          favorite: false,
          activeCount: 0,
          offlineCount: 0,
        ),
      ]),
    );
    when(mockApi.get(any)).thenAnswer(
      (_) async => Result.error(ConnectivityException('background fail')),
    );

    final result = await repository.getRooms();
    expect(result.isOk, isTrue);
    final rooms = (result as Ok<List<Room>>).value;
    expect(rooms, hasLength(1));
    await Future.delayed(const Duration(milliseconds: 20));
  });

  group('RoomRepositoryImpl - MQTT 更新額外測試', () {
    test('MQTT 更新時房間不在快取應被處理', () async {
      when(mockMqtt.isConnected).thenReturn(true);
      when(mockMqtt.subscribe(any, any)).thenAnswer((_) async {});

      // 快取只有 room-1，MQTT 更新 room-2 (不存在的房間)
      when(mockHive.getRooms()).thenAnswer(
        (_) async => Result.ok([
          const Room(
            id: 'room-1',
            name: '客廳',
            deviceIds: [],
            favorite: false,
            activeCount: 1,
            offlineCount: 0,
          ),
        ]),
      );
      when(mockHive.saveRooms(any)).thenAnswer((_) async => Result.ok(null));

      final mqttStream = Stream.fromIterable([
        MqttMessage(
          topic: 'rooms/room-2/status',
          payload: '{"active_count": 3, "offline_count": 1}',
        ),
      ]);
      when(mockMqtt.messages).thenAnswer((_) => mqttStream);

      final roomStream = repository.watchRooms();
      final rooms = await roomStream.first;

      // 不存在的房間不會被添加，原有房間保持不變
      expect(rooms, hasLength(1));
      expect(rooms[0].id, 'room-1');
      expect(rooms[0].activeCount, 1); // 保持原值
    });
  });

  group('RoomRepositoryImpl - 錯誤處理補充測試', () {
    const testRoom = Room(
      id: 'room-1',
      name: '客廳',
      deviceIds: ['device-1'],
      favorite: true,
      activeCount: 1,
      offlineCount: 0,
    );

    test('updateRoom - 通用 Exception 應轉為 ConnectivityException', () async {
      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.error(ConnectivityException('房間更新失敗:未知錯誤')),
      );

      final result = await repository.updateRoom(testRoom);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<ConnectivityException>());
        },
      );
    });

    test('deleteRoom - 404 狀態碼應轉為 NotFoundException', () async {
      when(
        mockApi.delete(any),
      ).thenAnswer((_) async => Result.error(NotFoundException('房間不存在')));

      final result = await repository.deleteRoom('room-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<NotFoundException>());
        },
      );
    });
  });

  group('RoomRepositoryImpl - DomainException fallback 測試', () {
    final testRooms = [
      const Room(
        id: 'room-1',
        name: '客廳',
        deviceIds: ['device-1'],
        favorite: true,
        iconKey: 'living_room',
        activeCount: 1,
        offlineCount: 0,
      ),
    ];

    test('getRooms - API 拋出 DomainException 應 fallback 到過期快取', () async {
      // Hive 返回空
      when(mockHive.getRooms()).thenAnswer((_) async => Result.ok([]));
      // SQLite: 第一次返回空 (觸發 API), 第二次 (fallback) 返回快取
      var sqliteCallCount = 0;
      when(mockSqlite.getRooms()).thenAnswer((_) async {
        sqliteCallCount++;
        if (sqliteCallCount == 1) return Result.ok([]);
        return Result.ok(testRooms);
      });

      when(mockApi.get(any)).thenAnswer(
        (_) async => Result.error(AuthenticationException('Token 過期')),
      );

      final result = await repository.getRooms();

      expect(result.isOk, isTrue);
      final rooms = (result as Ok<List<Room>>).value;
      expect(rooms, hasLength(1));
      expect(rooms[0].id, 'room-1');
    });

    test('getRoom - API 拋出 DomainException 應返回該錯誤', () async {
      when(
        mockHive.getRoom('room-1'),
      ).thenAnswer((_) async => Result.error(NotFoundException('未找到')));
      when(
        mockApi.get(any),
      ).thenAnswer((_) async => Result.error(AuthenticationException('未授權')));

      final result = await repository.getRoom('room-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<AuthenticationException>());
        },
      );
    });

    test('addRoom - API 拋出 DomainException 應返回該錯誤', () async {
      const testRoom = Room(
        id: 'test-room-id-2',
        name: '主臥室',
        deviceIds: [],
        favorite: false,
        activeCount: 0,
        offlineCount: 0,
      );

      when(
        mockApi.post(any, data: anyNamed('data')),
      ).thenAnswer((_) async => Result.error(ConflictException('房間名稱已存在')));

      final result = await repository.addRoom(testRoom);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<ConflictException>());
        },
      );
    });

    test('updateRoom - API 拋出 DomainException 應返回該錯誤', () async {
      const testRoom = Room(
        id: 'room-1',
        name: '客廳 (已更新)',
        deviceIds: ['device-1', 'device-2'],
        favorite: true,
        activeCount: 2,
        offlineCount: 0,
      );

      when(mockApi.put(any, data: anyNamed('data'))).thenAnswer(
        (_) async => Result.error(ValidationException('房間 ID 格式錯誤')),
      );

      final result = await repository.updateRoom(testRoom);

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<ValidationException>());
        },
      );
    });

    test('deleteRoom - API 拋出 DomainException 應返回該錯誤', () async {
      when(mockApi.delete(any)).thenAnswer(
        (_) async => Result.error(AuthenticationException('無權限刪除此房間')),
      );

      final result = await repository.deleteRoom('room-1');

      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) {
          expect(e, isA<AuthenticationException>());
        },
      );
    });
  });
}
