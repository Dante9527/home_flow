/// 設備資料傳輸物件 (DTO)
///
/// 用於 API 與 MQTT 資料傳輸的 JSON 序列化,封裝設備的所有屬性
/// 並支援從 MQTT 訊息中解析部分欄位更新
library;

import 'package:home_flow/data/services/mqtt/mqtt_message.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device_dto.g.dart';

/// 設備資料傳輸物件 (DTO)
///
/// 用於 API 與 MQTT 資料傳輸的 JSON 序列化類別
/// 欄位名稱使用 snake_case 對應後端 API 格式
@JsonSerializable()
class DeviceDto {
  /// 設備 ID
  final String id;

  /// 設備名稱
  final String name;

  /// 設備型態 (light, thermostat, sensor, camera, plug)
  final String type;

  /// 所屬房間 ID
  @JsonKey(name: 'room_id')
  final String? roomId;

  /// 開關狀態
  @JsonKey(name: 'is_on')
  final bool isOn;

  /// 動態屬性 Map
  final Map<String, dynamic> properties;

  /// 連線狀態 (online, offline, error)
  @JsonKey(name: 'connection_status')
  final String connectionStatus;

  /// 電量百分比 (0-100)
  @JsonKey(name: 'battery_level')
  final int batteryLevel;

  /// 最後查看時間 (ISO 8601 字串)
  @JsonKey(name: 'last_seen')
  final String? lastSeen;

  const DeviceDto({
    required this.id,
    required this.name,
    required this.type,
    this.roomId,
    required this.isOn,
    required this.properties,
    required this.connectionStatus,
    required this.batteryLevel,
    this.lastSeen,
  });

  /// 從 JSON 建立 DTO
  factory DeviceDto.fromJson(Map<String, dynamic> json) =>
      _$DeviceDtoFromJson(json);

  /// 轉換為 JSON
  Map<String, dynamic> toJson() => _$DeviceDtoToJson(this);

  /// 從 MQTT 訊息建立 DTO
  ///
  /// MQTT payload 可能只包含部分欄位 (例如僅狀態更新)。
  /// 未提供的欄位使用預設值。
  ///
  /// 參數:
  /// - [message] MQTT 訊息
  ///
  /// 返回:
  /// - 部分欄位的 DeviceDto
  factory DeviceDto.fromMqtt(MqttMessage message) {
    final json = message.json;

    return DeviceDto(
      id: json['id'] as String? ?? message.deviceId ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'unknown',
      roomId: json['room_id'] as String?,
      isOn: json['is_on'] as bool? ?? false,
      properties: Map<String, dynamic>.from(json['properties'] ?? {}),
      connectionStatus:
          json['connection_status'] as String? ??
          json['status'] as String? ??
          'unknown',
      batteryLevel: json['battery_level'] as int? ?? 100,
      lastSeen: json['last_seen'] as String? ?? json['timestamp'] as String?,
    );
  }

  @override
  String toString() {
    return 'DeviceDto{id: $id, name: $name, type: $type, isOn: $isOn}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeviceDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          type == other.type &&
          roomId == other.roomId &&
          isOn == other.isOn &&
          connectionStatus == other.connectionStatus &&
          batteryLevel == other.batteryLevel;

  @override
  int get hashCode =>
      id.hashCode ^ name.hashCode ^ type.hashCode ^ isOn.hashCode;
}
