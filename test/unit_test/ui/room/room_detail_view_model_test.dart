/// RoomDetailViewModel 測試
///
/// 測試房間詳情頁面的狀態管理邏輯,包含房間載入、設備切換、刷新
///
/// ## 測試涵蓋範圍
/// - 初始化: 載入房間與設備、各種載入失敗情境
/// - RoomDetailState 計算屬性: 活躍/離線設備數
/// - toggleDevice: 成功/失敗切換
/// - refresh: 重新載入與錯誤處理
/// - clearError: 清除錯誤訊息
/// - RoomDetailState.copyWith: 複製與 clearError 優先權
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/device_repository_impl.dart';
import 'package:home_flow/data/repositories/room_repository_impl.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/domain/repositories/room_repository.dart';
import 'package:home_flow/ui/room/view_models/room_detail_view_model.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../test/helpers/test_data.dart';
import 'room_detail_view_model_test.mocks.dart';

@GenerateMocks([DeviceRepository, RoomRepository])
void main() {
  group('RoomDetailViewModel', () {
    late MockDeviceRepository mockDeviceRepository;
    late MockRoomRepository mockRoomRepository;
    late ProviderContainer container;

    setUpAll(() {
      // 提供 Mockito 需要的預設值
      provideDummy<Result<List<Device>>>(Result.ok([]));
      provideDummy<Result<Room>>(Result.ok(TestData.fixedRoom()));
      provideDummy<Result<Device>>(Result.ok(TestData.fixedDevice()));
    });

    setUp(() {
      mockDeviceRepository = MockDeviceRepository();
      mockRoomRepository = MockRoomRepository();

      // 預設 MQTT Stream 為空
      when(
        mockDeviceRepository.watchDeviceUpdates(),
      ).thenAnswer((_) => const Stream.empty());
    });

    tearDown(() {
      container.dispose();
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          deviceRepositoryProvider.overrideWith(
            (_) async => mockDeviceRepository,
          ),
          roomRepositoryProvider.overrideWith((_) async => mockRoomRepository),
        ],
      );
    }

    group('初始化', () {
      test('應該載入房間和其設備列表', () async {
        final room = TestData.fixedRoom(id: 'room-1');
        final devices = [
          TestData.fixedDevice(id: 'device-1', roomId: 'room-1'),
          TestData.fixedDevice(id: 'device-2', roomId: 'room-1'),
          TestData.fixedDevice(id: 'device-3', roomId: 'room-2'), // 其他房間
        ];

        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.ok(room));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok(devices));

        container = createContainer();

        final state = await container.read(
          roomDetailViewModelProvider('room-1').future,
        );

        expect(state.room.id, 'room-1');
        expect(state.devices, hasLength(2)); // 只有屬於此房間的設備
        expect(state.devices.every((d) => d.roomId == 'room-1'), isTrue);
        expect(state.errorMessage, isNull);
        verify(mockRoomRepository.getRoom('room-1')).called(1);
        verify(mockDeviceRepository.getDevices()).called(1);
      });

      test('載入房間失敗時應拋出錯誤', () async {
        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.error(Exception('房間不存在')));

        container = createContainer();

        Object? caughtError;
        try {
          await container.read(roomDetailViewModelProvider('room-1').future);
        } catch (e) {
          caughtError = e;
        }

        expect(caughtError, isNotNull);
      });

      test('載入設備失敗時應返回空設備列表', () async {
        final room = TestData.fixedRoom(id: 'room-1');

        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.ok(room));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.error(Exception('設備載入失敗')));

        container = createContainer();

        final state = await container.read(
          roomDetailViewModelProvider('room-1').future,
        );

        expect(state.room.id, 'room-1');
        expect(state.devices, isEmpty);
      });
    });

    group('RoomDetailState 計算屬性', () {
      test('activeDeviceCount 應正確計算開啟的設備數', () {
        final room = TestData.fixedRoom();
        final devices = [
          TestData.randomDevice(isOn: true),
          TestData.randomDevice(isOn: true),
          TestData.randomDevice(isOn: false),
        ];

        final state = RoomDetailState(room: room, devices: devices);

        expect(state.activeDeviceCount, 2);
      });

      test('offlineDeviceCount 應正確計算離線設備數', () {
        final room = TestData.fixedRoom();
        final devices = [
          TestData.randomDevice(connectionStatus: ConnectionStatus.online),
          TestData.randomDevice(connectionStatus: ConnectionStatus.offline),
          TestData.randomDevice(connectionStatus: ConnectionStatus.offline),
        ];

        final state = RoomDetailState(room: room, devices: devices);

        expect(state.offlineDeviceCount, 2);
      });
    });

    group('toggleDevice', () {
      test('成功切換設備應更新狀態並返回 true', () async {
        final room = TestData.fixedRoom(id: 'room-1');
        final device = TestData.fixedDevice(id: 'device-1', roomId: 'room-1');
        final toggledDevice = device.toggle();

        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.ok(room));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok([device]));
        when(
          mockDeviceRepository.toggleDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(toggledDevice));

        container = createContainer();
        await container.read(roomDetailViewModelProvider('room-1').future);

        final result = await container
            .read(roomDetailViewModelProvider('room-1').notifier)
            .toggleDevice('device-1');

        expect(result, isTrue);
        verify(mockDeviceRepository.toggleDevice('device-1')).called(1);

        final state = await container.read(
          roomDetailViewModelProvider('room-1').future,
        );
        expect(state.devices.first.isOn, isTrue);
      });

      test('切換設備失敗應設定錯誤訊息並返回 false', () async {
        final room = TestData.fixedRoom(id: 'room-1');
        final device = TestData.fixedDevice(id: 'device-1', roomId: 'room-1');

        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.ok(room));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok([device]));
        when(
          mockDeviceRepository.toggleDevice('device-1'),
        ).thenAnswer((_) async => Result.error(Exception('設備離線')));

        container = createContainer();
        await container.read(roomDetailViewModelProvider('room-1').future);

        final result = await container
            .read(roomDetailViewModelProvider('room-1').notifier)
            .toggleDevice('device-1');

        expect(result, isFalse);

        final state = await container.read(
          roomDetailViewModelProvider('room-1').future,
        );
        expect(state.errorMessage, isNotNull);
        expect(state.errorMessage, contains('切換設備失敗'));
      });
    });

    group('refresh', () {
      test('應該重新載入房間和設備資料', () async {
        final initialRoom = TestData.fixedRoom(id: 'room-1');
        final initialDevices = [
          TestData.fixedDevice(id: 'device-1', roomId: 'room-1'),
        ];
        final updatedRoom = initialRoom.copyWith(name: '更新後的房間');
        final updatedDevices = [
          TestData.fixedDevice(id: 'device-1', roomId: 'room-1'),
          TestData.fixedDevice(id: 'device-2', roomId: 'room-1'),
        ];

        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.ok(initialRoom));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok(initialDevices));

        container = createContainer();
        await container.read(roomDetailViewModelProvider('room-1').future);

        // 更新 mock 返回值
        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.ok(updatedRoom));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok(updatedDevices));

        await container
            .read(roomDetailViewModelProvider('room-1').notifier)
            .refresh();

        final state = await container.read(
          roomDetailViewModelProvider('room-1').future,
        );
        expect(state.room.name, '更新後的房間');
        expect(state.devices, hasLength(2));
        // 初始載入 + refresh = 2 次
        verify(mockRoomRepository.getRoom('room-1')).called(2);
        verify(mockDeviceRepository.getDevices()).called(2);
      });

      test('重新載入失敗應設定錯誤狀態', () async {
        final room = TestData.fixedRoom(id: 'room-1');

        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.ok(room));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok([]));

        container = createContainer();
        await container.read(roomDetailViewModelProvider('room-1').future);

        // 更新 mock 返回錯誤
        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.error(Exception('載入失敗')));

        await container
            .read(roomDetailViewModelProvider('room-1').notifier)
            .refresh();

        final asyncState = container.read(
          roomDetailViewModelProvider('room-1'),
        );
        expect(asyncState.hasError, isTrue);
      });
    });

    group('clearError', () {
      test('應該清除錯誤訊息', () async {
        final room = TestData.fixedRoom(id: 'room-1');
        final device = TestData.fixedDevice(id: 'device-1', roomId: 'room-1');

        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.ok(room));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok([device]));
        when(
          mockDeviceRepository.toggleDevice('device-1'),
        ).thenAnswer((_) async => Result.error(Exception('測試錯誤')));

        container = createContainer();
        await container.read(roomDetailViewModelProvider('room-1').future);

        // 觸發錯誤
        await container
            .read(roomDetailViewModelProvider('room-1').notifier)
            .toggleDevice('device-1');

        var state = await container.read(
          roomDetailViewModelProvider('room-1').future,
        );
        expect(state.errorMessage, isNotNull);

        container
            .read(roomDetailViewModelProvider('room-1').notifier)
            .clearError();

        state = await container.read(
          roomDetailViewModelProvider('room-1').future,
        );
        expect(state.errorMessage, isNull);
      });

      test('如果沒有錯誤訊息則不應改變狀態', () async {
        final room = TestData.fixedRoom(id: 'room-1');

        when(
          mockRoomRepository.getRoom('room-1'),
        ).thenAnswer((_) async => Result.ok(room));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok([]));

        container = createContainer();
        await container.read(roomDetailViewModelProvider('room-1').future);

        container
            .read(roomDetailViewModelProvider('room-1').notifier)
            .clearError();

        final state = await container.read(
          roomDetailViewModelProvider('room-1').future,
        );
        expect(state.errorMessage, isNull);
      });
    });

    group('RoomDetailState.copyWith', () {
      test('應正確複製並修改指定欄位', () {
        final room = TestData.fixedRoom();
        final initialState = RoomDetailState(
          room: room,
          devices: [TestData.fixedDevice()],
          errorMessage: '初始錯誤',
        );

        final newState = initialState.copyWith(errorMessage: '新錯誤');

        expect(newState.room, initialState.room);
        expect(newState.devices, initialState.devices);
        expect(newState.errorMessage, '新錯誤');
      });

      test('clearError 應清除錯誤訊息', () {
        final room = TestData.fixedRoom();
        final state = RoomDetailState(
          room: room,
          devices: [],
          errorMessage: '有錯誤',
        );

        final clearedState = state.copyWith(clearError: true);

        expect(clearedState.errorMessage, isNull);
      });

      test('clearError 優先於 errorMessage 參數', () {
        final room = TestData.fixedRoom();
        final state = RoomDetailState(
          room: room,
          devices: [],
          errorMessage: '舊錯誤',
        );

        final clearedState = state.copyWith(
          clearError: true,
          errorMessage: '新錯誤', // 會被 clearError 覆蓋
        );

        expect(clearedState.errorMessage, isNull);
      });
    });
  });
}
