/// 設備控制 ViewModel
///
/// 管理設備控制頁面的狀態,包含設備資訊和控制操作
library;

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/device_repository_impl.dart';
import '../../../domain/models/device.dart';
import '../../home/providers/mqtt_device_updates_provider.dart';

part 'device_control_view_model.g.dart';

/// 設備控制 ViewModel
///
/// 管理單一設備的狀態和控制操作,包含:
/// - 載入設備詳細資訊
/// - 監聽 MQTT 即時更新
/// - 切換設備開關
/// - 更新設備屬性 (如亮度、溫度)
///
/// 參數:
/// - [deviceId] 設備 ID
///
/// 範例:
/// ```dart
/// final deviceAsync = ref.watch(deviceControlViewModelProvider('device-1'));
/// final deviceNotifier = ref.read(deviceControlViewModelProvider('device-1').notifier);
///
/// // 取得設備資訊
/// deviceAsync.when(
///   data: (device) => DeviceControls(device: device),
///   loading: () => DeviceControlSkeleton(),
///   error: (e, st) => ErrorView(message: e.toString()),
/// );
///
/// // 切換開關
/// await deviceNotifier.toggle();
///
/// // 設定亮度
/// await deviceNotifier.setBrightness(80);
/// ```
@riverpod
class DeviceControlViewModel extends _$DeviceControlViewModel {
  @override
  FutureOr<Device> build(String deviceId) async {
    // 監聽此設備的 MQTT 更新 (由 Riverpod 自動管理生命週期)
    ref.listen(mqttDeviceUpdatesProvider, (_, asyncDevice) {
      asyncDevice.whenData((device) {
        if (device.id == deviceId) {
          state = AsyncData(device);
        }
      });
    });

    return _loadDevice(deviceId);
  }

  /// 載入設備資訊
  Future<Device> _loadDevice(String deviceId) async {
    final deviceRepository = await ref.read(deviceRepositoryProvider.future);
    final result = await deviceRepository.getDevice(deviceId);

    return result.fold(
      onOk: (device) => device,
      onError: (error) => throw error,
    );
  }

  /// 切換設備開關
  ///
  /// 返回切換是否成功。
  Future<bool> toggle() async {
    final device = state.value;
    if (device == null) return false;

    final deviceRepository = await ref.read(deviceRepositoryProvider.future);

    // 檢查 Provider 是否仍然有效
    if (!ref.mounted) return false;

    final result = await deviceRepository.toggleDevice(device.id);

    // 再次檢查
    if (!ref.mounted) return false;

    return result.fold(
      onOk: (updatedDevice) {
        state = AsyncData(updatedDevice);
        return true;
      },
      onError: (error) {
        state = AsyncError(error, StackTrace.current);
        return false;
      },
    );
  }

  /// 設定亮度
  ///
  /// 參數:
  /// - [value] 亮度值 (0-100)
  ///
  /// 返回設定是否成功。
  Future<bool> setBrightness(int value) async {
    final device = state.value;
    if (device == null) return false;

    try {
      final updatedDevice = device.updateProperty('brightness', value);
      return _updateDevice(updatedDevice);
    } catch (e) {
      state = AsyncError(e as Exception, StackTrace.current);
      return false;
    }
  }

  /// 設定溫度
  ///
  /// 參數:
  /// - [value] 溫度值 (10-35)
  ///
  /// 返回設定是否成功。
  Future<bool> setTemperature(double value) async {
    final device = state.value;
    if (device == null) return false;

    try {
      final updatedDevice = device.updateProperty('temperature', value);
      return _updateDevice(updatedDevice);
    } catch (e) {
      state = AsyncError(e as Exception, StackTrace.current);
      return false;
    }
  }

  /// 更新設備
  Future<bool> _updateDevice(Device device) async {
    final deviceRepository = await ref.read(deviceRepositoryProvider.future);

    // 檢查 Provider 是否仍然有效
    if (!ref.mounted) return false;

    final result = await deviceRepository.updateDevice(device);

    // 再次檢查
    if (!ref.mounted) return false;

    return result.fold(
      onOk: (updatedDevice) {
        state = AsyncData(updatedDevice);
        return true;
      },
      onError: (error) {
        state = AsyncError(error, StackTrace.current);
        return false;
      },
    );
  }

  /// 重新載入設備
  Future<void> refresh() async {
    final deviceId = state.value?.id;
    if (deviceId == null) return;

    state = const AsyncLoading();
    try {
      final device = await _loadDevice(deviceId);

      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return;

      state = AsyncData(device);
    } catch (e) {
      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return;

      state = AsyncError(e, StackTrace.current);
    }
  }
}
