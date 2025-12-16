/// 設定頁面 ViewModel
///
/// 管理設定頁面的狀態,包含主題、通知、帳號等設定
library;

import 'package:home_flow/data/repositories/auth_repository_impl.dart';
import 'package:home_flow/data/services/auth/auth_state_notifier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_view_model.g.dart';

/// 通知設定鍵
const _notificationsEnabledKey = 'notifications_enabled';
const _deviceAlertsKey = 'device_alerts';
const _automationAlertsKey = 'automation_alerts';
const _energyAlertsKey = 'energy_alerts';

/// 設定狀態
class SettingsState {
  /// 是否啟用通知
  final bool notificationsEnabled;

  /// 設備警報
  final bool deviceAlerts;

  /// 自動化警報
  final bool automationAlerts;

  /// 能源警報
  final bool energyAlerts;

  const SettingsState({
    this.notificationsEnabled = true,
    this.deviceAlerts = true,
    this.automationAlerts = true,
    this.energyAlerts = false,
  });

  SettingsState copyWith({
    bool? notificationsEnabled,
    bool? deviceAlerts,
    bool? automationAlerts,
    bool? energyAlerts,
  }) {
    return SettingsState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      deviceAlerts: deviceAlerts ?? this.deviceAlerts,
      automationAlerts: automationAlerts ?? this.automationAlerts,
      energyAlerts: energyAlerts ?? this.energyAlerts,
    );
  }
}

/// 設定頁面 ViewModel
///
/// 管理設定頁面的狀態和業務邏輯,包含:
/// - 通知設定
/// - 帳號登出
///
/// 範例:
/// ```dart
/// final settings = ref.watch(settingsViewModelProvider);
/// final settingsNotifier = ref.read(settingsViewModelProvider.notifier);
///
/// // 切換通知
/// await settingsNotifier.toggleNotifications();
///
/// // 登出
/// await settingsNotifier.logout();
/// ```
@riverpod
class SettingsViewModel extends _$SettingsViewModel {
  @override
  SettingsState build() {
    _loadSettings();
    return const SettingsState();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = SettingsState(
        notificationsEnabled: prefs.getBool(_notificationsEnabledKey) ?? true,
        deviceAlerts: prefs.getBool(_deviceAlertsKey) ?? true,
        automationAlerts: prefs.getBool(_automationAlertsKey) ?? true,
        energyAlerts: prefs.getBool(_energyAlertsKey) ?? false,
      );
    } catch (e) {
      // 載入失敗時使用預設值
    }
  }

  /// 切換通知啟用狀態
  Future<void> toggleNotifications() async {
    final newValue = !state.notificationsEnabled;
    state = state.copyWith(notificationsEnabled: newValue);
    await _saveBool(_notificationsEnabledKey, newValue);
  }

  /// 切換設備警報
  Future<void> toggleDeviceAlerts() async {
    final newValue = !state.deviceAlerts;
    state = state.copyWith(deviceAlerts: newValue);
    await _saveBool(_deviceAlertsKey, newValue);
  }

  /// 切換自動化警報
  Future<void> toggleAutomationAlerts() async {
    final newValue = !state.automationAlerts;
    state = state.copyWith(automationAlerts: newValue);
    await _saveBool(_automationAlertsKey, newValue);
  }

  /// 切換能源警報
  Future<void> toggleEnergyAlerts() async {
    final newValue = !state.energyAlerts;
    state = state.copyWith(energyAlerts: newValue);
    await _saveBool(_energyAlertsKey, newValue);
  }

  Future<void> _saveBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      // 儲存失敗時靜默處理
    }
  }

  /// 登出
  ///
  /// 清除持久化的認證資料，並更新認證狀態為未認證，
  /// 觸發路由守衛重新評估。
  Future<void> logout() async {
    // 清除持久化的 Token 和 User 資料
    final authRepository = await ref.read(authRepositoryProvider.future);
    await authRepository.logout();

    // 更新路由守衛狀態
    final authNotifier = ref.read(authStateProvider);
    authNotifier.updateStatus(false);
  }
}
