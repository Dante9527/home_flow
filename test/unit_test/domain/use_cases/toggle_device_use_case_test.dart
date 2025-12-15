/// ToggleDeviceUseCase 測試
///
/// 驗證設備切換用例的業務邏輯與錯誤處理
///
/// ## 測試涵蓋範圍
/// - 設備查詢失敗回傳 NotFoundException
/// - 離線設備回傳 ConnectivityException
/// - 在線設備成功切換 isOn 狀態
/// - Repository 未知錯誤包裝為 ValidationException
/// - toggleDevice 拋出 DomainException 應直接回傳
/// - toggleDevice 拋出非預期異常應包裝成 ValidationException
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/domain/use_cases/toggle_device_use_case.dart';
import 'package:home_flow/utils/result.dart';

void main() {
  group('ToggleDeviceUseCase', () {
    test('getDevice 找不到應回傳 NotFoundException', () async {
      final repo = _FakeDeviceRepository(devices: {});
      final useCase = ToggleDeviceUseCase(repo);

      final result = await useCase.execute('missing');

      expect(result, isA<Error>());
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<NotFoundException>()),
      );
    });

    test('離線設備應回傳 ConnectivityException', () async {
      final repo = _FakeDeviceRepository(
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
      final repo = _FakeDeviceRepository(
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
      final repo = _FakeDeviceRepository(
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

    test('toggleDevice 拋出 DomainException 應直接回傳', () async {
      final repo = _FakeDeviceRepository(
        devices: {
          'd1': Device(
            id: 'd1',
            name: 'Lamp',
            type: DeviceType.light,
            connectionStatus: ConnectionStatus.online,
          ),
        },
        throwDomainException: true,
      );
      final useCase = ToggleDeviceUseCase(repo);

      final result = await useCase.execute('d1');

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ConnectivityException>()),
      );
    });

    test('toggleDevice 拋出非預期異常應包裝成 ValidationException', () async {
      final repo = _FakeDeviceRepository(
        devices: {
          'd1': Device(
            id: 'd1',
            name: 'Lamp',
            type: DeviceType.light,
            connectionStatus: ConnectionStatus.online,
          ),
        },
        throwUnexpectedException: true,
      );
      final useCase = ToggleDeviceUseCase(repo);

      final result = await useCase.execute('d1');

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) {
          expect(error, isA<ValidationException>());
          expect((error as ValidationException).message, contains('切換設備失敗'));
        },
      );
    });
  });
}

class _FakeDeviceRepository implements DeviceRepository {
  _FakeDeviceRepository({
    required this.devices,
    this.throwOnToggle = false,
    this.throwDomainException = false,
    this.throwUnexpectedException = false,
  });

  final Map<String, Device> devices;
  final bool throwOnToggle;
  final bool throwDomainException;
  final bool throwUnexpectedException;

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
  Future<Result<Device>> toggleDevice(String id) async {
    if (throwDomainException) {
      throw const ConnectivityException('device offline');
    }
    if (throwUnexpectedException) {
      throw Exception('unexpected error');
    }
    if (throwOnToggle) {
      return Result.error(ValidationException('toggle failed'));
    }
    final deviceResult = await getDevice(id);
    if (deviceResult.isError) {
      return Result.error((deviceResult as Error).error);
    }
    final device = (deviceResult as Ok<Device>).value;
    final toggled = device.toggle();
    devices[id] = toggled;
    return Result.ok(toggled);
  }

  @override
  Future<Result<Device>> updateDevice(Device device) async {
    devices[device.id] = device;
    return Result.ok(device);
  }

  @override
  Future<Result<void>> deleteDevice(String id) =>
      throw UnimplementedError('not needed');
}
