/// 光源控制常數
///
/// 統一管理燈光設備的色溫和亮度相關設定
/// 包含智慧燈泡、調光器等裝置的控制參數
library;

// ============================================
// 亮度範圍 (Brightness)
// ============================================

/// 最低亮度百分比
///
/// 預設 0%,完全關閉
const int minBrightness = 0;

/// 最高亮度百分比
///
/// 預設 100%,最亮狀態
const int maxBrightness = 100;

/// 預設亮度百分比
///
/// 預設為最亮狀態,引用 [maxBrightness]
const int defaultBrightness = maxBrightness;

/// 亮度調整間隔
///
/// 預設 10%,每次調整的亮度增量
const int brightnessStep = 10;

/// 亮度預設值列表
///
/// 提供快速選擇的亮度預設值，用於燈光控制介面
const List<int> brightnessPresets = [25, 50, 75, 100];

// ============================================
// 色溫範圍 (Color Temperature)
// ============================================

/// 色溫最低值 (K)
///
/// 預設 2700K,暖白光
const int minColorTemperature = 2700;

/// 色溫最高值 (K)
///
/// 預設 6500K,冷白光
const int maxColorTemperature = 6500;

/// 色溫調整間隔 (K)
///
/// 預設 100K,每次調整的色溫增量
const int colorTemperatureStep = 100;
