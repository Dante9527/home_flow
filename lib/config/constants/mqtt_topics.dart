/// MQTT 主題配置
///
/// 定義所有 MQTT 主題常數和主題處理工具函數。
///
/// MQTT 支援兩種通配符:
/// - `+` 匹配單層主題 (例如: `devices/+/status` 匹配 `devices/light-001/status`)
/// - `#` 匹配多層主題 (例如: `devices/#` 匹配 `devices/light-001/status`)
library;

// ============================================
// Broker 配置
// ============================================

/// MQTT Broker 地址 (開發環境)
const String brokerDev = 'mqtt.dev.homeflow.app';

/// MQTT Broker 地址 (測試環境)
const String brokerStaging = 'mqtt.staging.homeflow.app';

/// MQTT Broker 地址 (生產環境)
const String brokerProd = 'mqtt.homeflow.app';

/// 當前使用的 Broker 地址
///
/// 可根據環境變數或構建配置切換。
const String broker = brokerDev;

/// MQTT 標準埠號
const int port = 1883;

/// MQTT over WebSocket 埠號
const int wsPort = 9001;

/// MQTT over SSL/TLS 埠號
const int securePort = 8883;

// ============================================
// QoS 等級
// ============================================

/// QoS 0 - 最多一次 (At most once)
///
/// 訊息傳遞不保證,可能會遺失。
const int qosAtMostOnce = 0;

/// QoS 1 - 至少一次 (At least once)
///
/// 訊息至少會傳遞一次,但可能重複。
const int qosAtLeastOnce = 1;

/// QoS 2 - 恰好一次 (Exactly once)
///
/// 訊息恰好傳遞一次,不會遺失或重複。
const int qosExactlyOnce = 2;

// ============================================
// 設備相關主題
// ============================================

/// 設備狀態主題模式 (訂閱)
///
/// 格式: `devices/+/status`
/// 範例: `devices/light-001/status`
const String deviceStatus = 'devices/+/status';

/// 設備遙測主題模式 (訂閱)
///
/// 格式: `devices/+/telemetry`
/// 範例: `devices/sensor-001/telemetry`
const String deviceTelemetry = 'devices/+/telemetry';

/// 設備連線狀態主題模式 (訂閱)
///
/// 格式: `devices/+/connection`
/// 範例: `devices/light-001/connection`
const String deviceConnection = 'devices/+/connection';

/// 設備錯誤主題模式 (訂閱)
///
/// 格式: `devices/+/error`
/// 範例: `devices/light-001/error`
const String deviceError = 'devices/+/error';

/// 構建設備命令主題 (發布)
///
/// 參數:
/// - [deviceId] 設備 ID,不可為空
///
/// 返回格式為 `devices/{deviceId}/command` 的主題。
///
/// 拋出:
/// - [ArgumentError] 如果 deviceId 為空字串
///
/// 範例:
/// ```dart
/// final topic = deviceCommandTopic('light-001');
/// // 'devices/light-001/command'
/// ```
String deviceCommandTopic(String deviceId) {
  if (deviceId.isEmpty) {
    throw ArgumentError('deviceId cannot be empty');
  }

  return 'devices/$deviceId/command';
}

/// 構建設備配置主題 (發布)
///
/// 參數:
/// - [deviceId] 設備 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 deviceId 為空字串
String deviceConfigTopic(String deviceId) {
  if (deviceId.isEmpty) {
    throw ArgumentError('deviceId cannot be empty');
  }

  return 'devices/$deviceId/config';
}

/// 構建設備韌體更新主題 (發布)
///
/// 參數:
/// - [deviceId] 設備 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 deviceId 為空字串
String deviceFirmwareUpdateTopic(String deviceId) {
  if (deviceId.isEmpty) {
    throw ArgumentError('deviceId cannot be empty');
  }

  return 'devices/$deviceId/firmware';
}

/// 構建設備狀態主題 (發布)
///
/// 參數:
/// - [deviceId] 設備 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 deviceId 為空字串
String deviceStatusTopic(String deviceId) {
  if (deviceId.isEmpty) {
    throw ArgumentError('deviceId cannot be empty');
  }

  return 'devices/$deviceId/status';
}

// ============================================
// 房間相關主題
// ============================================

/// 房間遙測主題模式 (訂閱)
///
/// 格式: `rooms/+/telemetry`
/// 範例: `rooms/living-room/telemetry`
const String roomTelemetry = 'rooms/+/telemetry';

/// 房間狀態主題模式 (訂閱)
///
/// 格式: `rooms/+/status`
/// 範例: `rooms/bedroom/status`
const String roomStatus = 'rooms/+/status';

/// 構建房間控制主題 (發布)
///
/// 參數:
/// - [roomId] 房間 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 roomId 為空字串
String roomControlTopic(String roomId) {
  if (roomId.isEmpty) {
    throw ArgumentError('roomId cannot be empty');
  }

  return 'rooms/$roomId/control';
}

/// 構建房間遙測主題 (發布)
///
/// 參數:
/// - [roomId] 房間 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 roomId 為空字串
String roomTelemetryTopic(String roomId) {
  if (roomId.isEmpty) {
    throw ArgumentError('roomId cannot be empty');
  }

  return 'rooms/$roomId/telemetry';
}

// ============================================
// 場景相關主題
// ============================================

/// 場景狀態主題模式 (訂閱)
///
/// 格式: `scenes/+/status`
/// 範例: `scenes/movie-mode/status`
const String sceneStatus = 'scenes/+/status';

/// 構建場景執行主題 (發布)
///
/// 參數:
/// - [sceneId] 場景 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 sceneId 為空字串
String sceneExecuteTopic(String sceneId) {
  if (sceneId.isEmpty) {
    throw ArgumentError('sceneId cannot be empty');
  }

  return 'scenes/$sceneId/execute';
}

// ============================================
// 自動化相關主題
// ============================================

/// 自動化事件主題 (訂閱)
const String automationEvents = 'automation/events';

/// 自動化觸發主題模式 (訂閱)
///
/// 格式: `automation/+/trigger`
/// 範例: `automation/morning-routine/trigger`
const String automationTrigger = 'automation/+/trigger';

/// 自動化狀態主題模式 (訂閱)
///
/// 格式: `automation/+/status`
/// 範例: `automation/morning-routine/status`
const String automationStatus = 'automation/+/status';

/// 構建自動化控制主題 (發布)
///
/// 參數:
/// - [automationId] 自動化規則 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 automationId 為空字串
String automationControlTopic(String automationId) {
  if (automationId.isEmpty) {
    throw ArgumentError('automationId cannot be empty');
  }

  return 'automation/$automationId/control';
}

// ============================================
// 系統相關主題
// ============================================

/// 系統健康狀態主題 (訂閱)
const String systemHealth = 'system/health';

/// 系統警告主題 (訂閱)
const String systemAlerts = 'system/alerts';

/// 系統日誌主題 (訂閱)
const String systemLogs = 'system/logs';

/// 系統廣播主題 (訂閱)
const String systemBroadcast = 'system/broadcast';

// ============================================
// 通知相關主題
// ============================================

/// 全域通知主題 (訂閱)
const String globalNotifications = 'notifications/global';

/// 構建使用者通知主題 (訂閱)
///
/// 參數:
/// - [userId] 用戶 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 userId 為空字串
String userNotificationsTopic(String userId) {
  if (userId.isEmpty) {
    throw ArgumentError('userId cannot be empty');
  }

  return 'notifications/$userId';
}

// ============================================
// 使用者相關主題
// ============================================

/// 構建使用者狀態主題 (訂閱)
///
/// 參數:
/// - [userId] 使用者 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 userId 為空字串
String userStatusTopic(String userId) {
  if (userId.isEmpty) {
    throw ArgumentError('userId cannot be empty');
  }

  return 'users/$userId/status';
}

/// 構建使用者命令主題 (發布)
///
/// 參數:
/// - [userId] 使用者 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 userId 為空字串
String userCommandTopic(String userId) {
  if (userId.isEmpty) {
    throw ArgumentError('userId cannot be empty');
  }

  return 'users/$userId/command';
}

// ============================================
// Will 主題 (遺言訊息)
// ============================================

/// Will 主題前綴
const String willTopic = 'clients/will';

/// 構建客戶端遺言主題
///
/// 參數:
/// - [clientId] 客戶端 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 clientId 為空字串
String clientWillTopic(String clientId) {
  if (clientId.isEmpty) {
    throw ArgumentError('clientId cannot be empty');
  }

  return 'clients/will/$clientId';
}
