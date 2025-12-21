/// 首頁 ViewModel
///
/// 管理首頁的狀態,包含房間列表、設備摘要、MQTT 即時更新處理。
library;

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/device_repository_impl.dart';
import '../../../data/repositories/room_repository_impl.dart';
import '../../../domain/models/device.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/room.dart';
import '../../../utils/result.dart';
import '../providers/mqtt_device_updates_provider.dart';

part 'home_view_model.g.dart';

/// 首頁狀態
///
/// 封裝首頁所需的所有資料狀態。
class HomeState {
  /// 房間列表
  final List<Room> rooms;

  /// 設備列表
  final List<Device> devices;

  /// 設備 ID 到索引的映射（用於 O(1) 查找）
  final Map<String, int> _deviceIndex;

  /// 錯誤訊息
  final String? errorMessage;

  /// 建構首頁狀態
  ///
  /// 自動建立設備索引以支援 O(1) 設備查找。
  HomeState({this.rooms = const [], this.devices = const [], this.errorMessage})
    : _deviceIndex = {
        for (var i = 0; i < devices.length; i++) devices[i].id: i,
      };

  /// O(1) 更新單一設備
  ///
  /// 返回新的 HomeState，若設備不存在則返回原狀態。
  HomeState updateDevice(Device device) {
    final index = _deviceIndex[device.id];
    if (index == null) return this;

    final newDevices = List<Device>.from(devices);
    newDevices[index] = device;
    return copyWith(devices: newDevices);
  }

  /// 線上設備數量
  int get onlineDeviceCount => devices
      .where((d) => d.connectionStatus == ConnectionStatus.online)
      .length;

  /// 離線設備數量
  int get offlineDeviceCount => devices
      .where((d) => d.connectionStatus == ConnectionStatus.offline)
      .length;

  /// 開啟的設備數量
  int get activeDeviceCount => devices.where((d) => d.isOn).length;

  /// 總設備數量
  int get totalDeviceCount => devices.length;

  /// 複製並修改
  HomeState copyWith({
    List<Room>? rooms,
    List<Device>? devices,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      rooms: rooms ?? this.rooms,
      devices: devices ?? this.devices,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// 首頁 ViewModel
///
/// 管理首頁的狀態和業務邏輯,包含:
/// - 載入房間和設備列表
/// - 監聽 MQTT 即時更新
/// - 處理設備切換操作
///
/// 範例:
/// ```dart
/// final homeState = ref.watch(homeViewModelProvider);
/// final homeNotifier = ref.read(homeViewModelProvider.notifier);
///
/// // 取得房間列表
/// homeState.when(
///   data: (state) => RoomList(rooms: state.rooms),
///   loading: () => HomeSkeleton(),
///   error: (e, st) => ErrorView(message: e.toString()),
/// );
///
/// // 切換設備
/// await homeNotifier.toggleDevice('device-1');
///
/// // 重新載入
/// await homeNotifier.refresh();
/// ```
@Riverpod(keepAlive: true)
class HomeViewModel extends _$HomeViewModel {
  @override
  FutureOr<HomeState> build() async {
    // 監聯 MQTT 設備更新 (由 Riverpod 自動管理生命週期)
    ref.listen(mqttDeviceUpdatesProvider, (_, asyncDevice) {
      asyncDevice.whenData(_handleDeviceUpdate);
    });

    return _loadHomeData();
  }

  /// 載入首頁資料
  Future<HomeState> _loadHomeData() async {
    final roomRepository = await ref.read(roomRepositoryProvider.future);
    final deviceRepository = await ref.read(deviceRepositoryProvider.future);

    // 並行載入房間和設備
    final results = await Future.wait([
      roomRepository.getRooms(),
      deviceRepository.getDevices(),
    ]);

    final roomsResult = results[0] as Result<List<Room>>;
    final devicesResult = results[1] as Result<List<Device>>;

    // 處理結果
    final rooms = roomsResult.fold(
      onOk: (rooms) => rooms,
      onError: (_) => <Room>[],
    );

    final devices = devicesResult.fold(
      onOk: (devices) => devices,
      onError: (_) => <Device>[],
    );

    // 檢查是否有錯誤
    String? errorMessage;
    if (roomsResult case Error(:final error)) {
      errorMessage = error.toString();
    } else if (devicesResult case Error(:final error)) {
      errorMessage = error.toString();
    }

    return HomeState(
      rooms: rooms,
      devices: devices,
      errorMessage: errorMessage,
    );
  }

  /// 處理 MQTT 設備更新
  void _handleDeviceUpdate(Device updatedDevice) {
    final currentState = state.value;
    if (currentState == null) return;

    // O(1) 更新設備列表中的設備
    final updatedState = currentState.updateDevice(updatedDevice);

    // 如果設備未找到，不需要更新
    if (identical(updatedState, currentState)) return;

    // 更新房間統計
    final updatedRooms = _updateRoomStats(
      updatedState.rooms,
      updatedState.devices,
    );

    state = AsyncData(updatedState.copyWith(rooms: updatedRooms));
  }

  /// 更新房間統計資訊
  List<Room> _updateRoomStats(List<Room> rooms, List<Device> devices) {
    return rooms.map((room) {
      final roomDevices = devices.where((d) => d.roomId == room.id).toList();
      final activeCount = roomDevices.where((d) => d.isOn).length;
      final offlineCount = roomDevices
          .where((d) => d.connectionStatus == ConnectionStatus.offline)
          .length;

      return room.copyWith(
        activeCount: activeCount,
        offlineCount: offlineCount,
      );
    }).toList();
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
        // 設定錯誤訊息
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

  /// 重新載入首頁資料
  Future<void> refresh() async {
    state = const AsyncLoading();
    final data = await _loadHomeData();

    // 檢查 Provider 是否仍然有效
    if (!ref.mounted) return;

    state = AsyncData(data);
  }

  /// 清除錯誤訊息
  void clearError() {
    final currentState = state.value;
    if (currentState?.errorMessage != null) {
      state = AsyncData(currentState!.copyWith(clearError: true));
    }
  }
}
