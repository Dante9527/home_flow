/// ToggleDeviceUseCase 測試
///
/// 驗證設備切換用例的業務邏輯與錯誤處理。
///
/// ## 測試涵蓋範圍
/// - 設備查詢失敗回傳 NotFoundException
/// - 離線設備回傳 ConnectivityException
/// - 在線設備成功切換 isOn 狀態
/// - Repository 未知錯誤包裝為 ValidationException
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/domain/use_cases/toggle_device_use_case.dart';
import 'package:home_flow/utils/result.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';

void main() {
  group('ToggleDeviceUseCase', () {
    test('getDevice 找不到應回傳 NotFoundException', () async {
      final repo = FakeDeviceRepository(devices: {});
      final useCase = ToggleDeviceUseCase(repo);

      final result = await useCase.execute('missing');

      expect(result, isA<Error>());
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<NotFoundException>()),
      );
    });

    test('離線設備應回傳 ConnectivityException', () async {
      final repo = FakeDeviceRepository(
        devices: {
          'd1': Device(
            id: 'd1',
            name: 'Lamp',
            type: DeviceType.light,
            connectionStatus: ConnectionStatus.offline,
          ),
        },
      );
      final useCase = ToggleDeviceUseCase(repo);

      final result = await useCase.execute('d1');

      expect(result, isA<Error>());
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ConnectivityException>()),
      );
    });

    test('在線設備應翻轉 isOn', () async {
      final repo = FakeDeviceRepository(
        devices: {
          'd1': Device(
            id: 'd1',
            name: 'Lamp',
            type: DeviceType.light,
            connectionStatus: ConnectionStatus.online,
            isOn: false,
          ),
        },
      );
      final useCase = ToggleDeviceUseCase(repo);

      final result = await useCase.execute('d1');

      result.when(
        onOk: (device) => expect(device.isOn, isTrue),
        onError: (error) => fail('不應失敗: $error'),
      );
    });

    test('資料層丟出未知錯誤應包裝成 ValidationException', () async {
      final repo = FakeDeviceRepository(
        devices: {
          'd1': Device(
            id: 'd1',
            name: 'Lamp',
            type: DeviceType.light,
            connectionStatus: ConnectionStatus.online,
          ),
        },
        throwOnToggle: true,
      );
      final useCase = ToggleDeviceUseCase(repo);

      final result = await useCase.execute('d1');

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ValidationException>()),
      );
    });
  });
}

class FakeDeviceRepository implements DeviceRepository {
  FakeDeviceRepository({required this.devices, this.throwOnToggle = false});

  final Map<String, Device> devices;
  final bool throwOnToggle;

  @override
  Future<Device> getDevice(String id) async {
    final device = devices[id];
    if (device == null) {
      throw const NotFoundException('not found');
    }
    return device;
  }

  @override
  Future<List<Device>> getDevices() async => devices.values.toList();

  @override
  Stream<Device> watchDeviceUpdates() => const Stream.empty();

  @override
  Future<Device> toggleDevice(String id) async {
    if (throwOnToggle) {
      throw Exception('toggle failed');
    }
    final device = await getDevice(id);
    final toggled = device.toggle();
    devices[id] = toggled;
    return toggled;
  }

  @override
  Future<Device> updateDevice(Device device) async {
    devices[device.id] = device;
    return device;
  }
}
