/// 房間詳情 ViewModel
///
/// 管理房間詳情頁面的狀態,包含房間資訊、設備列表和即時更新
library;

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/device_repository_impl.dart';
import '../../../data/repositories/room_repository_impl.dart';
import '../../../domain/models/device.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/room.dart';
import '../../home/providers/mqtt_device_updates_provider.dart';

part 'room_detail_view_model.g.dart';

/// 房間詳情狀態
///
/// 封裝房間詳情頁面所需的所有資料狀態。
class RoomDetailState {
  /// 房間資料
  final Room room;

  /// 房間內的設備列表
  final List<Device> devices;

  /// 錯誤訊息
  final String? errorMessage;

  const RoomDetailState({
    required this.room,
    this.devices = const [],
    this.errorMessage,
  });

  /// 啟用中的設備數量
  int get activeDeviceCount => devices.where((d) => d.isOn).length;

  /// 離線設備數量
  int get offlineDeviceCount => devices
      .where((d) => d.connectionStatus == ConnectionStatus.offline)
      .length;

  /// 複製並修改
  RoomDetailState copyWith({
    Room? room,
    List<Device>? devices,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RoomDetailState(
      room: room ?? this.room,
      devices: devices ?? this.devices,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// 房間詳情 ViewModel
///
/// 管理單一房間的狀態和業務邏輯,包含:
/// - 載入房間詳細資訊和設備列表
/// - 監聽 MQTT 即時更新
/// - 處理設備切換操作
///
/// 參數:
/// - [roomId] 房間 ID
///
/// 範例:
/// ```dart
/// final roomDetailAsync = ref.watch(roomDetailViewModelProvider('room-1'));
/// final roomDetailNotifier = ref.read(roomDetailViewModelProvider('room-1').notifier);
///
/// // 取得房間資訊
/// roomDetailAsync.when(
///   data: (state) => RoomDetailContent(state: state),
///   loading: () => RoomDetailSkeleton(),
///   error: (e, st) => ErrorView(message: e.toString()),
/// );
///
/// // 切換設備
/// await roomDetailNotifier.toggleDevice('device-1');
///
/// // 重新載入
/// await roomDetailNotifier.refresh();
/// ```
@riverpod
class RoomDetailViewModel extends _$RoomDetailViewModel {
  @override
  FutureOr<RoomDetailState> build(String roomId) async {
    // 監聽 MQTT 設備更新 (由 Riverpod 自動管理生命週期)
    ref.listen(mqttDeviceUpdatesProvider, (_, asyncDevice) {
      asyncDevice.whenData(_handleDeviceUpdate);
    });

    return _loadRoomData(roomId);
  }

  /// 載入房間資料
  Future<RoomDetailState> _loadRoomData(String roomId) async {
    final roomRepository = await ref.read(roomRepositoryProvider.future);
    final deviceRepository = await ref.read(deviceRepositoryProvider.future);

    // 取得房間資訊
    final roomResult = await roomRepository.getRoom(roomId);

    return roomResult.fold(
      onOk: (room) async {
        // 取得房間內的設備
        final devicesResult = await deviceRepository.getDevices();
        final devices = devicesResult.fold(
          onOk: (allDevices) =>
              allDevices.where((d) => d.roomId == roomId).toList(),
          onError: (_) => <Device>[],
        );

        return RoomDetailState(room: room, devices: devices);
      },
      onError: (error) => throw error,
    );
  }

  /// 處理 MQTT 設備更新
  void _handleDeviceUpdate(Device updatedDevice) {
    final currentState = state.value;
    if (currentState == null) return;

    // 只處理此房間的設備
    if (updatedDevice.roomId != currentState.room.id) return;

    // 更新設備列表中的設備
    final updatedDevices = currentState.devices.map((device) {
      if (device.id == updatedDevice.id) {
        return updatedDevice;
      }
      return device;
    }).toList();

    // 更新房間統計
    final activeCount = updatedDevices.where((d) => d.isOn).length;
    final offlineCount = updatedDevices
        .where((d) => d.connectionStatus == ConnectionStatus.offline)
        .length;

    final updatedRoom = currentState.room.copyWith(
      activeCount: activeCount,
      offlineCount: offlineCount,
    );

    state = AsyncData(
      currentState.copyWith(devices: updatedDevices, room: updatedRoom),
    );
  }

  /// 切換設備開關
  ///
  /// 參數:
  /// - [deviceId] 要切換的設備 ID
  ///
  /// 返回切換是否成功。
  Future<bool> toggleDevice(String deviceId) async {
    final deviceRepository = await ref.read(deviceRepositoryProvider.future);

    // 檢查 Provider 是否仍然有效
    if (!ref.mounted) return false;

    final result = await deviceRepository.toggleDevice(deviceId);

    // 再次檢查
    if (!ref.mounted) return false;

    return result.fold(
      onOk: (updatedDevice) {
        _handleDeviceUpdate(updatedDevice);
        return true;
      },
      onError: (error) {
        final currentState = state.value;
        if (currentState != null) {
          state = AsyncData(
            currentState.copyWith(errorMessage: '切換設備失敗: ${error.toString()}'),
          );
        }
        return false;
      },
    );
  }

  /// 重新載入房間資料
  Future<void> refresh() async {
    final roomId = state.value?.room.id;
    if (roomId == null) return;

    state = const AsyncLoading();
    try {
      final data = await _loadRoomData(roomId);

      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return;

      state = AsyncData(data);
    } catch (e) {
      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return;

      state = AsyncError(e, StackTrace.current);
    }
  }

  /// 清除錯誤訊息
  void clearError() {
    final currentState = state.value;
    if (currentState?.errorMessage != null) {
      state = AsyncData(currentState!.copyWith(clearError: true));
    }
  }
}
