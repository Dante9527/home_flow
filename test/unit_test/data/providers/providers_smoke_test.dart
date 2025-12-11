/// Providers Smoke Test
///
/// 驗證各主要 Riverpod provider 的初始化與回傳型別是否符合預期。
///
/// ## 測試涵蓋範圍
/// - cache/token storage providers 能初始化並回傳對應服務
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
import 'package:home_flow/data/services/local/cache_service.dart';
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

  test('cacheServiceProvider 初始化並返回 CacheService', () async {
    final container = ProviderContainer();
    final service = await container.read(cacheServiceProvider.future);

    expect(service, isA<CacheService>());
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
        cacheServiceProvider.overrideWithValue(
          AsyncData(scene_mocks.MockCacheService()),
        ),
        deviceRepositoryProvider.overrideWith(
          (_) => scene_mocks.MockDeviceRepository(),
        ),
      ],
    );

    await container.read(cacheServiceProvider.future);
    final repo = container.read(sceneRepositoryProvider);
    expect(repo, isA<SceneRepository>());
  });

  test('roomRepositoryProvider 建立 RoomRepositoryImpl', () async {
    final container = ProviderContainer(
      overrides: [
        apiServiceProvider.overrideWithValue(room_mocks.MockApiService()),
        mqttServiceProvider.overrideWith((_) => room_mocks.MockMqttService()),
        cacheServiceProvider.overrideWithValue(
          AsyncData(room_mocks.MockCacheService()),
        ),
      ],
    );

    await container.read(cacheServiceProvider.future);
    final repo = container.read(roomRepositoryProvider);
    expect(repo, isA<RoomRepository>());
  });

  test('deviceRepositoryProvider 建立 DeviceRepositoryImpl', () async {
    final container = ProviderContainer(
      overrides: [
        apiServiceProvider.overrideWithValue(device_mocks.MockApiService()),
        mqttServiceProvider.overrideWith((_) => device_mocks.MockMqttService()),
        cacheServiceProvider.overrideWithValue(
          AsyncData(device_mocks.MockCacheService()),
        ),
      ],
    );

    await container.read(cacheServiceProvider.future);
    final repo = container.read(deviceRepositoryProvider);
    expect(repo, isA<DeviceRepository>());
  });

  test('automationRepositoryProvider 建立 AutomationRepositoryImpl', () async {
    final container = ProviderContainer(
      overrides: [
        apiServiceProvider.overrideWithValue(automation_mocks.MockApiService()),
        cacheServiceProvider.overrideWithValue(
          AsyncData(automation_mocks.MockCacheService()),
        ),
      ],
    );

    await container.read(cacheServiceProvider.future);
    final repo = container.read(automationRepositoryProvider);
    expect(repo, isA<AutomationRepository>());
  });

  test('mqttServiceProvider 建立 MqttService', () {
    final container = ProviderContainer();
    final service = container.read(mqttServiceProvider);

    expect(service, isA<MqttService>());
    expect(service.connectionState, MqttConnectionState.disconnected);
  });
}
