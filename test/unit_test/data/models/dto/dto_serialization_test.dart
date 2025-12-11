/// DTO 序列化與 equality 測試集合
///
/// 確保 Auth/Room/Scene/Automation/Device 等 DTO 正確序列化、反序列化與 equality 行為。
///
/// ## 測試涵蓋範圍
/// - Auth login/response DTO 的 snake_case 序列化與 tokens/user 還原
/// - Room/Scene DTO round-trip json、actions fields 與 payload 保留
/// - AutomationDto 含 triggers/conditions/actions 的完整序列化與拆解
/// - DeviceDto JSON/mqtt round-trip、topic-id 解析與預設值
/// - RoomDto/SceneActionDto equality/hashCode 以及 payload/sort 行為
library;

import 'package:home_flow/data/models/dto/auth_dtos.dart';
import 'package:home_flow/data/models/dto/automation_dto.dart';
import 'package:home_flow/data/models/dto/device_dto.dart';
import 'package:home_flow/data/models/dto/room_dto.dart';
import 'package:home_flow/data/models/dto/scene_dto.dart';
import 'package:home_flow/data/services/mqtt/mqtt_message.dart';
import 'package:test/test.dart';

void main() {
  group('Auth DTO', () {
    test('LoginRequestDto toJson 使用 snake_case', () {
      const dto = LoginRequestDto(email: 'a@b.com', password: '1234');
      expect(dto.toJson(), equals({'email': 'a@b.com', 'password': '1234'}));
    });

    test('AuthResponseDto fromJson 解析 tokens 與 user', () {
      final json = {
        'user': {
          'id': 'u1',
          'name': 'Tester',
          'email': 'a@b.com',
          'role': 'user',
        },
        'tokens': {
          'access_token': 'acc',
          'refresh_token': 'ref',
          'expires_at': '2024-12-31T00:00:00Z',
          'token_type': 'Bearer',
        },
      };

      final dto = AuthResponseDto.fromJson(json);
      expect(dto.tokens.accessToken, 'acc');
      expect(dto.user.email, 'a@b.com');
    });
  });

  group('RoomDto', () {
    test('toJson/fromJson round trip', () {
      const dto = RoomDto(
        id: 'room-1',
        name: '客廳',
        deviceIds: ['d1', 'd2'],
        favorite: true,
        iconKey: 'living',
        activeCount: 1,
        offlineCount: 0,
      );

      final json = dto.toJson();
      final restored = RoomDto.fromJson(json);

      expect(restored, dto);
      expect(json['device_ids'], ['d1', 'd2']);
    });
  });

  group('SceneDto', () {
    test('actions 內含 payload 並能還原', () {
      final dto = SceneDto(
        id: 'scene-1',
        name: '晨間場景',
        description: '自動開燈',
        actions: const [
          SceneActionDto(
            deviceId: 'light-1',
            command: 'toggle',
            payload: {'brightness': 80},
            order: 0,
            delayMs: 100,
          ),
        ],
      );

      final json = dto.toJson();
      final restored = SceneDto.fromJson(json);

      expect(restored, dto);
      expect(json['actions'][0]['device_id'], 'light-1');
    });
  });

  group('AutomationDto', () {
    test('包含 triggers/conditions/actions 的序列化', () {
      final dto = AutomationDto(
        id: 'auto-1',
        name: '晨間自動化',
        enabled: true,
        timezone: 'Asia/Taipei',
        triggers: const [
          TriggerDto(
            type: 'time',
            timeOfDay: '07:00',
            weekdays: [1, 2, 3, 4, 5],
          ),
        ],
        conditions: const [ConditionDto(key: 'weather', expected: 'sunny')],
        actions: const [
          SceneActionDto(
            deviceId: 'light-1',
            command: 'toggle',
            payload: {},
            order: 0,
            delayMs: 0,
          ),
        ],
      );

      final json = dto.toJson();
      final restored = AutomationDto.fromJson(json);

      expect(restored, dto);
      expect(json['triggers'][0]['time_of_day'], '07:00');
      expect(json['conditions'][0]['key'], 'weather');
      expect(json['actions'][0]['device_id'], 'light-1');
    });
  });

  group('DeviceDto', () {
    test('toJson/fromJson round trip 並保留可選欄位', () {
      const dto = DeviceDto(
        id: 'device-1',
        name: '燈泡',
        type: 'light',
        roomId: 'room-1',
        isOn: true,
        properties: {'brightness': 80},
        connectionStatus: 'online',
        batteryLevel: 90,
        lastSeen: '2024-01-01T00:00:00Z',
      );

      final json = dto.toJson();
      final restored = DeviceDto.fromJson(json);

      expect(restored, dto);
      expect(json['room_id'], 'room-1');
      expect(json['last_seen'], '2024-01-01T00:00:00Z');
    });

    test('fromMqtt 會套用預設值並使用 topic 提取 ID', () {
      final message = MqttMessage(
        topic: 'devices/device-99/status',
        payload: '{"status":"offline","properties":{"temp":25}}',
      );

      final dto = DeviceDto.fromMqtt(message);
      expect(dto.id, 'device-99');
      expect(dto.type, 'unknown');
      expect(dto.isOn, isFalse);
      expect(dto.connectionStatus, 'offline');
      expect(dto.batteryLevel, 100);
      expect(dto.properties['temp'], 25);
    });
  });

  group('RoomDto/SceneDto equality', () {
    test('RoomDto equality 與雜湊', () {
      const a = RoomDto(
        id: 'room-1',
        name: '客廳',
        deviceIds: ['d1', 'd2'],
        favorite: true,
        iconKey: null,
        activeCount: 1,
        offlineCount: 0,
      );
      const b = RoomDto(
        id: 'room-1',
        name: '客廳',
        deviceIds: ['d1', 'd2'],
        favorite: true,
        iconKey: null,
        activeCount: 1,
        offlineCount: 0,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('SceneActionDto map 相等判斷', () {
      const a = SceneActionDto(
        deviceId: 'd1',
        command: 'toggle',
        payload: {'brightness': 50},
        order: 1,
        delayMs: 100,
      );
      const b = SceneActionDto(
        deviceId: 'd1',
        command: 'toggle',
        payload: {'brightness': 50},
        order: 1,
        delayMs: 100,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.toJson()['payload'], {'brightness': 50});
    });
  });
}
