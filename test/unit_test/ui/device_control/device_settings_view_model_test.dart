/// DeviceSettingsViewModel 測試
///
/// 測試設備設定頁面的狀態管理邏輯,包含名稱更新、房間變更、刪除設備
///
/// ## 測試涵蓋範圍
/// - 初始化: 載入設備與房間列表、各種載入失敗情境
/// - updateDeviceName: 成功/空名稱/未變更/失敗
/// - updateDeviceRoom: 成功/未變更/失敗
/// - deleteDevice: 成功/失敗/未載入狀態
/// - refresh: 重新載入與錯誤處理
/// - DeviceSettingsState.copyWith: 複製行為
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/device_repository_impl.dart';
import 'package:home_flow/data/repositories/room_repository_impl.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/domain/repositories/room_repository.dart';
import 'package:home_flow/ui/device_control/view_models/device_settings_view_model.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../test/helpers/test_data.dart';
import 'device_settings_view_model_test.mocks.dart';

@GenerateMocks([DeviceRepository, RoomRepository])
void main() {
  group('DeviceSettingsViewModel', () {
    late MockDeviceRepository mockDeviceRepository;
    late MockRoomRepository mockRoomRepository;
    late ProviderContainer container;

    setUpAll(() {
      // 提供 Mockito 需要的預設值
      provideDummy<Result<Device>>(Result.ok(TestData.fixedDevice()));
      provideDummy<Result<List<Device>>>(Result.ok([]));
      provideDummy<Result<List<Room>>>(Result.ok([]));
      provideDummy<Result<void>>(const Result.ok(null));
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
      test('應該載入設備和可用房間列表', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        final rooms = [TestData.fixedRoom(), TestData.randomRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));

        container = createContainer();

        final state = await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        expect(state.device.id, 'device-1');
        expect(state.availableRooms, hasLength(2));
        verify(mockDeviceRepository.getDevice('device-1')).called(1);
        verify(mockRoomRepository.getRooms()).called(1);
      });

      test('載入設備失敗時應拋出錯誤', () async {
        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.error(Exception('設備不存在')));

        container = createContainer();

        Object? caughtError;
        try {
          await container.read(
            deviceSettingsViewModelProvider('device-1').future,
          );
        } catch (e) {
          caughtError = e;
        }

        expect(caughtError, isNotNull);
      });

      test('載入房間失敗時應返回空房間列表', () async {
        final device = TestData.fixedDevice(id: 'device-1');

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.error(Exception('房間載入失敗')));

        container = createContainer();

        final state = await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        expect(state.device.id, 'device-1');
        expect(state.availableRooms, isEmpty);
      });
    });

    group('updateDeviceName', () {
      test('成功更新名稱應返回 true 並更新狀態', () async {
        final device = TestData.fixedDevice(id: 'device-1', name: '舊名稱');
        final updatedDevice = device.copyWith(name: '新名稱');
        final rooms = [TestData.fixedRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));
        when(
          mockDeviceRepository.updateDevice(any),
        ).thenAnswer((_) async => Result.ok(updatedDevice));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        final result = await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .updateDeviceName('新名稱');

        expect(result, isTrue);
        verify(mockDeviceRepository.updateDevice(any)).called(1);

        final state = await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );
        expect(state.device.name, '新名稱');
      });

      test('空名稱應返回 false 且不呼叫 API', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        final rooms = [TestData.fixedRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        final result = await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .updateDeviceName('   '); // 空白字串

        expect(result, isFalse);
        verifyNever(mockDeviceRepository.updateDevice(any));
      });

      test('名稱未變更應返回 true 且不呼叫 API', () async {
        final device = TestData.fixedDevice(id: 'device-1', name: '測試設備');
        final rooms = [TestData.fixedRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        final result = await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .updateDeviceName('測試設備'); // 相同名稱

        expect(result, isTrue);
        verifyNever(mockDeviceRepository.updateDevice(any));
      });

      test('更新失敗應返回 false 並設定錯誤狀態', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        final rooms = [TestData.fixedRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));
        when(
          mockDeviceRepository.updateDevice(any),
        ).thenAnswer((_) async => Result.error(Exception('更新失敗')));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        final result = await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .updateDeviceName('新名稱');

        expect(result, isFalse);

        final asyncState = container.read(
          deviceSettingsViewModelProvider('device-1'),
        );
        expect(asyncState.hasError, isTrue);
      });
    });

    group('updateDeviceRoom', () {
      test('成功變更房間應返回 true 並更新狀態', () async {
        final device = TestData.fixedDevice(id: 'device-1', roomId: 'room-1');
        final updatedDevice = device.copyWith(roomId: 'room-2');
        final rooms = [TestData.fixedRoom(), TestData.randomRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));
        when(
          mockDeviceRepository.updateDevice(any),
        ).thenAnswer((_) async => Result.ok(updatedDevice));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        final result = await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .updateDeviceRoom('room-2');

        expect(result, isTrue);
        verify(mockDeviceRepository.updateDevice(any)).called(1);

        final state = await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );
        expect(state.device.roomId, 'room-2');
      });

      test('房間未變更應返回 true 且不呼叫 API', () async {
        final device = TestData.fixedDevice(id: 'device-1', roomId: 'room-1');
        final rooms = [TestData.fixedRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        final result = await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .updateDeviceRoom('room-1'); // 相同房間

        expect(result, isTrue);
        verifyNever(mockDeviceRepository.updateDevice(any));
      });

      test('變更房間失敗應返回 false 並設定錯誤狀態', () async {
        final device = TestData.fixedDevice(id: 'device-1', roomId: 'room-1');
        final rooms = [TestData.fixedRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));
        when(
          mockDeviceRepository.updateDevice(any),
        ).thenAnswer((_) async => Result.error(Exception('更新失敗')));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        final result = await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .updateDeviceRoom('room-2');

        expect(result, isFalse);

        final asyncState = container.read(
          deviceSettingsViewModelProvider('device-1'),
        );
        expect(asyncState.hasError, isTrue);
      });
    });

    group('deleteDevice', () {
      test('成功刪除設備應返回 true', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        final rooms = [TestData.fixedRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));
        when(
          mockDeviceRepository.deleteDevice('device-1'),
        ).thenAnswer((_) async => const Result.ok(null));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        final result = await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .deleteDevice();

        expect(result, isTrue);
        verify(mockDeviceRepository.deleteDevice('device-1')).called(1);
      });

      test('刪除失敗應返回 false 並設定錯誤狀態', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        final rooms = [TestData.fixedRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));
        when(
          mockDeviceRepository.deleteDevice('device-1'),
        ).thenAnswer((_) async => Result.error(Exception('刪除失敗')));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        final result = await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .deleteDevice();

        expect(result, isFalse);

        final asyncState = container.read(
          deviceSettingsViewModelProvider('device-1'),
        );
        expect(asyncState.hasError, isTrue);
      });

      test('設備尚未載入時應返回 false', () async {
        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.error(Exception('設備不存在')));

        container = createContainer();

        // 等待初始載入失敗
        try {
          await container.read(
            deviceSettingsViewModelProvider('device-1').future,
          );
        } catch (_) {}

        final result = await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .deleteDevice();

        // Assert
        expect(result, isFalse);
      });
    });

    group('refresh', () {
      test('應該重新載入設備和房間', () async {
        final initialDevice = TestData.fixedDevice(id: 'device-1', name: '舊名稱');
        final initialRooms = [TestData.fixedRoom()];
        final updatedDevice = initialDevice.copyWith(name: '新名稱');
        final updatedRooms = [TestData.fixedRoom(), TestData.randomRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(initialDevice));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(initialRooms));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        // 更新 mock 返回值
        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(updatedDevice));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(updatedRooms));

        await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .refresh();

        final state = await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );
        expect(state.device.name, '新名稱');
        expect(state.availableRooms, hasLength(2));
        // 初始載入 + refresh = 2 次
        verify(mockDeviceRepository.getDevice('device-1')).called(2);
        verify(mockRoomRepository.getRooms()).called(2);
      });

      test('重新載入失敗應設定錯誤狀態', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        final rooms = [TestData.fixedRoom()];

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockRoomRepository.getRooms(),
        ).thenAnswer((_) async => Result.ok(rooms));

        container = createContainer();
        await container.read(
          deviceSettingsViewModelProvider('device-1').future,
        );

        // 更新 mock 返回錯誤
        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.error(Exception('載入失敗')));

        await container
            .read(deviceSettingsViewModelProvider('device-1').notifier)
            .refresh();

        final asyncState = container.read(
          deviceSettingsViewModelProvider('device-1'),
        );
        expect(asyncState.hasError, isTrue);
      });
    });

    group('DeviceSettingsState.copyWith', () {
      test('應正確複製並修改指定欄位', () {
        final device = TestData.fixedDevice();
        final rooms = [TestData.fixedRoom()];
        final initialState = DeviceSettingsState(
          device: device,
          availableRooms: rooms,
        );

        final newDevice = device.copyWith(name: '新設備');
        final newRooms = [TestData.fixedRoom(), TestData.randomRoom()];

        final newState = initialState.copyWith(
          device: newDevice,
          availableRooms: newRooms,
        );

        expect(newState.device.name, '新設備');
        expect(newState.availableRooms, hasLength(2));
      });

      test('未指定欄位應保留原值', () {
        final device = TestData.fixedDevice();
        final rooms = [TestData.fixedRoom()];
        final initialState = DeviceSettingsState(
          device: device,
          availableRooms: rooms,
        );

        final newDevice = device.copyWith(name: '新設備');

        final newState = initialState.copyWith(device: newDevice);

        expect(newState.device.name, '新設備');
        expect(newState.availableRooms, initialState.availableRooms);
      });
    });
  });
}
