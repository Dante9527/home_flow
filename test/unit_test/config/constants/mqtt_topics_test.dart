/// MQTT 主題常數與主題函數測試
///
/// 驗證 mqtt_topics.dart 的 broker 參數、QoS 與各類主題路徑生成
///
/// ## 測試涵蓋範圍
/// - Broker 網域與各種連線埠設定
/// - QoS 列舉與預設等級
/// - 設備主題與動態路徑生成
/// - 房間/場景、自動化與使用者主題格式
/// - 系統 heartbeat 與 Will 主題定義
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/constants/environment_config.dart';
import 'package:home_flow/config/constants/mqtt_topics.dart';

void main() {
  group('Broker 與連線設定', () {
    test('Broker 地址與埠號符合定義', () {
      expect(mqttBrokerDev, 'mqtt.dev.homeflow.app');
      expect(mqttBrokerStaging, 'mqtt.staging.homeflow.app');
      expect(mqttBrokerProd, 'mqtt.homeflow.app');
      expect(broker, mqttBrokerDev);
      expect(port, 1883);
      expect(wsPort, 9001);
      expect(securePort, 8883);
    });
  });

  group('QoS 等級', () {
    test('QoS 數值符合標準', () {
      expect(qosAtMostOnce, 0);
      expect(qosAtLeastOnce, 1);
      expect(qosExactlyOnce, 2);
    });
  });

  group('設備主題', () {
    test('通配主題定義正確', () {
      expect(deviceStatus, 'devices/+/status');
      expect(deviceTelemetry, 'devices/+/telemetry');
      expect(deviceConnection, 'devices/+/connection');
      expect(deviceError, 'devices/+/error');
    });

    test('動態主題生成與空值驗證', () {
      expect(deviceCommandTopic('dev-1'), 'devices/dev-1/command');
      expect(deviceConfigTopic('dev-1'), 'devices/dev-1/config');
      expect(deviceFirmwareUpdateTopic('dev-1'), 'devices/dev-1/firmware');
      expect(deviceStatusTopic('dev-1'), 'devices/dev-1/status');

      expect(() => deviceCommandTopic(''), throwsArgumentError);
      expect(() => deviceConfigTopic(''), throwsArgumentError);
      expect(() => deviceFirmwareUpdateTopic(''), throwsArgumentError);
      expect(() => deviceStatusTopic(''), throwsArgumentError);
    });
  });

  group('房間與場景主題', () {
    test('房間主題定義與生成正確', () {
      expect(roomTelemetry, 'rooms/+/telemetry');
      expect(roomStatus, 'rooms/+/status');
      expect(roomControlTopic('room-1'), 'rooms/room-1/control');
      expect(roomTelemetryTopic('room-1'), 'rooms/room-1/telemetry');
      expect(() => roomControlTopic(''), throwsArgumentError);
      expect(() => roomTelemetryTopic(''), throwsArgumentError);
    });

    test('場景主題定義與生成正確', () {
      expect(sceneStatus, 'scenes/+/status');
      expect(sceneExecuteTopic('scene-1'), 'scenes/scene-1/execute');
      expect(() => sceneExecuteTopic(''), throwsArgumentError);
    });
  });

  group('自動化與使用者主題', () {
    test('自動化主題定義與生成正確', () {
      expect(automationEvents, 'automation/events');
      expect(automationTrigger, 'automation/+/trigger');
      expect(automationStatus, 'automation/+/status');
      expect(automationControlTopic('auto-1'), 'automation/auto-1/control');
      expect(() => automationControlTopic(''), throwsArgumentError);
    });

    test('使用者主題生成與驗證', () {
      expect(userNotificationsTopic('user-1'), 'notifications/user-1');
      expect(userStatusTopic('user-1'), 'users/user-1/status');
      expect(userCommandTopic('user-1'), 'users/user-1/command');
      expect(() => userNotificationsTopic(''), throwsArgumentError);
      expect(() => userStatusTopic(''), throwsArgumentError);
      expect(() => userCommandTopic(''), throwsArgumentError);
    });
  });

  group('系統與 Will 主題', () {
    test('系統主題定義正確', () {
      expect(systemHealth, 'system/health');
      expect(systemAlerts, 'system/alerts');
      expect(systemLogsTopic, 'system/logs');
      expect(systemBroadcast, 'system/broadcast');
      expect(globalNotifications, 'notifications/global');
    });

    test('Will 主題生成與驗證', () {
      expect(willTopic, 'clients/will');
      expect(clientWillTopic('client-1'), 'clients/will/client-1');
      expect(() => clientWillTopic(''), throwsArgumentError);
    });
  });
}
