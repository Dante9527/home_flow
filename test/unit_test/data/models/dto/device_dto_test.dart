/// DeviceDto MQTT 與相等性測試
///
/// 驗證從 MQTT payload 到 DTO 的欄位映射，並確認 equality 與 toString 輸出。
///
/// ## 測試涵蓋範圍
/// - 缺少欄位時應使用預設值並保留 timestamp 與連線狀態
/// - 完整 payload 應對應所有屬性 (roomId/type/properties 等)
/// - 相同資料的 DeviceDto 應相等且 hashCode 相同
/// - toString 需包含實體與關鍵欄位以利除錯
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/models/dto/device_dto.dart';
import 'package:home_flow/data/services/mqtt/mqtt_message.dart';

void main() {
  group('DeviceDto.fromMqtt', () {
    test('缺少欄位時應使用預設值並保留 timestamp', () {
      final message = MqttMessage(
        topic: 'devices/1',
        payload:
            '{"id":"d1","status":"online","timestamp":"2024-01-01T00:00:00Z"}',
      );

      final dto = DeviceDto.fromMqtt(message);

      expect(dto.id, 'd1');
      expect(dto.connectionStatus, 'online');
      expect(dto.isOn, isFalse);
      expect(dto.lastSeen, '2024-01-01T00:00:00Z');
    });

    test('完整 MQTT payload 應正確轉換', () {
      final message = MqttMessage(
        topic: 'devices/1',
        payload:
            '{"id":"d1","name":"Lamp","type":"light","room_id":"r1","is_on":true,"properties":{"level":50},"connection_status":"online","battery_level":90}',
      );

      final dto = DeviceDto.fromMqtt(message);

      expect(dto.name, 'Lamp');
      expect(dto.type, 'light');
      expect(dto.roomId, 'r1');
      expect(dto.isOn, isTrue);
      expect(dto.properties['level'], 50);
      expect(dto.batteryLevel, 90);
    });
  });

  group('DeviceDto equality', () {
    test('相同欄位的 DeviceDto 應相等', () {
      final a = DeviceDto(
        id: 'd1',
        name: 'Lamp',
        type: 'light',
        roomId: 'r1',
        isOn: true,
        properties: const {'level': 50},
        connectionStatus: 'online',
        batteryLevel: 90,
      );
      final b = DeviceDto(
        id: 'd1',
        name: 'Lamp',
        type: 'light',
        roomId: 'r1',
        isOn: true,
        properties: const {'level': 50},
        connectionStatus: 'online',
        batteryLevel: 90,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('toString 應輸出關鍵欄位', () {
      final dto = DeviceDto(
        id: 'd2',
        name: 'Sensor',
        type: 'sensor',
        roomId: 'r1',
        isOn: false,
        properties: const {},
        connectionStatus: 'offline',
        batteryLevel: 50,
      );

      expect(dto.toString(), contains('DeviceDto'));
      expect(dto.toString(), contains('Sensor'));
    });
  });
}
