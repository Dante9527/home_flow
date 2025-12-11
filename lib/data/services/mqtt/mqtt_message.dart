/// MQTT 訊息封裝
///
/// 封裝 MQTT 訊息的主題、內容和時間戳,提供 JSON payload 解析與設備/房間 ID 提取功能
library;

import 'dart:convert';

/// MQTT 訊息封裝
///
/// 封裝 MQTT 訊息的主題、內容和時間戳
class MqttMessage {
  /// MQTT 主題
  final String topic;

  /// 訊息內容 (JSON 字串)
  final String payload;

  /// 訊息時間戳
  final DateTime timestamp;

  MqttMessage({required this.topic, required this.payload, DateTime? timestamp})
    : timestamp = timestamp ?? DateTime.now();

  /// 解析 payload 為 JSON 物件
  ///
  /// payload 必須是有效的 JSON 字串。如果解析失敗,拋出 [FormatException]
  ///
  /// 返回:
  /// - 解析後的 JSON 物件 (`Map<String, dynamic>`)
  ///
  /// 拋出:
  /// - [FormatException] 當 payload 不是有效的 JSON 時
  Map<String, dynamic> get json {
    try {
      return jsonDecode(payload) as Map<String, dynamic>;
    } catch (e) {
      throw FormatException('無法解析 MQTT payload: $e');
    }
  }

  /// 從主題中提取設備 ID
  ///
  /// 使用正則表達式匹配 `devices/{deviceId}/` 格式
  ///
  /// 返回:
  /// - 提取的設備 ID,如果無法匹配則返回 null
  ///
  /// 範例:
  /// ```dart
  /// final msg = MqttMessage(topic: 'devices/light-001/status', payload: '{}');
  /// print(msg.deviceId); // 輸出: light-001
  /// ```
  String? get deviceId {
    final pattern = RegExp(r'devices/([^/]+)/');
    final match = pattern.firstMatch(topic);
    return match?.group(1);
  }

  /// 從主題中提取房間 ID
  ///
  /// 使用正則表達式匹配 `rooms/{roomId}/` 格式
  ///
  /// 返回:
  /// - 提取的房間 ID,如果無法匹配則返回 null
  ///
  /// 範例:
  /// ```dart
  /// final msg = MqttMessage(topic: 'rooms/living-room/status', payload: '{}');
  /// print(msg.roomId); // 輸出: living-room
  /// ```
  String? get roomId {
    final pattern = RegExp(r'rooms/([^/]+)/');
    final match = pattern.firstMatch(topic);
    return match?.group(1);
  }

  /// 檢查訊息是否為設備狀態訊息
  ///
  /// 檢查主題是否包含 `devices/` 並以 `/status` 結尾
  ///
  /// 返回:
  /// - 若為設備狀態訊息則返回 true,否則返回 false
  bool get isDeviceStatus =>
      topic.contains('devices/') && topic.endsWith('/status');

  /// 檢查訊息是否為設備遙測訊息
  ///
  /// 檢查主題是否包含 `devices/` 並以 `/telemetry` 結尾
  ///
  /// 返回:
  /// - 若為設備遙測訊息則返回 true,否則返回 false
  bool get isDeviceTelemetry =>
      topic.contains('devices/') && topic.endsWith('/telemetry');

  /// 檢查訊息是否為房間狀態訊息。
  ///
  /// 檢查主題是否包含 `rooms/` 並以 `/status` 結尾
  ///
  /// 返回:
  /// - 若為房間狀態訊息則返回 true,否則返回 false
  bool get isRoomStatus =>
      topic.contains('rooms/') && topic.endsWith('/status');

  @override
  String toString() {
    return 'MqttMessage{topic: $topic, payload: $payload, timestamp: $timestamp}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MqttMessage &&
          runtimeType == other.runtimeType &&
          topic == other.topic &&
          payload == other.payload;

  @override
  int get hashCode => topic.hashCode ^ payload.hashCode;
}
