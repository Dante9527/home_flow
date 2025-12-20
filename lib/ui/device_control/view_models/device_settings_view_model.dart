/// 設備設定 ViewModel
///
/// 管理設備設定頁面的狀態，包含設備資訊更新和房間變更
library;

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/device_repository_impl.dart';
import '../../../data/repositories/room_repository_impl.dart';
import '../../../domain/models/device.dart';
import '../../../domain/models/room.dart';

part 'device_settings_view_model.g.dart';

/// 設備設定狀態
///
/// 包含設備資訊和可用的房間列表。
class DeviceSettingsState {
  /// 設備資訊
  final Device device;

  /// 可用的房間列表
  final List<Room> availableRooms;

  const DeviceSettingsState({
    required this.device,
    this.availableRooms = const [],
  });

  /// 複製並更新狀態
  DeviceSettingsState copyWith({Device? device, List<Room>? availableRooms}) {
    return DeviceSettingsState(
      device: device ?? this.device,
      availableRooms: availableRooms ?? this.availableRooms,
    );
  }
}

/// 設備設定 ViewModel
///
/// 管理設備設定頁面的狀態和業務邏輯，包含:
/// - 載入設備詳細資訊
/// - 載入可用房間列表
/// - 更新設備名稱
/// - 變更設備所屬房間
/// - 刪除設備
///
/// 參數:
/// - [deviceId] 設備 ID
///
/// 範例:
/// ```dart
/// final settingsAsync = ref.watch(deviceSettingsViewModelProvider('device-1'));
/// final notifier = ref.read(deviceSettingsViewModelProvider('device-1').notifier);
///
/// // 取得設定狀態
/// settingsAsync.when(
///   data: (state) => DeviceSettingsForm(state: state),
///   loading: () => DeviceSettingsSkeleton(),
///   error: (e, st) => ErrorView(message: e.toString()),
/// );
///
/// // 更新設備名稱
/// await notifier.updateDeviceName('新名稱');
///
/// // 變更房間
/// await notifier.updateDeviceRoom('room-2');
/// ```
@riverpod
class DeviceSettingsViewModel extends _$DeviceSettingsViewModel {
  @override
  FutureOr<DeviceSettingsState> build(String deviceId) async {
    final device = await _loadDevice(deviceId);
    final rooms = await _loadRooms();

    return DeviceSettingsState(device: device, availableRooms: rooms);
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

  /// 載入房間列表
  Future<List<Room>> _loadRooms() async {
    final roomRepository = await ref.read(roomRepositoryProvider.future);
    final result = await roomRepository.getRooms();

    return result.fold(onOk: (rooms) => rooms, onError: (_) => <Room>[]);
  }

  /// 更新設備名稱
  ///
  /// 參數:
  /// - [newName] 新的設備名稱
  ///
  /// 返回更新是否成功。
  Future<bool> updateDeviceName(String newName) async {
    final currentState = state.value;
    if (currentState == null) return false;

    final trimmedName = newName.trim();
    if (trimmedName.isEmpty) return false;
    if (trimmedName == currentState.device.name) return true;

    try {
      final updatedDevice = currentState.device.copyWith(name: trimmedName);
      final deviceRepository = await ref.read(deviceRepositoryProvider.future);

      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return false;

      final result = await deviceRepository.updateDevice(updatedDevice);

      // 再次檢查
      if (!ref.mounted) return false;

      return result.fold(
        onOk: (device) {
          state = AsyncData(currentState.copyWith(device: device));
          return true;
        },
        onError: (error) {
          state = AsyncError(error, StackTrace.current);
          return false;
        },
      );
    } catch (e) {
      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return false;

      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }

  /// 變更設備所屬房間
  ///
  /// 參數:
  /// - [roomId] 新的房間 ID，null 表示移除房間歸屬
  ///
  /// 返回更新是否成功。
  Future<bool> updateDeviceRoom(String? roomId) async {
    final currentState = state.value;
    if (currentState == null) return false;

    if (roomId == currentState.device.roomId) return true;

    try {
      final updatedDevice = currentState.device.copyWith(roomId: roomId);
      final deviceRepository = await ref.read(deviceRepositoryProvider.future);

      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return false;

      final result = await deviceRepository.updateDevice(updatedDevice);

      // 再次檢查
      if (!ref.mounted) return false;

      return result.fold(
        onOk: (device) {
          state = AsyncData(currentState.copyWith(device: device));
          return true;
        },
        onError: (error) {
          state = AsyncError(error, StackTrace.current);
          return false;
        },
      );
    } catch (e) {
      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return false;

      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }

  /// 刪除設備
  ///
  /// 注意：此操作無法復原。
  ///
  /// 返回刪除是否成功。
  Future<bool> deleteDevice() async {
    final currentState = state.value;
    if (currentState == null) return false;

    try {
      final deviceRepository = await ref.read(deviceRepositoryProvider.future);

      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return false;

      final result = await deviceRepository.deleteDevice(
        currentState.device.id,
      );

      // 再次檢查
      if (!ref.mounted) return false;

      return result.fold(
        onOk: (_) => true,
        onError: (error) {
          state = AsyncError(error, StackTrace.current);
          return false;
        },
      );
    } catch (e) {
      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return false;

      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }

  /// 重新載入設備設定
  Future<void> refresh() async {
    final deviceId = state.value?.device.id;
    if (deviceId == null) return;

    state = const AsyncLoading();
    try {
      final device = await _loadDevice(deviceId);
      final rooms = await _loadRooms();

      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return;

      state = AsyncData(
        DeviceSettingsState(device: device, availableRooms: rooms),
      );
    } catch (e) {
      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return;

      state = AsyncError(e, StackTrace.current);
    }
  }
}
