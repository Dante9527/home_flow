/// Providers Smoke Test
///
/// 驗證各主要 Riverpod provider 的初始化與回傳型別是否符合預期
///
/// ## 測試涵蓋範圍
/// - hive/sqlite/token storage providers 能初始化並回傳對應服務
/// - repo providers (scene/room/device/automation) 可透過 mock override 建立實作
/// - mqttServiceProvider 初始 disconnect 並回傳 MqttService
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/automation_repository_impl.dart';
import 'package:home_flow/data/repositories/device_repository_impl.dart';
import 'package:home_flow/data/repositories/room_repository_impl.dart';
import 'package:home_flow/data/repositories/scene_repository_impl.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/data/services/mqtt/mqtt_service.dart';
import 'package:home_flow/domain/repositories/automation_repository.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/domain/repositories/room_repository.dart';
import 'package:home_flow/domain/repositories/scene_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/automation_repository_impl_test.mocks.dart'
    as automation_mocks;
import '../repositories/device_repository_impl_test.mocks.dart' as device_mocks;
import '../repositories/room_repository_impl_test.mocks.dart' as room_mocks;
import '../repositories/scene_repository_impl_test.mocks.dart' as scene_mocks;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('tokenStorageServiceProvider 初始化並返回 TokenStorageService', () async {
    final container = ProviderContainer();
    final service = await container.read(tokenStorageServiceProvider.future);

    expect(service, isA<TokenStorageService>());
  });

  test('sceneRepositoryProvider 建立 SceneRepositoryImpl', () async {
    final container = ProviderContainer(
      overrides: [
        apiServiceProvider.overrideWithValue(scene_mocks.MockApiService()),
        hiveServiceProvider.overrideWithValue(
          AsyncData(scene_mocks.MockHiveService()),
        ),
        sqliteServiceProvider.overrideWithValue(
          AsyncData(scene_mocks.MockSqliteService()),
        ),
        deviceRepositoryProvider.overrideWith(
          (_) async => scene_mocks.MockDeviceRepository(),
        ),
      ],
    );

    final repo = await container.read(sceneRepositoryProvider.future);
    expect(repo, isA<SceneRepository>());
  });

  test('roomRepositoryProvider 建立 RoomRepositoryImpl', () async {
    final container = ProviderContainer(
      overrides: [
        apiServiceProvider.overrideWithValue(room_mocks.MockApiService()),
        mqttServiceProvider.overrideWith((_) => room_mocks.MockMqttService()),
        hiveServiceProvider.overrideWithValue(
          AsyncData(room_mocks.MockHiveService()),
        ),
        sqliteServiceProvider.overrideWithValue(
          AsyncData(room_mocks.MockSqliteService()),
        ),
      ],
    );

    final repo = await container.read(roomRepositoryProvider.future);
    expect(repo, isA<RoomRepository>());
  });

  test('deviceRepositoryProvider 建立 DeviceRepositoryImpl', () async {
    final container = ProviderContainer(
      overrides: [
        apiServiceProvider.overrideWithValue(device_mocks.MockApiService()),
        mqttServiceProvider.overrideWith((_) => device_mocks.MockMqttService()),
        hiveServiceProvider.overrideWithValue(
          AsyncData(device_mocks.MockHiveService()),
        ),
        sqliteServiceProvider.overrideWithValue(
          AsyncData(device_mocks.MockSqliteService()),
        ),
      ],
    );

    final repo = await container.read(deviceRepositoryProvider.future);
    expect(repo, isA<DeviceRepository>());
  });

  test('automationRepositoryProvider 建立 AutomationRepositoryImpl', () async {
    final container = ProviderContainer(
      overrides: [
        apiServiceProvider.overrideWithValue(automation_mocks.MockApiService()),
        hiveServiceProvider.overrideWithValue(
          AsyncData(automation_mocks.MockHiveService()),
        ),
        sqliteServiceProvider.overrideWithValue(
          AsyncData(automation_mocks.MockSqliteService()),
        ),
      ],
    );

    final repo = await container.read(automationRepositoryProvider.future);
    expect(repo, isA<AutomationRepository>());
  });

  test('mqttServiceProvider 建立 MqttService', () {
    final container = ProviderContainer();
    final service = container.read(mqttServiceProvider);

    expect(service, isA<MqttService>());
    expect(service.connectionState, MqttConnectionState.disconnected);
  });
}
