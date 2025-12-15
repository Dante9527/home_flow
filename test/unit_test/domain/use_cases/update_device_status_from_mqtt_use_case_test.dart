/// UpdateDeviceStatusFromMqttUseCase 測試
///
/// 驗證從 MQTT 更新設備狀態用例的 payload 合併與錯誤處理
///
/// ## 測試涵蓋範圍
/// - MQTT payload 合併至設備 properties
/// - 設備不存在回傳 NotFoundException
/// - 更新過程未知例外包裝為 ValidationException
/// - updateDevice 拋出 DomainException 應直接回傳
/// - updateDevice 拋出非預期異常應包裝成 ValidationException
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/domain/use_cases/update_device_status_from_mqtt_use_case.dart';
import 'package:home_flow/utils/result.dart';

void main() {
  group('UpdateDeviceStatusFromMqttUseCase', () {
    test('應合併 payload 並更新設備', () async {
      final repo = _FakeDeviceRepository(
        devices: {'d1': Device(id: 'd1', name: 'Lamp', type: DeviceType.light)},
      );
      final useCase = UpdateDeviceStatusFromMqttUseCase(repo);

      final result = await useCase.execute('d1', const {'brightness': 60});

      result.when(
        onOk: (device) {
          expect(device.properties['brightness'], 60);
          expect(repo.updatedDevices.single.properties['brightness'], 60);
        },
        onError: (error) => fail('不應失敗: $error'),
      );
    });

    test('設備不存在應回傳 NotFoundException', () async {
      final repo = _FakeDeviceRepository(devices: {});
      final useCase = UpdateDeviceStatusFromMqttUseCase(repo);

      final result = await useCase.execute('missing', const {});

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<NotFoundException>()),
      );
    });

    test('更新過程的未知例外應包裝為 ValidationException', () async {
      final repo = _FakeDeviceRepository(
        devices: {'d1': Device(id: 'd1', name: 'Lamp', type: DeviceType.light)},
        throwOnUpdate: true,
      );
      final useCase = UpdateDeviceStatusFromMqttUseCase(repo);

      final result = await useCase.execute('d1', const {});

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ValidationException>()),
      );
    });

    test('updateDevice 拋出 DomainException 應直接回傳', () async {
      final repo = _FakeDeviceRepository(
        devices: {'d1': Device(id: 'd1', name: 'Lamp', type: DeviceType.light)},
        throwDomainException: true,
      );
      final useCase = UpdateDeviceStatusFromMqttUseCase(repo);

      final result = await useCase.execute('d1', const {'brightness': 50});

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ConnectivityException>()),
      );
    });

    test('updateDevice 拋出非預期異常應包裝成 ValidationException', () async {
      final repo = _FakeDeviceRepository(
        devices: {'d1': Device(id: 'd1', name: 'Lamp', type: DeviceType.light)},
        throwUnexpectedException: true,
      );
      final useCase = UpdateDeviceStatusFromMqttUseCase(repo);

      final result = await useCase.execute('d1', const {'brightness': 50});

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) {
          expect(error, isA<ValidationException>());
          expect((error as ValidationException).message, contains('更新設備狀態失敗'));
        },
      );
    });
  });
}

class _FakeDeviceRepository implements DeviceRepository {
  _FakeDeviceRepository({
    required this.devices,
    this.throwOnUpdate = false,
    this.throwDomainException = false,
    this.throwUnexpectedException = false,
  });

  final Map<String, Device> devices;
  final bool throwOnUpdate;
  final bool throwDomainException;
  final bool throwUnexpectedException;
  final List<Device> updatedDevices = [];

  @override
  Future<Result<Device>> getDevice(String id) async {
    final device = devices[id];
    if (device == null) {
      return Result.error(const NotFoundException('not found'));
    }
    return Result.ok(device);
  }

  @override
  Future<Result<List<Device>>> getDevices() async =>
      Result.ok(devices.values.toList());

  @override
  Stream<Device> watchDeviceUpdates() => const Stream.empty();

  @override
  Future<Result<Device>> toggleDevice(String id) =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<Device>> updateDevice(Device device) async {
    if (throwDomainException) {
      throw const ConnectivityException('network error');
    }
    if (throwUnexpectedException) {
      throw Exception('unexpected error');
    }
    if (throwOnUpdate) {
      return Result.error(ValidationException('update failed'));
    }
    devices[device.id] = device;
    updatedDevices.add(device);
    return Result.ok(device);
  }

  @override
  Future<Result<void>> deleteDevice(String id) =>
      throw UnimplementedError('not needed');
}
