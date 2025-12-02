/// Device 模型測試
///
/// 驗證 Device 模型的業務邏輯、屬性驗證與 immutability。
///
/// ## 測試涵蓋範圍
/// - toggle 方法回傳新實例並翻轉 isOn
/// - 屬性驗證 (brightness 0-100, temperature 10-35, batteryLevel 0-100)
/// - updateProperty 與 mergeTelemetry 更新 properties 與 lastSeen
/// - equality/hashCode 比較所有欄位與 properties 內容
/// - toString 包含關鍵欄位資訊
/// - immutability: 更新操作不改變原實例
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';

void main() {
  group('Device', () {
    test('toggle 應回傳新實例且翻轉 isOn', () {
      final device = Device(id: 'd1', name: 'Lamp', type: DeviceType.light);

      final toggled = device.toggle();

      expect(identical(device, toggled), isFalse);
      expect(toggled.isOn, isTrue);
      expect(device.isOn, isFalse);
    });

    test('亮度超過 100 應丟 ValidationException', () {
      expect(
        () => Device(
          id: 'd1',
          name: 'Lamp',
          type: DeviceType.light,
          properties: const {'brightness': 120},
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('溫度超出範圍或電量越界應丟 ValidationException', () {
      expect(
        () => Device(
          id: 'd1',
          name: 'Thermostat',
          type: DeviceType.sensor,
          properties: const {'temperature': 5},
        ),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => Device(
          id: 'd1',
          name: 'Thermostat',
          type: DeviceType.sensor,
          batteryLevel: -1,
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('updateProperty 與 mergeTelemetry 應驗證並更新 lastSeen', () {
      final device = Device(
        id: 'd1',
        name: 'Thermostat',
        type: DeviceType.sensor,
        properties: const {'temperature': 20},
      );

      final updated = device.updateProperty('temperature', 25);
      expect(updated.properties['temperature'], 25);

      expect(
        () => device.updateProperty('temperature', 40),
        throwsA(isA<ValidationException>()),
      );

      final merged = device.mergeTelemetry(const {'humidity': 60});
      expect(merged.properties['humidity'], 60);
      expect(merged.lastSeen, isNotNull);
      // 原本實例不應被改動。
      expect(device.properties.containsKey('humidity'), isFalse);
      expect(device.lastSeen, isNull);
    });

    test('Device equality 應比較所有欄位與 properties 內容', () {
      final now = DateTime(2024, 1, 1);
      final a = Device(
        id: 'd1',
        name: 'Lamp',
        type: DeviceType.light,
        isOn: true,
        properties: const {'brightness': 50},
        lastSeen: now,
      );
      final b = Device(
        id: 'd1',
        name: 'Lamp',
        type: DeviceType.light,
        isOn: true,
        properties: const {'brightness': 50},
        lastSeen: now,
      );
      final c = a.copyWith(properties: const {'brightness': 60});
      final d = Device(
        id: 'd1',
        name: 'Lamp',
        type: DeviceType.light,
        isOn: true,
        properties: const {'brightness': 50, 'extra': 1},
        lastSeen: now,
      );

      expect(a == b, isTrue);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse, reason: '不同亮度');
      expect(a == d, isFalse, reason: 'properties 長度不同');
    });

    test('_mapsEqual 應辨識鍵值不同的情況', () {
      final device = Device(
        id: 'd1',
        name: 'Lamp',
        type: DeviceType.light,
        properties: const {'brightness': 10},
      );
      // 透過 == 觸發 _mapsEqual 比較值差異。
      final other = device.copyWith(properties: const {'brightness': 11});

      expect(device == other, isFalse);
    });

    test('toString 應包含關鍵欄位資訊', () {
      final device = Device(
        id: 'd1',
        name: 'Lamp',
        type: DeviceType.light,
        isOn: true,
        connectionStatus: ConnectionStatus.online,
      );

      final text = device.toString();

      expect(text, contains('d1'));
      expect(text, contains('Lamp'));
      expect(text, contains('online'));
    });

    test('mergeTelemetry 不應改變原實例', () {
      final original = Device(
        id: 'd1',
        name: 'Lamp',
        type: DeviceType.light,
        properties: {'brightness': 10},
      );

      final merged = original.mergeTelemetry(const {'temperature': 22});

      expect(original.properties.containsKey('temperature'), isFalse);
      expect(merged.properties['temperature'], 22);
    });
  });
}
