/// 溫度相關常數配置
///
/// 定義應用中所有溫度相關的常數，包含空調、溫控器和感測器閾值
/// 使用設備類型前綴統一命名。
library;

// ============================================
// 空調溫度 (Air Conditioner)
// ============================================

/// 空調預設溫度 (°C)
///
/// 預設 24.0°C，舒適的室溫
const double acDefaultTemperature = 24.0;

/// 空調最低溫度 (°C)
///
/// 預設 16.0°C，空調允許的最低溫度設定
const double acMinTemperature = 16.0;

/// 空調最高溫度 (°C)
///
/// 預設 30.0°C，空調允許的最高溫度設定
const double acMaxTemperature = 30.0;

/// 空調溫度調整間隔 (°C)
///
/// 預設 0.5°C，每次調整的溫度增量
const double acTemperatureStep = 0.5;

// ============================================
// 溫控器溫度 (Thermostat)
// ============================================

/// 溫控器最低溫度 (°C)
///
/// 比空調範圍更廣，用於溫控器面板顯示
const double thermostatMinTemperature = 10.0;

/// 溫控器最高溫度 (°C)
///
/// 比空調範圍更廣，用於溫控器面板顯示
const double thermostatMaxTemperature = 35.0;

// ============================================
// 溫度預設模式 (Temperature Presets)
// ============================================

/// 節能模式溫度 (°C)
///
/// 溫控器快速設定用。
const double presetTemperatureEco = 18.0;

/// 舒適模式溫度 (°C)
///
/// 溫控器快速設定用
const double presetTemperatureComfort = 22.0;

/// 溫暖模式溫度 (°C)
///
/// 溫控器快速設定用
const double presetTemperatureWarm = 26.0;

// ============================================
// 感測器顯示閾值 (Sensor Display Thresholds)
// ============================================

/// 感測器溫度 - 冷色閾值 (°C)
///
/// 低於此溫度顯示冷色 (藍色)
const double sensorThresholdCold = 18.0;

/// 感測器溫度 - 舒適閾值 (°C)
///
/// 低於此溫度顯示舒適色 (綠色)
const double sensorThresholdComfortable = 25.0;

/// 感測器溫度 - 熱色閾值 (°C)
///
/// 高於此溫度顯示熱色 (紅色)
const double sensorThresholdHot = 30.0;
