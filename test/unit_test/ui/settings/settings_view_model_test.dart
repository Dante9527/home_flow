/// SettingsViewModel 測試
///
/// 測試設定頁面的狀態管理邏輯，包含通知設定切換
///
/// ## 測試涵蓋範圍
/// - 初始化: 預設設定值、從 SharedPreferences 載入設定
/// - toggleNotifications: 切換通知啟用狀態、雙向切換
/// - toggleDeviceAlerts: 切換設備警報
/// - toggleAutomationAlerts: 切換自動化警報
/// - toggleEnergyAlerts: 切換能源警報
/// - SettingsState: copyWith 正確複製與保持原值
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/ui/settings/view_models/settings_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SettingsViewModel', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('初始化', () {
      test('應該有預設設定值', () {
        final settings = container.read(settingsViewModelProvider);

        expect(settings.notificationsEnabled, isTrue);
        expect(settings.deviceAlerts, isTrue);
        expect(settings.automationAlerts, isTrue);
        expect(settings.energyAlerts, isFalse);
      });

      test('應該從 SharedPreferences 載入設定', () async {
        SharedPreferences.setMockInitialValues({
          'notifications_enabled': false,
          'device_alerts': false,
          'automation_alerts': false,
          'energy_alerts': true,
        });
        container.dispose();
        container = ProviderContainer();

        // 監聽並等待狀態變化
        SettingsState? loadedSettings;
        final subscription = container.listen(settingsViewModelProvider, (
          _,
          next,
        ) {
          if (next.energyAlerts == true) {
            loadedSettings = next;
          }
        }, fireImmediately: true);
        addTearDown(subscription.close);

        // 等待異步載入完成 (最多 500ms)
        for (var i = 0; i < 50 && loadedSettings == null; i++) {
          await Future.delayed(const Duration(milliseconds: 10));
        }

        final settings = container.read(settingsViewModelProvider);

        expect(settings.notificationsEnabled, isFalse);
        expect(settings.deviceAlerts, isFalse);
        expect(settings.automationAlerts, isFalse);
        expect(settings.energyAlerts, isTrue);
      });
    });

    group('toggleNotifications', () {
      test('應該切換通知啟用狀態', () async {
        final initialState = container.read(settingsViewModelProvider);
        expect(initialState.notificationsEnabled, isTrue);

        await container
            .read(settingsViewModelProvider.notifier)
            .toggleNotifications();

        final updatedState = container.read(settingsViewModelProvider);
        expect(updatedState.notificationsEnabled, isFalse);
      });

      test('應該再次切換回啟用', () async {
        await container
            .read(settingsViewModelProvider.notifier)
            .toggleNotifications();

        await container
            .read(settingsViewModelProvider.notifier)
            .toggleNotifications();

        final state = container.read(settingsViewModelProvider);
        expect(state.notificationsEnabled, isTrue);
      });
    });

    group('toggleDeviceAlerts', () {
      test('應該切換設備警報', () async {
        final initialState = container.read(settingsViewModelProvider);
        expect(initialState.deviceAlerts, isTrue);

        await container
            .read(settingsViewModelProvider.notifier)
            .toggleDeviceAlerts();

        final updatedState = container.read(settingsViewModelProvider);
        expect(updatedState.deviceAlerts, isFalse);
      });
    });

    group('toggleAutomationAlerts', () {
      test('應該切換自動化警報', () async {
        final initialState = container.read(settingsViewModelProvider);
        expect(initialState.automationAlerts, isTrue);

        await container
            .read(settingsViewModelProvider.notifier)
            .toggleAutomationAlerts();

        final updatedState = container.read(settingsViewModelProvider);
        expect(updatedState.automationAlerts, isFalse);
      });
    });

    group('toggleEnergyAlerts', () {
      test('應該切換能源警報', () async {
        final initialState = container.read(settingsViewModelProvider);
        expect(initialState.energyAlerts, isFalse);

        await container
            .read(settingsViewModelProvider.notifier)
            .toggleEnergyAlerts();

        final updatedState = container.read(settingsViewModelProvider);
        expect(updatedState.energyAlerts, isTrue);
      });
    });
  });

  group('SettingsState', () {
    test('copyWith 應該正確複製狀態', () {
      const original = SettingsState(
        notificationsEnabled: true,
        deviceAlerts: true,
        automationAlerts: true,
        energyAlerts: false,
      );

      final copied = original.copyWith(
        notificationsEnabled: false,
        energyAlerts: true,
      );

      expect(copied.notificationsEnabled, isFalse);
      expect(copied.deviceAlerts, isTrue); // 保持不變
      expect(copied.automationAlerts, isTrue); // 保持不變
      expect(copied.energyAlerts, isTrue);
    });

    test('copyWith 未提供參數時應該保持原值', () {
      const original = SettingsState(
        notificationsEnabled: false,
        deviceAlerts: false,
        automationAlerts: false,
        energyAlerts: true,
      );

      final copied = original.copyWith();

      expect(copied.notificationsEnabled, isFalse);
      expect(copied.deviceAlerts, isFalse);
      expect(copied.automationAlerts, isFalse);
      expect(copied.energyAlerts, isTrue);
    });
  });
}
