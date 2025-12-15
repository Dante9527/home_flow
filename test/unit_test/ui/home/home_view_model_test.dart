/// HomeViewModel 測試
///
/// 測試首頁的狀態管理邏輯,包含房間與設備載入、MQTT 更新處理、設備切換
///
/// ## 測試涵蓋範圍
/// - 初始化: 載入房間與設備、各種載入失敗情境
/// - HomeState 計算屬性: 線上/離線/活躍/總設備數
/// - toggleDevice: 成功/失敗切換
/// - refresh: 重新載入
/// - clearError: 清除錯誤訊息
/// - HomeState.copyWith: 複製與 clearError 優先權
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
import 'package:home_flow/ui/home/view_models/home_view_model.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../test/helpers/test_data.dart';
import 'home_view_model_test.mocks.dart';

@GenerateMocks([DeviceRepository, RoomRepository])
void main() {
  group('HomeViewModel', () {
    late MockDeviceRepository mockDeviceRepository;
    late MockRoomRepository mockRoomRepository;
    late ProviderContainer container;

    setUpAll(() {
      // 提供 Mockito 需要的預設值
      provideDummy<Result<List<Device>>>(Result.ok([]));
      provideDummy<Result<List<Room>>>(Result.ok([]));
      provideDummy<Result<Device>>(Result.ok(TestData.fixedDevice()));
      provideDummy<Result<Room>>(Result.ok(TestData.fixedRoom()));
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
      test('應該載入房間和設備列表', () async {
        final rooms = [TestData.fixedRoom()];
        final devices = TestData.defaultDeviceList(count: 3);

        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok(devices));

        container = createContainer();

        final state = await container.read(homeViewModelProvider.future);

        expect(state.rooms, hasLength(1));
        expect(state.devices, hasLength(3));
        expect(state.errorMessage, isNull);
        verify(mockRoomRepository.getRooms()).called(1);
        verify(mockDeviceRepository.getDevices()).called(1);
      });

      test('載入房間失敗時應設定錯誤訊息但仍返回設備', () async {
        final devices = TestData.defaultDeviceList(count: 2);

        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.error(Exception('網路錯誤')));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok(devices));

        container = createContainer();

        final state = await container.read(homeViewModelProvider.future);

        expect(state.rooms, isEmpty);
        expect(state.devices, hasLength(2));
        expect(state.errorMessage, isNotNull);
        expect(state.errorMessage, contains('網路錯誤'));
      });

      test('載入設備失敗時應設定錯誤訊息但仍返回房間', () async {
        final rooms = [TestData.fixedRoom()];

        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.error(Exception('設備載入失敗')));

        container = createContainer();

        final state = await container.read(homeViewModelProvider.future);

        expect(state.rooms, hasLength(1));
        expect(state.devices, isEmpty);
        expect(state.errorMessage, isNotNull);
        expect(state.errorMessage, contains('設備載入失敗'));
      });
    });

    group('HomeState 計算屬性', () {
      test('onlineDeviceCount 應正確計算線上設備數', () {
        final devices = [
          TestData.randomDevice(connectionStatus: ConnectionStatus.online),
          TestData.randomDevice(connectionStatus: ConnectionStatus.online),
          TestData.randomDevice(connectionStatus: ConnectionStatus.offline),
        ];

        final state = HomeState(devices: devices);

        expect(state.onlineDeviceCount, 2);
      });

      test('offlineDeviceCount 應正確計算離線設備數', () {
        final devices = [
          TestData.randomDevice(connectionStatus: ConnectionStatus.online),
          TestData.randomDevice(connectionStatus: ConnectionStatus.offline),
          TestData.randomDevice(connectionStatus: ConnectionStatus.offline),
        ];

        final state = HomeState(devices: devices);

        expect(state.offlineDeviceCount, 2);
      });

      test('activeDeviceCount 應正確計算開啟的設備數', () {
        final devices = [
          TestData.randomDevice(isOn: true),
          TestData.randomDevice(isOn: true),
          TestData.randomDevice(isOn: false),
        ];

        final state = HomeState(devices: devices);

        expect(state.activeDeviceCount, 2);
      });

      test('totalDeviceCount 應正確計算總設備數', () {
        final devices = TestData.deviceList(count: 5);

        final state = HomeState(devices: devices);

        expect(state.totalDeviceCount, 5);
      });
    });

    group('toggleDevice', () {
      test('成功切換設備應返回 true 並更新狀態', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        final toggledDevice = device.toggle();
        final rooms = [TestData.fixedRoom()];

        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok([device]));
        when(
          mockDeviceRepository.toggleDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(toggledDevice));

        container = createContainer();

        // 等待初始化完成
        await container.read(homeViewModelProvider.future);

        final result = await container
            .read(homeViewModelProvider.notifier)
            .toggleDevice('device-1');

        expect(result, isTrue);
        verify(mockDeviceRepository.toggleDevice('device-1')).called(1);

        final state = await container.read(homeViewModelProvider.future);
        expect(state.devices.first.isOn, isTrue);
      });

      test('切換設備失敗應返回 false 並設定錯誤訊息', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        final rooms = [TestData.fixedRoom()];

        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok([device]));
        when(
          mockDeviceRepository.toggleDevice('device-1'),
        ).thenAnswer((_) async => Result.error(Exception('設備離線')));

        container = createContainer();
        await container.read(homeViewModelProvider.future);

        final result = await container
            .read(homeViewModelProvider.notifier)
            .toggleDevice('device-1');

        expect(result, isFalse);

        final state = await container.read(homeViewModelProvider.future);
        expect(state.errorMessage, isNotNull);
        expect(state.errorMessage, contains('切換設備失敗'));
      });
    });

    group('refresh', () {
      test('應該重新載入房間和設備列表', () async {
        final initialRooms = [TestData.fixedRoom()];
        final initialDevices = TestData.defaultDeviceList(count: 2);
        final updatedRooms = [TestData.fixedRoom(), TestData.randomRoom()];
        final updatedDevices = TestData.defaultDeviceList(count: 4);

        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(initialRooms));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok(initialDevices));

        container = createContainer();
        await container.read(homeViewModelProvider.future);

        // 更新 mock 返回值
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(updatedRooms));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok(updatedDevices));

        await container.read(homeViewModelProvider.notifier).refresh();

        final state = await container.read(homeViewModelProvider.future);
        expect(state.rooms, hasLength(2));
        expect(state.devices, hasLength(4));
        // 初始載入 + refresh = 2 次
        verify(mockRoomRepository.getRooms()).called(2);
        verify(mockDeviceRepository.getDevices()).called(2);
      });
    });

    group('clearError', () {
      test('應該清除錯誤訊息', () async {
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.error(Exception('測試錯誤')));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok([]));

        container = createContainer();

        // 等待初始化完成，此時應該有錯誤訊息
        var state = await container.read(homeViewModelProvider.future);
        expect(state.errorMessage, isNotNull);

        container.read(homeViewModelProvider.notifier).clearError();

        state = await container.read(homeViewModelProvider.future);
        expect(state.errorMessage, isNull);
      });

      test('如果沒有錯誤訊息則不應改變狀態', () async {
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok([TestData.fixedRoom()]));
        when(
          mockDeviceRepository.getDevices(),
        ).thenAnswer((_) async => Result.ok([]));

        container = createContainer();
        await container.read(homeViewModelProvider.future);

        container.read(homeViewModelProvider.notifier).clearError();

        final state = await container.read(homeViewModelProvider.future);
        expect(state.errorMessage, isNull);
      });
    });

    group('HomeState.copyWith', () {
      test('應正確複製並修改指定欄位', () {
        final initialState = HomeState(
          rooms: [TestData.fixedRoom()],
          devices: [TestData.fixedDevice()],
          errorMessage: '初始錯誤',
        );

        final newState = initialState.copyWith(errorMessage: '新錯誤');

        expect(newState.rooms, initialState.rooms);
        expect(newState.devices, initialState.devices);
        expect(newState.errorMessage, '新錯誤');
      });

      test('clearError 應清除錯誤訊息', () {
        final state = HomeState(rooms: [], devices: [], errorMessage: '有錯誤');

        final clearedState = state.copyWith(clearError: true);

        expect(clearedState.errorMessage, isNull);
      });

      test('clearError 優先於 errorMessage 參數', () {
        final state = HomeState(rooms: [], devices: [], errorMessage: '舊錯誤');

        final clearedState = state.copyWith(
          clearError: true,
          errorMessage: '新錯誤', // 會被 clearError 覆蓋
        );

        expect(clearedState.errorMessage, isNull);
      });
    });
  });
}
