/// API 端點常數與路徑函數測試
///
/// 驗證 Base URL、API 版本與設備/房間/場景/自動化/通知路徑生成邏輯
///
/// ## 測試涵蓋範圍
/// - Base URL、apiVersion 與 fullBaseUrl 的來源
/// - 設備、房間、場景、自動化的動態路徑組合
/// - 通知相關路徑與通用路徑片段
/// - 空字串輸入需拋出 ArgumentError
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/constants/api_endpoints.dart';
import 'package:home_flow/config/constants/environment_config.dart';

void main() {
  group('Base URL 與版本', () {
    test('Base URL 與完整路徑定義正確', () {
      expect(apiBaseUrlDev, 'https://dev-api.homeflow.app');
      expect(apiBaseUrlStaging, 'https://staging-api.homeflow.app');
      expect(apiBaseUrlProd, 'https://api.homeflow.app');
      expect(baseUrl, apiBaseUrlDev);
      expect(apiVersion, '/api/v1');
      expect(fullBaseUrl, '$apiBaseUrlDev$apiVersion');
    });
  });

  group('設備相關路徑', () {
    test('動態路徑生成正確', () {
      expect(deviceDetailPath('dev-1'), '/devices/dev-1');
      expect(deviceControlPath('dev-1'), '/devices/dev-1/control');
      expect(deviceStatusPath('dev-1'), '/devices/dev-1/status');
      expect(deviceHistoryPath('dev-1'), '/devices/dev-1/history');
      expect(deleteDevicePath('dev-1'), '/devices/dev-1');
      expect(updateDevicePath('dev-1'), '/devices/dev-1');
    });

    test('空字串應拋出 ArgumentError', () {
      expect(() => deviceDetailPath(''), throwsArgumentError);
      expect(() => deviceControlPath(''), throwsArgumentError);
      expect(() => deviceStatusPath(''), throwsArgumentError);
      expect(() => deviceHistoryPath(''), throwsArgumentError);
      expect(() => deleteDevicePath(''), throwsArgumentError);
      expect(() => updateDevicePath(''), throwsArgumentError);
    });
  });

  group('房間相關路徑', () {
    test('動態路徑生成正確', () {
      expect(roomDetailPath('room-1'), '/rooms/room-1');
      expect(roomDevicesPath('room-1'), '/rooms/room-1/devices');
      expect(deleteRoomPath('room-1'), '/rooms/room-1');
      expect(updateRoomPath('room-1'), '/rooms/room-1');
    });

    test('空字串應拋出 ArgumentError', () {
      expect(() => roomDetailPath(''), throwsArgumentError);
      expect(() => roomDevicesPath(''), throwsArgumentError);
      expect(() => deleteRoomPath(''), throwsArgumentError);
      expect(() => updateRoomPath(''), throwsArgumentError);
    });
  });

  group('場景與自動化路徑', () {
    test('場景路徑生成正確', () {
      expect(sceneDetailPath('scene-1'), '/scenes/scene-1');
      expect(executeScenePath('scene-1'), '/scenes/scene-1/execute');
      expect(deleteScenePath('scene-1'), '/scenes/scene-1');
      expect(updateScenePath('scene-1'), '/scenes/scene-1');
    });

    test('場景空字串應拋出 ArgumentError', () {
      expect(() => sceneDetailPath(''), throwsArgumentError);
      expect(() => executeScenePath(''), throwsArgumentError);
      expect(() => deleteScenePath(''), throwsArgumentError);
      expect(() => updateScenePath(''), throwsArgumentError);
    });

    test('自動化路徑生成正確', () {
      expect(automationDetailPath('auto-1'), '/automations/auto-1');
      expect(toggleAutomationPath('auto-1'), '/automations/auto-1/toggle');
      expect(deleteAutomationPath('auto-1'), '/automations/auto-1');
      expect(updateAutomationPath('auto-1'), '/automations/auto-1');
    });

    test('自動化空字串應拋出 ArgumentError', () {
      expect(() => automationDetailPath(''), throwsArgumentError);
      expect(() => toggleAutomationPath(''), throwsArgumentError);
      expect(() => deleteAutomationPath(''), throwsArgumentError);
      expect(() => updateAutomationPath(''), throwsArgumentError);
    });
  });

  group('通知路徑', () {
    test('通知路徑生成與驗證', () {
      expect(markNotificationReadPath('note-1'), '/notifications/note-1/read');
      expect(deleteNotificationPath('note-1'), '/notifications/note-1');
    });

    test('通知空字串應拋出 ArgumentError', () {
      expect(() => markNotificationReadPath(''), throwsArgumentError);
      expect(() => deleteNotificationPath(''), throwsArgumentError);
    });
  });
}
