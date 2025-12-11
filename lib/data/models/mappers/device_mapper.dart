/// 設備 DTO 與 Domain Model 轉換器
///
/// 提供 DeviceDto 與 Device 之間的雙向轉換，包含枚舉轉換和日期轉換。
library;

import 'package:home_flow/data/models/dto/device_dto.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';

/// 設備 DTO 與 Domain Model 轉換器
///
/// 提供 DeviceDto 與 Device 之間的雙向轉換,包含:
/// - DTO → Domain Model (toDomain)
/// - Domain Model → DTO (fromDomain)
/// - 枚舉轉換 (String ↔ DeviceType, ConnectionStatus)
/// - 日期轉換 (ISO 8601 ↔ DateTime)
class DeviceMapper {
  /// 將 DeviceDto 轉換為 Device 領域模型
  ///
  /// 參數:
  /// - [dto] 資料傳輸物件
  ///
  /// 返回:
  /// - Device 領域模型
  ///
  /// 拋出:
  /// - [ValidationException] 當遇到未知的設備型態時
  static Device toDomain(DeviceDto dto) {
    return Device(
      id: dto.id,
      name: dto.name,
      type: _mapDeviceType(dto.type),
      roomId: dto.roomId,
      isOn: dto.isOn,
      properties: Map<String, Object?>.from(dto.properties),
      connectionStatus: _mapConnectionStatus(dto.connectionStatus),
      batteryLevel: dto.batteryLevel,
      lastSeen: dto.lastSeen != null ? DateTime.tryParse(dto.lastSeen!) : null,
    );
  }

  /// 將 Device 領域模型轉換為 DeviceDto
  ///
  /// 參數:
  /// - [device] Device 領域模型
  ///
  /// 返回:
  /// - DeviceDto 資料傳輸物件
  static DeviceDto fromDomain(Device device) {
    return DeviceDto(
      id: device.id,
      name: device.name,
      type: device.type.name,
      roomId: device.roomId,
      isOn: device.isOn,
      properties: Map<String, dynamic>.from(device.properties),
      connectionStatus: device.connectionStatus.name,
      batteryLevel: device.batteryLevel,
      lastSeen: device.lastSeen?.toIso8601String(),
    );
  }

  /// 將字串轉換為 DeviceType 枚舉
  ///
  /// 參數:
  /// - [type] 設備型態字串 (light, thermostat, sensor, camera, plug)
  ///
  /// 返回:
  /// - 對應的 DeviceType 枚舉
  ///
  /// 拋出:
  /// - [ValidationException] 當遇到未知的設備型態時
  static DeviceType _mapDeviceType(String type) {
    try {
      return DeviceType.values.firstWhere((e) => e.name == type);
    } catch (_) {
      throw ValidationException('未知的設備型態: $type');
    }
  }

  /// 將字串轉換為 ConnectionStatus 枚舉
  ///
  /// 參數:
  /// - [status] 連線狀態字串 (online, offline, error)
  ///
  /// 返回:
  /// - 對應的 ConnectionStatus 枚舉
  ///
  /// 注意: 如果無法識別,預設返回 offline
  static ConnectionStatus _mapConnectionStatus(String status) {
    try {
      return ConnectionStatus.values.firstWhere((e) => e.name == status);
    } catch (_) {
      // 預設為離線狀態
      return ConnectionStatus.offline;
    }
  }

  /// 批量轉換 DTO 列表為 Domain Model 列表
  ///
  /// 參數:
  /// - [dtos] DeviceDto 列表
  ///
  /// 返回:
  /// - Device 列表
  static List<Device> toDomainList(List<DeviceDto> dtos) {
    return dtos.map((dto) => toDomain(dto)).toList();
  }

  /// 批量轉換 Domain Model 列表為 DTO 列表
  ///
  /// 參數:
  /// - [devices] Device 列表
  ///
  /// 返回:
  /// - DeviceDto 列表
  static List<DeviceDto> fromDomainList(List<Device> devices) {
    return devices.map((device) => fromDomain(device)).toList();
  }
}
