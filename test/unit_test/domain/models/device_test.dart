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

    test('updateProperty 亮度超過 100 應丟 ValidationException', () {
      final device = Device(id: 'd1', name: 'Lamp', type: DeviceType.light);

      expect(
        () => device.updateProperty('brightness', 120),
        throwsA(isA<ValidationException>()),
      );
    });

    test('溫度超出範圍應丟 ValidationException', () {
      final device = Device(
        id: 'd1',
        name: 'Thermostat',
        type: DeviceType.sensor,
      );

      // 測試溫度低於最小值 (< 10)
      expect(
        () => device.updateProperty('temperature', 5),
        throwsA(isA<ValidationException>()),
      );

      // 測試溫度高於最大值 (> 35)
      expect(
        () => device.updateProperty('temperature', 40),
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

    // ============================================
    // 補充測試：邊界值與特殊情況
    // ============================================

    test('亮度為 0 和 100 應該有效（邊界值）', () {
      // 測試最小邊界值 0
      final device0 = Device(
        id: 'd1',
        name: 'Lamp',
        type: DeviceType.light,
        properties: const {'brightness': 0},
      );
      expect(device0.properties['brightness'], 0);

      // 測試最大邊界值 100
      final device100 = Device(
        id: 'd2',
        name: 'Lamp',
        type: DeviceType.light,
        properties: const {'brightness': 100},
      );
      expect(device100.properties['brightness'], 100);

      // 使用 updateProperty 更新到邊界值
      final updated = device0.updateProperty('brightness', 100);
      expect(updated.properties['brightness'], 100);
    });

    test('溫度為 10 和 35 度應該有效（邊界值）', () {
      // 測試最小邊界值 10 度
      final device10 = Device(
        id: 'd1',
        name: 'Sensor',
        type: DeviceType.sensor,
        properties: const {'temperature': 10},
      );
      expect(device10.properties['temperature'], 10);

      // 測試最大邊界值 35 度
      final device35 = Device(
        id: 'd2',
        name: 'Sensor',
        type: DeviceType.sensor,
        properties: const {'temperature': 35},
      );
      expect(device35.properties['temperature'], 35);

      // 使用 updateProperty 更新到邊界值
      final updated = device10.updateProperty('temperature', 35);
      expect(updated.properties['temperature'], 35);
    });

    test('mergeTelemetry 應保留未更新的屬性', () {
      final device = Device(
        id: 'd1',
        name: 'Sensor',
        type: DeviceType.sensor,
        properties: const {'temperature': 20, 'humidity': 50, 'pressure': 1013},
      );

      // 只更新溫度，其他屬性應該保留
      final merged = device.mergeTelemetry(const {'temperature': 25});

      expect(merged.properties['temperature'], 25, reason: '溫度應更新');
      expect(merged.properties['humidity'], 50, reason: '濕度應保留');
      expect(merged.properties['pressure'], 1013, reason: '氣壓應保留');
      expect(merged.properties.length, 3, reason: '屬性數量應一致');
    });

    test('多重屬性更新驗證（部分無效應拋出異常）', () {
      final device = Device(id: 'd1', name: 'Light', type: DeviceType.light);

      // 嘗試同時設定有效和無效的亮度值，應拋出 ValidationException
      expect(
        () => device.mergeTelemetry(const {
          'brightness': 150, // 無效（> 100）
          'temperature': 25, // 有效
        }),
        throwsA(isA<ValidationException>()),
        reason: '包含無效亮度值應拋出異常',
      );

      // 驗證全部有效的多重屬性更新
      final valid = device.mergeTelemetry(const {
        'brightness': 80,
        'temperature': 22,
      });
      expect(valid.properties['brightness'], 80);
      expect(valid.properties['temperature'], 22);
    });

    test('ConnectionStatus 所有值都應該可設定', () {
      // 測試所有 ConnectionStatus 枚舉值
      for (final status in ConnectionStatus.values) {
        final device = Device(
          id: 'd${status.index}',
          name: 'Device ${status.name}',
          type: DeviceType.light,
          connectionStatus: status,
        );

        expect(
          device.connectionStatus,
          status,
          reason: '應能設定 ${status.name} 狀態',
        );
      }

      // 驗證三種主要狀態
      final online = Device(
        id: 'd1',
        name: 'Online Device',
        type: DeviceType.light,
        connectionStatus: ConnectionStatus.online,
      );
      expect(online.connectionStatus, ConnectionStatus.online);

      final offline = Device(
        id: 'd2',
        name: 'Offline Device',
        type: DeviceType.light,
        connectionStatus: ConnectionStatus.offline,
      );
      expect(offline.connectionStatus, ConnectionStatus.offline);

      final error = Device(
        id: 'd3',
        name: 'Error Device',
        type: DeviceType.light,
        connectionStatus: ConnectionStatus.error,
      );
      expect(error.connectionStatus, ConnectionStatus.error);
    });
  });
}
