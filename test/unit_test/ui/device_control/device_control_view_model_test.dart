/// DeviceControlViewModel 測試
///
/// 測試設備控制頁面的狀態管理邏輯,包含設備載入、切換、亮度/溫度設定
///
/// ## 測試涵蓋範圍
/// - 初始化: 載入指定設備、載入失敗處理
/// - toggle: 成功/失敗切換、未載入狀態處理
/// - setBrightness: 有效/無效亮度設定
/// - setTemperature: 有效/無效溫度設定
/// - refresh: 重新載入與錯誤處理
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/device_repository_impl.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/ui/device_control/view_models/device_control_view_model.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../test/helpers/test_data.dart';
import 'device_control_view_model_test.mocks.dart';

@GenerateMocks([DeviceRepository])
void main() {
  group('DeviceControlViewModel', () {
    late MockDeviceRepository mockDeviceRepository;
    late ProviderContainer container;

    setUpAll(() {
      // 提供 Mockito 需要的預設值
      provideDummy<Result<Device>>(Result.ok(TestData.fixedDevice()));
      provideDummy<Result<List<Device>>>(Result.ok([]));
    });

    setUp(() {
      mockDeviceRepository = MockDeviceRepository();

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
        ],
      );
    }

    group('初始化', () {
      test('應該載入指定設備', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));

        container = createContainer();

        final state = await container.read(
          deviceControlViewModelProvider('device-1').future,
        );

        expect(state.id, 'device-1');
        expect(state.name, '測試設備');
        verify(mockDeviceRepository.getDevice('device-1')).called(1);
      });

      test('載入設備失敗時應拋出錯誤', () async {
        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.error(Exception('設備不存在')));

        container = createContainer();

        Object? caughtError;
        try {
          await container.read(
            deviceControlViewModelProvider('device-1').future,
          );
        } catch (e) {
          caughtError = e;
        }

        expect(caughtError, isNotNull);
      });
    });

    group('toggle', () {
      test('成功切換設備應更新狀態並返回 true', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        final toggledDevice = device.toggle();

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockDeviceRepository.toggleDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(toggledDevice));

        container = createContainer();
        await container.read(deviceControlViewModelProvider('device-1').future);

        final result = await container
            .read(deviceControlViewModelProvider('device-1').notifier)
            .toggle();

        expect(result, isTrue);
        verify(mockDeviceRepository.toggleDevice('device-1')).called(1);

        final state = await container.read(
          deviceControlViewModelProvider('device-1').future,
        );
        expect(state.isOn, isTrue);
      });

      test('切換設備失敗應設定錯誤狀態並返回 false', () async {
        final device = TestData.fixedDevice(id: 'device-1');

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockDeviceRepository.toggleDevice('device-1'),
        ).thenAnswer((_) async => Result.error(Exception('設備離線')));

        container = createContainer();
        await container.read(deviceControlViewModelProvider('device-1').future);

        final result = await container
            .read(deviceControlViewModelProvider('device-1').notifier)
            .toggle();

        expect(result, isFalse);

        final asyncState = container.read(
          deviceControlViewModelProvider('device-1'),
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
            deviceControlViewModelProvider('device-1').future,
          );
        } catch (_) {}

        final result = await container
            .read(deviceControlViewModelProvider('device-1').notifier)
            .toggle();

        expect(result, isFalse);
      });
    });

    group('setBrightness', () {
      test('成功設定亮度應更新狀態並返回 true', () async {
        final device = TestData.fixedDevice(id: 'device-1');
        final updatedDevice = device.updateProperty('brightness', 80);

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockDeviceRepository.updateDevice(any),
        ).thenAnswer((_) async => Result.ok(updatedDevice));

        container = createContainer();
        await container.read(deviceControlViewModelProvider('device-1').future);

        final result = await container
            .read(deviceControlViewModelProvider('device-1').notifier)
            .setBrightness(80);

        expect(result, isTrue);
        verify(mockDeviceRepository.updateDevice(any)).called(1);

        final state = await container.read(
          deviceControlViewModelProvider('device-1').future,
        );
        expect(state.properties['brightness'], 80);
      });

      test('設定無效亮度應設定錯誤狀態並返回 false', () async {
        final device = TestData.fixedDevice(id: 'device-1');

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));

        container = createContainer();
        await container.read(deviceControlViewModelProvider('device-1').future);

        // 設定超出範圍的亮度 (0-100)
        final result = await container
            .read(deviceControlViewModelProvider('device-1').notifier)
            .setBrightness(150);

        expect(result, isFalse);

        final asyncState = container.read(
          deviceControlViewModelProvider('device-1'),
        );
        expect(asyncState.hasError, isTrue);
      });
    });

    group('setTemperature', () {
      test('成功設定溫度應更新狀態並返回 true', () async {
        final device = Device(
          id: 'thermostat-1',
          name: '溫控器',
          type: DeviceType.thermostat,
          roomId: 'room-1',
          isOn: true,
          properties: const {'temperature': 22.0},
          connectionStatus: ConnectionStatus.online,
          batteryLevel: 100,
        );
        final updatedDevice = device.updateProperty('temperature', 25.0);

        when(
          mockDeviceRepository.getDevice('thermostat-1'),
        ).thenAnswer((_) async => Result.ok(device));
        when(
          mockDeviceRepository.updateDevice(any),
        ).thenAnswer((_) async => Result.ok(updatedDevice));

        container = createContainer();
        await container.read(
          deviceControlViewModelProvider('thermostat-1').future,
        );

        final result = await container
            .read(deviceControlViewModelProvider('thermostat-1').notifier)
            .setTemperature(25.0);

        expect(result, isTrue);
        verify(mockDeviceRepository.updateDevice(any)).called(1);

        final state = await container.read(
          deviceControlViewModelProvider('thermostat-1').future,
        );
        expect(state.properties['temperature'], 25.0);
      });

      test('設定無效溫度應設定錯誤狀態並返回 false', () async {
        final device = Device(
          id: 'thermostat-1',
          name: '溫控器',
          type: DeviceType.thermostat,
          roomId: 'room-1',
          isOn: true,
          properties: const {'temperature': 22.0},
          connectionStatus: ConnectionStatus.online,
          batteryLevel: 100,
        );

        when(
          mockDeviceRepository.getDevice('thermostat-1'),
        ).thenAnswer((_) async => Result.ok(device));

        container = createContainer();
        await container.read(
          deviceControlViewModelProvider('thermostat-1').future,
        );

        // 設定超出範圍的溫度 (10-35)
        final result = await container
            .read(deviceControlViewModelProvider('thermostat-1').notifier)
            .setTemperature(50.0);

        expect(result, isFalse);

        final asyncState = container.read(
          deviceControlViewModelProvider('thermostat-1'),
        );
        expect(asyncState.hasError, isTrue);
      });
    });

    group('refresh', () {
      test('應該重新載入設備', () async {
        final initialDevice = TestData.fixedDevice(id: 'device-1');
        final updatedDevice = initialDevice.copyWith(name: '更新後的設備');

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(initialDevice));

        container = createContainer();
        await container.read(deviceControlViewModelProvider('device-1').future);

        // 更新 mock 返回值
        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(updatedDevice));

        await container
            .read(deviceControlViewModelProvider('device-1').notifier)
            .refresh();

        final state = await container.read(
          deviceControlViewModelProvider('device-1').future,
        );
        expect(state.name, '更新後的設備');
        // 初始載入 + refresh = 2 次
        verify(mockDeviceRepository.getDevice('device-1')).called(2);
      });

      test('重新載入失敗應設定錯誤狀態', () async {
        final device = TestData.fixedDevice(id: 'device-1');

        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.ok(device));

        container = createContainer();
        await container.read(deviceControlViewModelProvider('device-1').future);

        // 更新 mock 返回錯誤
        when(
          mockDeviceRepository.getDevice('device-1'),
        ).thenAnswer((_) async => Result.error(Exception('載入失敗')));

        await container
            .read(deviceControlViewModelProvider('device-1').notifier)
            .refresh();

        final asyncState = container.read(
          deviceControlViewModelProvider('device-1'),
        );
        expect(asyncState.hasError, isTrue);
      });
    });
  });
}
