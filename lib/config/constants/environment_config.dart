/// 環境配置
///
/// 統一管理所有環境相關的配置常數，包含 API 和 MQTT 的環境切換。
library;

// ============================================
// 環境設定
// ============================================

/// 環境類型
enum Environment {
  /// 開發環境
  dev,

  /// 測試環境
  staging,

  /// 生產環境
  prod,
}

/// 當前環境
///
/// 可根據編譯配置或環境變數切換。
const Environment currentEnvironment = Environment.dev;

// ============================================
// API 環境配置
// ============================================

/// API Base URL (開發環境)
const String apiBaseUrlDev = 'https://dev-api.homeflow.app';

/// API Base URL (測試環境)
const String apiBaseUrlStaging = 'https://staging-api.homeflow.app';

/// API Base URL (生產環境)
const String apiBaseUrlProd = 'https://api.homeflow.app';

/// 當前 API Base URL
///
/// 根據 [currentEnvironment] 自動選擇對應的 URL。
String get apiBaseUrl => switch (currentEnvironment) {
  Environment.dev => apiBaseUrlDev,
  Environment.staging => apiBaseUrlStaging,
  Environment.prod => apiBaseUrlProd,
};

// ============================================
// MQTT 環境配置
// ============================================

/// MQTT Broker (開發環境)
const String mqttBrokerDev = 'mqtt.dev.homeflow.app';

/// MQTT Broker (測試環境)
const String mqttBrokerStaging = 'mqtt.staging.homeflow.app';

/// MQTT Broker (生產環境)
const String mqttBrokerProd = 'mqtt.homeflow.app';

/// 當前 MQTT Broker
///
/// 根據 [currentEnvironment] 自動選擇對應的 Broker。
String get mqttBroker => switch (currentEnvironment) {
  Environment.dev => mqttBrokerDev,
  Environment.staging => mqttBrokerStaging,
  Environment.prod => mqttBrokerProd,
};
