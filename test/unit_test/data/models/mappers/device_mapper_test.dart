/// DeviceMapper 轉換測試
///
/// 確認 DeviceDto/Device 與連線狀態、類型轉換的行為，並涵蓋 validation 與 round-trip。
///
/// ## 測試涵蓋範圍
/// - toDomain 正常回傳 Device、roomId/lastSeen 為 nullable、未知 type/status 對應驗證
/// - toDomain 支援所有 enum 類型與 connectionStatus
/// - fromDomain 將 domain 轉回 DTO 並保持 ISO 字串與 string 狀態
/// - toDomain/fromDomain 維持 connectionStatus、batteryLevel 與 properties
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/models/dto/device_dto.dart';
import 'package:home_flow/data/models/mappers/device_mapper.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';

void main() {
  group('DeviceMapper', () {
    group('toDomain', () {
      test('應該正確將 DeviceDto 轉換為 Device', () {
        // Arrange
        const dto = DeviceDto(
          id: 'device-1',
          name: '客廳燈光',
          type: 'light',
          roomId: 'room-1',
          isOn: true,
          properties: {'brightness': 80},
          connectionStatus: 'online',
          batteryLevel: 100,
          lastSeen: '2024-01-15T10:30:00.000Z',
        );

        // Act
        final device = DeviceMapper.toDomain(dto);

        // Assert
        expect(device.id, 'device-1');
        expect(device.name, '客廳燈光');
        expect(device.type, DeviceType.light);
        expect(device.roomId, 'room-1');
        expect(device.isOn, true);
        expect(device.properties['brightness'], 80);
        expect(device.connectionStatus, ConnectionStatus.online);
        expect(device.batteryLevel, 100);
        expect(device.lastSeen, isNotNull);
        expect(device.lastSeen!.year, 2024);
      });

      test('應該處理 null 的 roomId 和 lastSeen', () {
        // Arrange
        const dto = DeviceDto(
          id: 'device-2',
          name: '溫度感測器',
          type: 'sensor',
          roomId: null,
          isOn: false,
          properties: {},
          connectionStatus: 'offline',
          batteryLevel: 50,
          lastSeen: null,
        );

        // Act
        final device = DeviceMapper.toDomain(dto);

        // Assert
        expect(device.roomId, isNull);
        expect(device.lastSeen, isNull);
        expect(device.type, DeviceType.sensor);
        expect(device.connectionStatus, ConnectionStatus.offline);
      });

      test('應該拋出 ValidationException 當設備類型未知', () {
        // Arrange
        const dto = DeviceDto(
          id: 'device-3',
          name: '未知設備',
          type: 'unknown_type',
          isOn: false,
          properties: {},
          connectionStatus: 'online',
          batteryLevel: 100,
        );

        // Act & Assert
        expect(
          () => DeviceMapper.toDomain(dto),
          throwsA(isA<ValidationException>()),
        );
      });

      test('應該正確轉換所有設備類型', () {
        // Arrange
        final deviceTypes = [
          ('light', DeviceType.light),
          ('thermostat', DeviceType.thermostat),
          ('sensor', DeviceType.sensor),
          ('camera', DeviceType.camera),
          ('plug', DeviceType.plug),
        ];

        for (final (typeString, expectedType) in deviceTypes) {
          final dto = DeviceDto(
            id: 'device-$typeString',
            name: '測試設備',
            type: typeString,
            isOn: false,
            properties: {},
            connectionStatus: 'online',
            batteryLevel: 100,
          );

          // Act
          final device = DeviceMapper.toDomain(dto);

          // Assert
          expect(
            device.type,
            expectedType,
            reason: '類型 $typeString 應該轉換為 $expectedType',
          );
        }
      });

      test('應該正確轉換所有連線狀態', () {
        // Arrange
        final connectionStatuses = [
          ('online', ConnectionStatus.online),
          ('offline', ConnectionStatus.offline),
          ('error', ConnectionStatus.error),
        ];

        for (final (statusString, expectedStatus) in connectionStatuses) {
          final dto = DeviceDto(
            id: 'device-$statusString',
            name: '測試設備',
            type: 'light',
            isOn: false,
            properties: {},
            connectionStatus: statusString,
            batteryLevel: 100,
          );

          // Act
          final device = DeviceMapper.toDomain(dto);

          // Assert
          expect(
            device.connectionStatus,
            expectedStatus,
            reason: '狀態 $statusString 應該轉換為 $expectedStatus',
          );
        }
      });

      test('應該預設為 offline 當連線狀態未知', () {
        // Arrange
        const dto = DeviceDto(
          id: 'device-unknown',
          name: '測試設備',
          type: 'light',
          isOn: false,
          properties: {},
          connectionStatus: 'unknown_status',
          batteryLevel: 100,
        );

        // Act
        final device = DeviceMapper.toDomain(dto);

        // Assert
        expect(device.connectionStatus, ConnectionStatus.offline);
      });
    });

    group('fromDomain', () {
      test('應該正確將 Device 轉換為 DeviceDto', () {
        // Arrange
        final device = Device(
          id: 'device-2',
          name: '溫度感測器',
          type: DeviceType.sensor,
          roomId: null,
          isOn: false,
          properties: const {},
          connectionStatus: ConnectionStatus.offline,
          batteryLevel: 50,
          lastSeen: null,
        );

        // Act
        final dto = DeviceMapper.fromDomain(device);

        // Assert
        expect(dto.roomId, isNull);
        expect(dto.lastSeen, isNull);
        expect(dto.type, 'sensor');
        expect(dto.connectionStatus, 'offline');
      });
    });

    group('批量轉換', () {
      test('toDomainList 應該正確轉換 DTO 列表', () {
        // Arrange
        final dtos = [
          const DeviceDto(
            id: 'device-1',
            name: '設備1',
            type: 'light',
            isOn: true,
            properties: {},
            connectionStatus: 'online',
            batteryLevel: 100,
          ),
          const DeviceDto(
            id: 'device-2',
            name: '設備2',
            type: 'sensor',
            isOn: false,
            properties: {},
            connectionStatus: 'offline',
            batteryLevel: 50,
          ),
        ];

        // Act
        final devices = DeviceMapper.toDomainList(dtos);

        // Assert
        expect(devices, hasLength(2));
        expect(devices[0].id, 'device-1');
        expect(devices[0].type, DeviceType.light);
        expect(devices[1].id, 'device-2');
        expect(devices[1].type, DeviceType.sensor);
      });

      test('fromDomainList 應該正確轉換 Domain Model 列表', () {
        // Arrange
        final devices = [
          Device(
            id: 'device-1',
            name: '設備1',
            type: DeviceType.light,
            isOn: true,
            properties: const {},
            connectionStatus: ConnectionStatus.online,
            batteryLevel: 100,
          ),
          Device(
            id: 'device-2',
            name: '設備2',
            type: DeviceType.sensor,
            isOn: false,
            properties: const {},
            connectionStatus: ConnectionStatus.offline,
            batteryLevel: 50,
          ),
        ];

        // Act
        final dtos = DeviceMapper.fromDomainList(devices);

        // Assert
        expect(dtos, hasLength(2));
        expect(dtos[0].id, 'device-1');
        expect(dtos[0].type, 'light');
        expect(dtos[1].id, 'device-2');
        expect(dtos[1].type, 'sensor');
      });

      test('應該處理空列表', () {
        // Act
        final emptyDomainList = DeviceMapper.toDomainList([]);
        final emptyDtoList = DeviceMapper.fromDomainList([]);

        // Assert
        expect(emptyDomainList, isEmpty);
        expect(emptyDtoList, isEmpty);
      });
    });

    group('雙向轉換一致性', () {
      test('Domain → DTO → Domain 應該保持一致', () {
        // Arrange
        final originalDevice = Device(
          id: 'device-1',
          name: '客廳燈光',
          type: DeviceType.light,
          roomId: 'room-1',
          isOn: true,
          properties: const {'brightness': 80, 'color': 'warm'},
          connectionStatus: ConnectionStatus.online,
          batteryLevel: 100,
          lastSeen: DateTime(2024, 1, 15, 10, 30),
        );

        // Act
        final dto = DeviceMapper.fromDomain(originalDevice);
        final convertedDevice = DeviceMapper.toDomain(dto);

        // Assert
        expect(convertedDevice.id, originalDevice.id);
        expect(convertedDevice.name, originalDevice.name);
        expect(convertedDevice.type, originalDevice.type);
        expect(convertedDevice.roomId, originalDevice.roomId);
        expect(convertedDevice.isOn, originalDevice.isOn);
        expect(convertedDevice.properties, originalDevice.properties);
        expect(
          convertedDevice.connectionStatus,
          originalDevice.connectionStatus,
        );
        expect(convertedDevice.batteryLevel, originalDevice.batteryLevel);
        expect(convertedDevice.lastSeen?.year, originalDevice.lastSeen?.year);
        expect(convertedDevice.lastSeen?.month, originalDevice.lastSeen?.month);
        expect(convertedDevice.lastSeen?.day, originalDevice.lastSeen?.day);
      });
    });
  });
}
