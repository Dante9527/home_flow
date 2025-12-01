/// API 端點配置
///
/// 定義所有 REST API 端點常數和 URL 構建工具函數。
///
library;

// ============================================
// Base URL
// ============================================

/// API Base URL (開發環境)
const String baseUrlDev = 'https://dev-api.homeflow.app';

/// API Base URL (測試環境)
const String baseUrlStaging = 'https://staging-api.homeflow.app';

/// API Base URL (生產環境)
const String baseUrlProd = 'https://api.homeflow.app';

/// 當前使用的 Base URL
///
/// 可根據環境變數或構建配置切換。
/// 預設使用開發環境 [baseUrlDev]。
const String baseUrl = baseUrlDev;

/// WebSocket Base URL
const String wsBaseUrl = 'wss://ws.homeflow.app';

// ============================================
// API 版本
// ============================================

/// API 版本前綴
const String apiVersion = '/api/v1';

/// 完整 API Base URL (包含版本)
///
/// 組合 [baseUrl] 和 [apiVersion],例如:
/// `https://dev-api.homeflow.app/api/v1`
String get fullBaseUrl => '$baseUrl$apiVersion';

// ============================================
// 認證相關端點
// ============================================

/// 登入端點
const String login = '/auth/login';

/// 註冊端點
const String register = '/auth/register';

/// 登出端點
const String logout = '/auth/logout';

/// 重新整理 Token 端點
const String refreshToken = '/auth/refresh';

/// 忘記密碼端點
const String forgotPassword = '/auth/forgot-password';

/// 重設密碼端點
const String resetPassword = '/auth/reset-password';

/// 驗證 Email 端點
const String verifyEmail = '/auth/verify-email';

// ============================================
// 使用者相關端點
// ============================================

/// 獲取使用者資料端點
const String userProfile = '/user/profile';

/// 更新使用者資料端點
const String updateProfile = '/user/profile';

/// 更改密碼端點
const String changePassword = '/user/change-password';

/// 上傳頭像端點
const String uploadAvatar = '/user/avatar';

/// 獲取使用者設定端點
const String userSettings = '/user/settings';

/// 更新使用者設定端點
const String updateSettings = '/user/settings';

// ============================================
// 設備相關端點
// ============================================

/// 獲取所有設備列表端點
const String devices = '/devices';

/// 新增設備端點
const String addDevice = '/devices';

/// 獲取單個設備資訊端點路徑
///
/// 參數:
/// - [deviceId] 設備 ID,不可為空
///
/// 返回格式為 `/devices/{deviceId}` 的路徑。
///
/// 拋出:
/// - [ArgumentError] 如果 deviceId 為空字串
///
/// 範例:
/// ```dart
/// final path = deviceDetailPath('light-001');
/// // '/devices/light-001'
/// ```
String deviceDetailPath(String deviceId) {
  if (deviceId.isEmpty) {
    throw ArgumentError('deviceId cannot be empty');
  }

  return '/devices/$deviceId';
}

/// 控制設備端點路徑
///
/// 參數:
/// - [deviceId] 設備 ID,不可為空
///
/// 返回格式為 `/devices/{deviceId}/control` 的路徑。
///
/// 拋出:
/// - [ArgumentError] 如果 deviceId 為空字串
String deviceControlPath(String deviceId) {
  if (deviceId.isEmpty) {
    throw ArgumentError('deviceId cannot be empty');
  }

  return '/devices/$deviceId/control';
}

/// 獲取設備狀態端點路徑
///
/// 參數:
/// - [deviceId] 設備 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 deviceId 為空字串
String deviceStatusPath(String deviceId) {
  if (deviceId.isEmpty) {
    throw ArgumentError('deviceId cannot be empty');
  }

  return '/devices/$deviceId/status';
}

/// 獲取設備歷史記錄端點路徑
///
/// 參數:
/// - [deviceId] 設備 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 deviceId 為空字串
String deviceHistoryPath(String deviceId) {
  if (deviceId.isEmpty) {
    throw ArgumentError('deviceId cannot be empty');
  }

  return '/devices/$deviceId/history';
}

/// 刪除設備端點路徑
///
/// 參數:
/// - [deviceId] 設備 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 deviceId 為空字串
String deleteDevicePath(String deviceId) {
  if (deviceId.isEmpty) {
    throw ArgumentError('deviceId cannot be empty');
  }

  return '/devices/$deviceId';
}

/// 更新設備資訊端點路徑
///
/// 參數:
/// - [deviceId] 設備 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 deviceId 為空字串
String updateDevicePath(String deviceId) {
  if (deviceId.isEmpty) {
    throw ArgumentError('deviceId cannot be empty');
  }

  return '/devices/$deviceId';
}

// ============================================
// 房間相關端點
// ============================================

/// 獲取所有房間列表端點
const String rooms = '/rooms';

/// 新增房間端點
const String addRoom = '/rooms';

/// 獲取單個房間資訊端點路徑
///
/// 參數:
/// - [roomId] 房間 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 roomId 為空字串
String roomDetailPath(String roomId) {
  if (roomId.isEmpty) {
    throw ArgumentError('roomId cannot be empty');
  }

  return '/rooms/$roomId';
}

/// 獲取房間內的設備端點路徑
///
/// 參數:
/// - [roomId] 房間 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 roomId 為空字串
String roomDevicesPath(String roomId) {
  if (roomId.isEmpty) {
    throw ArgumentError('roomId cannot be empty');
  }

  return '/rooms/$roomId/devices';
}

/// 刪除房間端點路徑
///
/// 參數:
/// - [roomId] 房間 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 roomId 為空字串
String deleteRoomPath(String roomId) {
  if (roomId.isEmpty) {
    throw ArgumentError('roomId cannot be empty');
  }

  return '/rooms/$roomId';
}

/// 更新房間資訊端點路徑
///
/// 參數:
/// - [roomId] 房間 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 roomId 為空字串
String updateRoomPath(String roomId) {
  if (roomId.isEmpty) {
    throw ArgumentError('roomId cannot be empty');
  }

  return '/rooms/$roomId';
}

// ============================================
// 場景相關端點
// ============================================

/// 獲取所有場景列表端點
const String scenes = '/scenes';

/// 新增場景端點
const String addScene = '/scenes';

/// 獲取單個場景資訊端點路徑
///
/// 參數:
/// - [sceneId] 場景 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 sceneId 為空字串
String sceneDetailPath(String sceneId) {
  if (sceneId.isEmpty) {
    throw ArgumentError('sceneId cannot be empty');
  }

  return '/scenes/$sceneId';
}

/// 執行場景端點路徑
///
/// 參數:
/// - [sceneId] 場景 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 sceneId 為空字串
String executeScenePath(String sceneId) {
  if (sceneId.isEmpty) {
    throw ArgumentError('sceneId cannot be empty');
  }

  return '/scenes/$sceneId/execute';
}

/// 刪除場景端點路徑
///
/// 參數:
/// - [sceneId] 場景 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 sceneId 為空字串
String deleteScenePath(String sceneId) {
  if (sceneId.isEmpty) {
    throw ArgumentError('sceneId cannot be empty');
  }

  return '/scenes/$sceneId';
}

/// 更新場景資訊端點路徑
///
/// 參數:
/// - [sceneId] 場景 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 sceneId 為空字串
String updateScenePath(String sceneId) {
  if (sceneId.isEmpty) {
    throw ArgumentError('sceneId cannot be empty');
  }

  return '/scenes/$sceneId';
}

// ============================================
// 自動化相關端點
// ============================================

/// 獲取所有自動化規則列表端點
const String automations = '/automations';

/// 新增自動化規則端點
const String addAutomation = '/automations';

/// 獲取單個自動化規則資訊端點路徑
///
/// 參數:
/// - [automationId] 自動化規則 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 automationId 為空字串
String automationDetailPath(String automationId) {
  if (automationId.isEmpty) {
    throw ArgumentError('automationId cannot be empty');
  }

  return '/automations/$automationId';
}

/// 啟用/停用自動化規則端點路徑
///
/// 參數:
/// - [automationId] 自動化規則 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 automationId 為空字串
String toggleAutomationPath(String automationId) {
  if (automationId.isEmpty) {
    throw ArgumentError('automationId cannot be empty');
  }

  return '/automations/$automationId/toggle';
}

/// 刪除自動化規則端點路徑
///
/// 參數:
/// - [automationId] 自動化規則 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 automationId 為空字串
String deleteAutomationPath(String automationId) {
  if (automationId.isEmpty) {
    throw ArgumentError('automationId cannot be empty');
  }

  return '/automations/$automationId';
}

/// 更新自動化規則端點路徑
///
/// 參數:
/// - [automationId] 自動化規則 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 automationId 為空字串
String updateAutomationPath(String automationId) {
  if (automationId.isEmpty) {
    throw ArgumentError('automationId cannot be empty');
  }

  return '/automations/$automationId';
}

// ============================================
// 統計分析相關端點
// ============================================

/// 獲取能源統計端點
const String energyStats = '/analytics/energy';

/// 獲取設備使用統計端點
const String deviceStats = '/analytics/devices';

/// 獲取房間使用統計端點
const String roomStats = '/analytics/rooms';

/// 獲取儀表板資料端點
const String dashboard = '/analytics/dashboard';

/// 獲取歷史資料端點
const String history = '/analytics/history';

// ============================================
// 通知相關端點
// ============================================

/// 獲取通知列表端點
const String notifications = '/notifications';

/// 標記所有通知為已讀端點
const String markAllNotificationsRead = '/notifications/read-all';

/// 清空所有通知端點
const String clearAllNotifications = '/notifications/clear-all';

/// 標記通知為已讀端點路徑
///
/// 參數:
/// - [notificationId] 通知 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 notificationId 為空字串
String markNotificationReadPath(String notificationId) {
  if (notificationId.isEmpty) {
    throw ArgumentError('notificationId cannot be empty');
  }

  return '/notifications/$notificationId/read';
}

/// 刪除通知端點路徑
///
/// 參數:
/// - [notificationId] 通知 ID,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 notificationId 為空字串
String deleteNotificationPath(String notificationId) {
  if (notificationId.isEmpty) {
    throw ArgumentError('notificationId cannot be empty');
  }

  return '/notifications/$notificationId';
}

// ============================================
// 系統相關端點
// ============================================

/// 健康檢查端點
const String health = '/health';

/// 獲取系統版本資訊端點
const String version = '/version';

/// 獲取系統狀態端點
const String systemStatus = '/system/status';

/// 系統日誌端點
const String systemLogs = '/system/logs';

// ============================================
// 檔案上傳相關端點
// ============================================

/// 上傳圖片端點
const String uploadImage = '/upload/image';

/// 上傳檔案端點
const String uploadFile = '/upload/file';
