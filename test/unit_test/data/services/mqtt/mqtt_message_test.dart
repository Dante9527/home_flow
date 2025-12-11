/// MqttMessage 基礎屬性與解析測試
///
/// 驗證 payload JSON、topic 解析、旗標判斷以及 equality/toString
///
/// ## 測試涵蓋範圍
/// - json getter 能正確還原或拋出 FormatException
/// - topic 可解析 deviceId 與 roomId
/// - isDeviceStatus/isDeviceTelemetry/isRoomStatus 判斷正確
/// - 相同 topic/payload 應 equality/hashCode 相等
/// - toString 包含 topic 與 payload 資訊
library;

import 'package:home_flow/data/services/mqtt/mqtt_message.dart';
import 'package:test/test.dart';

void main() {
  group('MqttMessage', () {
    test('json getter 解析成功與失敗', () {
      final message = MqttMessage(
        topic: 'devices/light-1/status',
        payload: '{"a":1}',
      );
      expect(message.json, {'a': 1});

      final badMessage = MqttMessage(
        topic: 'devices/light-1/status',
        payload: 'invalid',
      );
      expect(() => badMessage.json, throwsA(isA<FormatException>()));
    });

    test('應該能解析 deviceId 與 roomId', () {
      final deviceMessage = MqttMessage(
        topic: 'devices/lamp-01/status',
        payload: '{}',
      );
      final roomMessage = MqttMessage(
        topic: 'rooms/living-room/status',
        payload: '{}',
      );

      expect(deviceMessage.deviceId, 'lamp-01');
      expect(roomMessage.roomId, 'living-room');
    });

    test('isDeviceStatus/Telemetry/RoomStatus 判斷', () {
      final status = MqttMessage(
        topic: 'devices/device-1/status',
        payload: '{}',
      );
      final telemetry = MqttMessage(
        topic: 'devices/device-2/telemetry',
        payload: '{}',
      );
      final roomStatus = MqttMessage(
        topic: 'rooms/room-1/status',
        payload: '{}',
      );

      expect(status.isDeviceStatus, isTrue);
      expect(telemetry.isDeviceTelemetry, isTrue);
      expect(roomStatus.isRoomStatus, isTrue);
    });

    test('相同 topic/payload 判定為相等', () {
      final a = MqttMessage(topic: 't/1', payload: '{"x":1}');
      final b = MqttMessage(topic: 't/1', payload: '{"x":1}');

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('toString 應包含 topic 與 payload', () {
      final message = MqttMessage(topic: 't/2', payload: '{"y":2}');

      expect(message.toString(), contains('t/2'));
      expect(message.toString(), contains('payload'));
    });
  });
}
