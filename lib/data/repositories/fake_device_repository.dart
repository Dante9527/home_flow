/// 假設備 Repository (開發用)
///
/// 提供模擬的設備資料，用於開發和測試環境
///
/// 不需要後端 API 或 MQTT 連線，完全離線運作
library;

import 'dart:async';

import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/utils/result.dart';

/// 假設備 Repository 實作
///
/// 開發環境使用，提供以下功能：
/// - 預設 5 個假設備（燈、空調、感測器、插座）
/// - 模擬設備開關切換
/// - 模擬即時更新 Stream
/// - 不需要後端 API 或 MQTT
///
/// 假設備列表：
/// - 客廳主燈 (light-1)
/// - 臥室燈 (light-2)
/// - 客廳空調 (thermostat-1)
/// - 溫度感測器 (sensor-1)
/// - 智慧插座 (plug-1)
class FakeDeviceRepository implements DeviceRepository {
  /// 內部設備狀態
  final List<Device> _devices = [
    Device(
      id: 'light-1',
      name: '客廳主燈',
      type: DeviceType.light,
      roomId: 'living-room',
      isOn: true,
      properties: {'brightness': 80},
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 100,
      lastSeen: DateTime.now(),
    ),
    Device(
      id: 'light-2',
      name: '臥室燈',
      type: DeviceType.light,
      roomId: 'bedroom',
      isOn: false,
      properties: {'brightness': 50},
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 100,
      lastSeen: DateTime.now(),
    ),
    Device(
      id: 'thermostat-1',
      name: '客廳空調',
      type: DeviceType.thermostat,
      roomId: 'living-room',
      isOn: true,
      properties: {'temperature': 24},
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 100,
      lastSeen: DateTime.now(),
    ),
    Device(
      id: 'sensor-1',
      name: '溫度感測器',
      type: DeviceType.sensor,
      roomId: 'living-room',
      isOn: true,
      properties: {'temperature': 26, 'humidity': 65},
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 85,
      lastSeen: DateTime.now(),
    ),
    Device(
      id: 'plug-1',
      name: '智慧插座',
      type: DeviceType.plug,
      roomId: 'bedroom',
      isOn: false,
      properties: {},
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 100,
      lastSeen: DateTime.now(),
    ),
    Device(
      id: 'camera-1',
      name: '客廳攝影機',
      type: DeviceType.camera,
      roomId: 'living-room',
      isOn: true,
      properties: {'isRecording': false},
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 100,
      lastSeen: DateTime.now(),
    ),
  ];

  /// 設備更新 Stream Controller
  final StreamController<Device> _deviceUpdatesController =
      StreamController<Device>.broadcast();

  @override
  Future<Result<List<Device>>> getDevices() async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 返回設備列表的複本
    return Result.ok(List<Device>.from(_devices));
  }

  @override
  Future<Result<Device>> getDevice(String id) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 200));

    // 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('設備 ID 不可為空'));
    }

    // 查找設備
    final index = _devices.indexWhere((d) => d.id == id);
    if (index == -1) {
      return Result.error(NotFoundException('設備不存在: $id'));
    }

    return Result.ok(_devices[index]);
  }

  @override
  Stream<Device> watchDeviceUpdates() {
    return _deviceUpdatesController.stream;
  }

  @override
  Future<Result<Device>> toggleDevice(String id) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('設備 ID 不可為空'));
    }

    // 查找設備
    final index = _devices.indexWhere((d) => d.id == id);
    if (index == -1) {
      return Result.error(NotFoundException('設備不存在: $id'));
    }

    // 切換開關狀態
    final device = _devices[index];
    final toggledDevice = device.copyWith(
      isOn: !device.isOn,
      lastSeen: DateTime.now(),
    );

    // 更新內部狀態
    _devices[index] = toggledDevice;

    // 發送更新事件
    _deviceUpdatesController.add(toggledDevice);

    return Result.ok(toggledDevice);
  }

  @override
  Future<Result<Device>> updateDevice(Device device) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 查找設備
    final index = _devices.indexWhere((d) => d.id == device.id);
    if (index == -1) {
      return Result.error(NotFoundException('設備不存在: ${device.id}'));
    }

    // 更新設備
    final updatedDevice = device.copyWith(lastSeen: DateTime.now());
    _devices[index] = updatedDevice;

    // 發送更新事件
    _deviceUpdatesController.add(updatedDevice);

    return Result.ok(updatedDevice);
  }

  @override
  Future<Result<void>> deleteDevice(String id) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('設備 ID 不可為空'));
    }

    // 查找設備
    final index = _devices.indexWhere((d) => d.id == id);
    if (index == -1) {
      return Result.error(NotFoundException('設備不存在: $id'));
    }

    // 刪除設備
    _devices.removeAt(index);

    return const Result.ok(null);
  }

  /// 模擬 MQTT 訊息 (供測試使用)
  ///
  /// 發送一個假的設備更新事件到 Stream。
  ///
  /// 參數:
  /// - [device] 要發送的設備狀態
  void simulateDeviceUpdate(Device device) {
    final index = _devices.indexWhere((d) => d.id == device.id);
    if (index != -1) {
      _devices[index] = device;
    }
    _deviceUpdatesController.add(device);
  }

  /// 釋放資源
  void dispose() {
    _deviceUpdatesController.close();
  }
}
