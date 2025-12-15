/// ExecuteSceneUseCase 測試
///
/// 驗證場景執行用例的動作順序、延遲處理與錯誤中止
///
/// ## 測試涵蓋範圍
/// - 依序執行 toggle、setLevel、setMode 動作
/// - delayMs 延遲處理
/// - validateScene 回傳錯誤應直接傳遞
/// - 設備操作拋出 DomainException 應中止執行
/// - validateScene 未知例外包裝為 ValidationException
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/domain/repositories/scene_repository.dart';
import 'package:home_flow/domain/use_cases/execute_scene_use_case.dart';
import 'package:home_flow/utils/result.dart';

void main() {
  group('ExecuteSceneUseCase', () {
    test('成功應依序執行動作並更新設備', () async {
      final deviceRepo = _FakeDeviceRepository(
        devices: {
          'd1': Device(id: 'd1', name: 'Lamp', type: DeviceType.light),
          'd2': Device(id: 'd2', name: 'Plug', type: DeviceType.plug),
        },
      );
      final sceneRepo = _FakeSceneRepository(
        Result.ok(
          Scene(
            id: 's1',
            name: 'Scene',
            actions: [
              SceneAction(
                deviceId: 'd1',
                command: CommandType.setLevel,
                payload: const {'brightness': 80},
              ),
              SceneAction(
                deviceId: 'd2',
                command: CommandType.toggle,
                delayMs: 1,
              ),
            ],
          ),
        ),
      );
      final useCase = ExecuteSceneUseCase(deviceRepo, sceneRepo);

      final result = await useCase.execute('s1');

      result.when(
        onOk: (_) {
          // 驗證 d1 的亮度被更新為 80
          expect(deviceRepo.updatedDevices.length, 1);
          expect(deviceRepo.updatedDevices.first.id, 'd1');
          expect(deviceRepo.updatedDevices.first.properties['brightness'], 80);

          // 驗證 d2 被切換
          expect(deviceRepo.toggledIds, ['d2']);
        },
        onError: (e) => fail('不應失敗: $e'),
      );
    });

    test('validateScene 回傳錯誤應直接傳遞', () async {
      final deviceRepo = _FakeDeviceRepository(devices: {});
      final sceneRepo = _FakeSceneRepository(
        Result.error(const ValidationException('invalid scene')),
      );
      final useCase = ExecuteSceneUseCase(deviceRepo, sceneRepo);

      final result = await useCase.execute('s1');

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ValidationException>()),
      );
    });

    test('validateScene 丟出 DomainException 應直接傳遞', () async {
      final deviceRepo = _FakeDeviceRepository(devices: {});
      final sceneRepo = _FakeSceneRepository(
        null,
        domainException: const ValidationException('domain failure'),
      );
      final useCase = ExecuteSceneUseCase(deviceRepo, sceneRepo);

      final result = await useCase.execute('s1');

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ValidationException>()),
      );
    });

    test('setMode 動作應更新設備狀態', () async {
      final deviceRepo = _FakeDeviceRepository(
        devices: {
          'd1': Device(id: 'd1', name: 'AC', type: DeviceType.thermostat),
        },
      );
      final sceneRepo = _FakeSceneRepository(
        Result.ok(
          Scene(
            id: 's1',
            name: 'Scene',
            actions: [
              SceneAction(
                deviceId: 'd1',
                command: CommandType.setMode,
                payload: const {'mode': 'cool'},
              ),
            ],
          ),
        ),
      );
      final useCase = ExecuteSceneUseCase(deviceRepo, sceneRepo);

      final result = await useCase.execute('s1');

      result.when(
        onOk: (_) {
          expect(deviceRepo.updatedDevices.length, 1);
          expect(deviceRepo.updatedDevices.first.id, 'd1');
          expect(deviceRepo.updatedDevices.first.properties['mode'], 'cool');
        },
        onError: (e) => fail('不應失敗: $e'),
      );
    });

    test('設備操作拋出 DomainException 應中止並回傳錯誤', () async {
      final deviceRepo = _FakeDeviceRepository(
        devices: {'d1': Device(id: 'd1', name: 'Lamp', type: DeviceType.light)},
        throwOnToggle: true,
      );
      final sceneRepo = _FakeSceneRepository(
        Result.ok(
          Scene(
            id: 's1',
            name: 'Scene',
            actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
          ),
        ),
      );
      final useCase = ExecuteSceneUseCase(deviceRepo, sceneRepo);

      final result = await useCase.execute('s1');

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ConflictException>()),
      );
    });

    test('validateScene 丟出未知例外應包裝成 ValidationException', () async {
      final deviceRepo = _FakeDeviceRepository(devices: {});
      final sceneRepo = _FakeSceneRepository(null, throwOnValidate: true);
      final useCase = ExecuteSceneUseCase(deviceRepo, sceneRepo);

      final result = await useCase.execute('s1');

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ValidationException>()),
      );
    });

    test('setLevel 動作拋出 DomainException 應中止執行', () async {
      final deviceRepo = _FakeDeviceRepository(
        devices: {
          'd1': Device(id: 'd1', name: 'Light', type: DeviceType.light),
        },
        throwOnUpdate: true,
      );
      final sceneRepo = _FakeSceneRepository(
        Result.ok(
          Scene(
            id: 's1',
            name: 'Scene',
            actions: [
              SceneAction(
                deviceId: 'd1',
                command: CommandType.setLevel,
                payload: const {'brightness': 80},
              ),
            ],
          ),
        ),
      );
      final useCase = ExecuteSceneUseCase(deviceRepo, sceneRepo);

      final result = await useCase.execute('s1');

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ConnectivityException>()),
      );
    });
  });
}

class _FakeSceneRepository implements SceneRepository {
  _FakeSceneRepository(
    this.result, {
    this.throwOnValidate = false,
    this.domainException,
  });

  final Result<Scene>? result;
  final bool throwOnValidate;
  final DomainException? domainException;

  @override
  Future<Result<Scene>> validateScene(String sceneId) async {
    if (throwOnValidate) throw Exception('boom');
    if (domainException != null) throw domainException!;
    if (result == null) throw UnimplementedError();
    return result!;
  }

  @override
  Future<Result<void>> executeScene(String sceneId) =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<List<Scene>>> getScenes() =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<Scene>> getScene(String id) =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<Scene>> createScene(Scene scene) =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<Scene>> updateScene(Scene scene) =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<void>> deleteScene(String id) =>
      throw UnimplementedError('not needed');
}

class _FakeDeviceRepository implements DeviceRepository {
  _FakeDeviceRepository({
    required this.devices,
    this.throwOnToggle = false,
    this.throwOnUpdate = false,
  });

  final Map<String, Device> devices;
  final bool throwOnToggle;
  final bool throwOnUpdate;

  final List<String> toggledIds = [];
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
  Future<Result<Device>> toggleDevice(String id) async {
    if (throwOnToggle) {
      return Result.error(const ConflictException('toggle failed'));
    }
    final deviceResult = await getDevice(id);
    if (deviceResult.isError) {
      return Result.error((deviceResult as Error).error);
    }
    final device = (deviceResult as Ok<Device>).value;
    final toggled = device.toggle();
    devices[id] = toggled;
    toggledIds.add(id);
    return Result.ok(toggled);
  }

  @override
  Future<Result<Device>> updateDevice(Device device) async {
    if (throwOnUpdate) {
      throw const ConnectivityException('update failed');
    }
    devices[device.id] = device;
    updatedDevices.add(device);
    return Result.ok(device);
  }

  @override
  Future<Result<void>> deleteDevice(String id) =>
      throw UnimplementedError('not needed');
}
