/// 圖表配置常數
///
/// 定義 Analytics 模組中所有圖表的視覺配置參數,
/// 包括尺寸、間距、圓角、動畫、透明度等設定。
///
/// 注意: 通用的 UI Token (間距、圓角、動畫等) 已移至 lib/config/tokens/
/// 此檔案僅保留圖表特有的配置參數。
library;

import '../tokens/animation_tokens.dart';

// ============================================
// 通用圖表配置
// ============================================

/// 圖表通用配置
///
/// 定義所有圖表共用的基礎配置參數。
class ChartConstants {
  /// 使用不可例示化的私有建構子
  ChartConstants._();

  // ========== 圖表尺寸 ==========

  /// 圖表預設高度（移動端）
  ///
  /// 適用於 SmallPhone 到 LargeMobile 裝置。
  static const double chartHeightMobile = 200.0;

  /// 圖表預設高度（平板/桌面）
  ///
  /// 適用於 Tablet 及以上尺寸的裝置。
  static const double chartHeightDesktop = 250.0;

  /// 圖表最小高度
  ///
  /// 確保圖表在任何情況下都有足夠的顯示空間。
  static const double chartMinHeight = 180.0;

  // ========== 圖表視覺效果 ==========
  // 注意: 使用 tokens 中的常數:
  // - chartRadius, tooltipRadius (radius_tokens.dart)
  // - chartBorderWidth (border_tokens.dart)

  /// 圖表陰影模糊半徑
  ///
  /// 提升圖表的視覺層級。
  static const double chartShadowBlurRadius = 4.0;

  /// 圖表陰影偏移距離
  ///
  /// 陰影相對於圖表的偏移量。
  static const double chartShadowOffset = 2.0;

  // ========== Tooltip 配置 ==========
  // 注意: padding 和 borderRadius 使用 tokens

  /// Tooltip 背景透明度
  ///
  /// 範圍 0.0-1.0,1.0 表示完全不透明。
  static const double tooltipBackgroundOpacity = 0.9;

  /// Tooltip 文字大小
  ///
  /// Tooltip 中顯示的文字字體大小。
  static const double tooltipFontSize = 12.0;
}

// ============================================
// 長條圖配置
// ============================================

/// 長條圖配置（Device Usage Chart）
///
/// 特化於設備使用統計圖表的配置參數。
class BarChartConstants {
  /// 使用不可例示化的私有建構子
  BarChartConstants._();

  // ========== 長條圖佈局 ==========
  // 注意: 圓角使用 tokens 中的 barRadius

  /// 長條寬度
  ///
  /// 預設 20.0,控制每根長條的寬度。
  static const double barWidth = 20.0;

  /// 長條組之間的間距
  ///
  /// 預設 32.0,不同類別長條之間的間距。
  static const double barGroupSpacing = 32.0;

  // ========== 長條圖軸線 ==========

  /// Y 軸最大值倍數
  ///
  /// 預設 1.2,在資料最大值上乘以此倍數,
  /// 為圖表頂部提供視覺空間。
  static const double yAxisPaddingMultiplier = 1.2;

  /// Y 軸標籤間隔
  ///
  /// 預設 5.0,Y 軸上相鄰標籤之間的差距。
  static const double yAxisInterval = 5.0;

  /// Y 軸最小值
  ///
  /// 預設 0.0。
  static const double yAxisMin = 0.0;

  /// Y 軸最大值
  ///
  /// 預設 30.0,用於初始化圖表。
  static const double yAxisMax = 30.0;

  /// 軸線寬度
  ///
  /// X/Y 軸線條的寬度。
  static const double axisLineWidth = 1.0;

  /// 網格線寬度
  ///
  /// 背景網格線的寬度。
  static const double gridLineWidth = 0.5;

  /// 網格線虛線長度
  ///
  /// 網格線虛線段的長度。
  static const double gridDashLength = 5.0;

  /// 底部標籤保留空間
  ///
  /// 預設 30.0,為 X 軸標籤預留的空間。
  static const double bottomTitleReservedSize = 30.0;

  /// 標籤內邊距（上方）
  ///
  /// 預設 8.0,標籤與軸線的垂直距離。
  static const double titlePadding = 8.0;

  // ========== 長條圖動畫 ==========

  /// 長條懸停動畫持續時間
  ///
  /// 引用 [durationQuick] (150ms),更快的回應速度。
  static const Duration barHoverAnimationDuration = durationQuick;
}

// ============================================
// 折線圖配置
// ============================================

/// 折線圖配置（Energy Usage Chart）
///
/// 特化於能源使用趨勢圖表的配置參數。
class LineChartConstants {
  /// 使用不可例示化的私有建構子
  LineChartConstants._();

  // ========== 折線圖線條 ==========

  /// 線條寬度
  ///
  /// 預設 3.0,折線的線寬。
  static const double lineWidth = 3.0;

  /// 線條平滑度
  ///
  /// true 表示使用貝茲曲線平滑線條,false 為直線。
  static const bool lineSmooth = true;

  /// 線條漸層起始透明度
  ///
  /// 預設 0.3,漸層顏色在頂部的透明度。
  static const double lineGradientStartAlpha = 0.3;

  /// 線條漸層結束透明度
  ///
  /// 預設 0.0,漸層顏色在底部完全透明。
  static const double lineGradientEndAlpha = 0.0;

  // ========== 折線圖資料點 ==========

  /// 資料點圓點大小
  ///
  /// 預設 4.0,資料點的圓點半徑。
  static const double dotSize = 4.0;

  /// 資料點外圈大小
  ///
  /// 預設 8.0,懸停時顯示的外圈半徑。
  static const double dotOuterSize = 8.0;

  /// 資料點邊框寬度
  ///
  /// 預設 2.0。
  static const double dotBorderWidth = 2.0;

  /// 懸停時資料點放大倍數
  ///
  /// 預設 1.5,懸停時的放大比例。
  static const double dotHoverScale = 1.5;

  // ========== 折線圖軸線 ==========

  /// X 軸標籤旋轉角度
  ///
  /// 預設 0.0,不旋轉。
  static const double xAxisLabelRotation = 0.0;

  /// Y 軸標籤間隔
  ///
  /// 預設 10.0。
  static const double yAxisInterval = 10.0;

  /// Y 軸最小值
  ///
  /// 預設 0.0。
  static const double yAxisMin = 0.0;

  /// Y 軸最大值
  ///
  /// 預設 100.0,用於初始化圖表。
  static const double yAxisMax = 100.0;

  /// 左側標籤保留空間
  ///
  /// 預設 40.0,為 Y 軸標籤預留的空間。
  static const double leftTitleReservedSize = 40.0;

  /// 底部標籤保留空間
  ///
  /// 預設 30.0,為 X 軸標籤預留的空間。
  static const double bottomTitleReservedSize = 30.0;

  /// 網格線寬度
  ///
  /// 背景網格線的寬度。
  static const double gridLineWidth = 1.0;

  // ========== 折線圖區域填充 ==========

  /// 區域填充透明度
  ///
  /// 預設 0.2,漸層區域的透明度。
  static const double areaFillOpacity = 0.2;

  /// 區域漸層起始位置
  ///
  /// 預設 0.0,漸層從頂部開始。
  static const double areaGradientStart = 0.0;

  /// 區域漸層結束位置
  ///
  /// 預設 1.0,漸層到底部結束。
  static const double areaGradientEnd = 1.0;

  // ========== X 軸間隔配置 ==========

  /// X 軸標籤間隔配置
  ///
  /// 根據資料點數決定顯示間隔。
  /// Key: 資料點數; Value: 顯示間隔。
  ///
  /// 範例:
  /// - 7 筆資料: 每 1 點顯示 1 個標籤
  /// - 14 筆資料: 每 2 點顯示 1 個標籤
  /// - 30 筆資料: 每 5 點顯示 1 個標籤
  /// - 90 筆資料: 每 10 點顯示 1 個標籤
  static const Map<int, double> xAxisIntervalConfig = {
    7: 1,
    14: 2,
    30: 5,
    90: 10,
  };
}

// ============================================
// 圓餅圖配置
// ============================================

/// 圓餅圖配置（Room Activity Chart）
///
/// 特化於房間活動統計圖表的配置參數。
class PieChartConstants {
  /// 使用不可例示化的私有建構子
  PieChartConstants._();

  // ========== 圓餅圖尺寸 ==========

  /// 圓餅圖半徑
  ///
  /// 預設 100.0。
  static const double pieRadius = 100.0;

  /// 圓餅圖內圈半徑（甜甜圈圖）
  ///
  /// 預設 60.0,用於建立甜甜圈效果。
  static const double pieInnerRadius = 60.0;

  /// 中心圓形半徑比例
  ///
  /// 預設 0.2,相對於圖表大小的比例。
  static const double centerRadiusRatio = 0.2;

  /// 圓餅圖扇形間距
  ///
  /// 預設 2.0,扇區之間的間距。
  static const double sectionSpacing = 2.0;

  // ========== 圓餅圖互動 ==========

  /// 選中扇形外擴距離
  ///
  /// 預設 10.0,點擊扇形時向外擴張的距離。
  static const double pieSelectedOffset = 10.0;

  /// 扇形懸停放大倍數
  ///
  /// 預設 1.05,懸停時的放大比例。
  static const double pieHoverScale = 1.05;

  /// 扇形邊框寬度
  ///
  /// 預設 1.0。
  static const double pieBorderWidth = 1.0;

  // ========== 圓餅圖標籤 ==========

  /// 標籤文字大小
  ///
  /// 預設 12.0,圖例文字的字體大小。
  static const double pieLabelFontSize = 12.0;

  /// 百分比標籤文字大小
  ///
  /// 預設 14.0,扇形上方的百分比文字大小。
  static const double piePercentageFontSize = 14.0;

  /// 百分比標籤粗細
  ///
  /// 預設 700.0,相當於 FontWeight.bold。
  static const double piePercentageFontWeight = 700.0;

  // ========== 圓餅圖圖例 ==========
  // 注意: 間距使用 tokens 中的 spacingSmall, spacingExtraLarge
  // 圖例色塊圓角使用 legendColorRadius

  /// 圖例色塊大小
  ///
  /// 預設 12.0,圖例中顏色方塊的邊長。
  static const double legendColorBoxSize = 12.0;

  /// 圖例文字大小
  ///
  /// 預設 14.0。
  static const double legendFontSize = 14.0;
}

// ============================================
// Analytics 頁面佈局配置
// ============================================

/// Analytics 頁面佈局配置
///
/// 定義 Analytics 頁面的整體佈局和響應式設定。
///
/// 注意: 頁面間距、骨架屏配置已移至 lib/config/tokens/
/// 請使用 pagePaddingMobile, pagePaddingDesktop, skeleton* 等常數。
class AnalyticsLayoutConstants {
  /// 使用不可例示化的私有建構子
  AnalyticsLayoutConstants._();

  // 頁面間距和骨架屏配置請使用 tokens:
  // - pagePaddingMobile, pagePaddingTablet, pagePaddingDesktop
  // - chartCardSpacing, listItemSpacing
  // - skeletonTitleWidth, skeletonSubtitleWidth
  // - skeletonAnimationDuration, skeletonBaseColorOpacity
  // - skeletonHighlightColorOpacity, skeletonBorderRadius
  // - skeletonChartHeight, skeletonCardHeight
}

// ============================================
// 感測器圖表配置
// ============================================

/// 感測器圖表配置
///
/// 定義感測器控制頁面中溫度/濕度圖表的配置參數。
class SensorChartConstants {
  /// 使用不可例示化的私有建構子
  SensorChartConstants._();

  // ========== 溫度圖表範圍 ==========

  /// 溫度圖表最小值 (°C)
  ///
  /// 預設 15.0°C，圖表 Y 軸下限。
  static const double sensorChartMinTemp = 15.0;

  /// 溫度圖表最大值 (°C)
  ///
  /// 預設 35.0°C，圖表 Y 軸上限。
  static const double sensorChartMaxTemp = 35.0;

  /// 溫度圖表間隔
  ///
  /// 預設 5.0，Y 軸標籤間隔。
  static const double temperatureChartInterval = 5.0;

  // ========== 濕度圖表範圍 ==========

  /// 濕度圖表最小值 (%)
  ///
  /// 預設 30.0%，圖表 Y 軸下限。
  static const double sensorChartMinHumidity = 30.0;

  /// 濕度圖表最大值 (%)
  ///
  /// 預設 90.0%，圖表 Y 軸上限。
  static const double sensorChartMaxHumidity = 90.0;

  /// 濕度圖表間隔
  ///
  /// 預設 10.0，Y 軸標籤間隔。
  static const double humidityChartInterval = 10.0;

  // ========== 圖表線條樣式 ==========

  /// 曲線平滑度
  ///
  /// 預設 0.3，貝茲曲線的平滑程度（0-1）。
  static const double curveSmoothness = 0.3;

  /// 感測器資料線寬度
  ///
  /// 預設 3.0，折線圖的線條寬度。
  static const double sensorLineWidth = 3.0;

  // ========== 圖表軸線配置 ==========

  /// 左側標籤保留空間
  ///
  /// 預設 40.0，為 Y 軸標籤預留的空間。
  static const double leftTitleReservedSize = 40.0;

  /// 底部標籤保留空間
  ///
  /// 預設 32.0，為 X 軸標籤預留的空間。
  static const double bottomTitleReservedSize = 32.0;

  /// X 軸時間間隔（小時）
  ///
  /// 預設 4.0，X 軸上相鄰時間標籤的間隔。
  static const double xAxisHourInterval = 4.0;

  // ========== 假資料生成配置 ==========

  /// 預設溫度值 (°C)
  ///
  /// 預設 25.0°C，用於假資料生成的基礎值。
  static const double defaultTemperature = 25.0;

  /// 預設濕度值 (%)
  ///
  /// 預設 60.0%，用於假資料生成的基礎值。
  static const double defaultHumidity = 60.0;

  /// 溫度波動幅度 (°C)
  ///
  /// 預設 2.0°C，假資料溫度的隨機波動範圍。
  static const double temperatureVariance = 2.0;

  /// 濕度波動幅度 (%)
  ///
  /// 預設 5.0%，假資料濕度的隨機波動範圍。
  static const double humidityVariance = 5.0;
}

// ============================================
// 假資料生成配置
// ============================================

/// 假資料生成配置
///
/// 定義開發測試環境中的假資料生成參數。
class FakeAnalyticsConstants {
  /// 使用不可例示化的私有建構子
  FakeAnalyticsConstants._();

  // ========== 載入延遲 ==========

  /// 假資料載入延遲（毫秒）
  ///
  /// 預設 500ms,模擬網路延遲。
  static const int fakeDataLoadDelayMs = 500;

  // ========== 設備使用數值範圍 ==========

  /// 設備使用次數最小值
  ///
  /// 預設 5,最少使用次數。
  static const int deviceUsageMin = 5;

  /// 設備使用次數最大值
  ///
  /// 預設 25,最多使用次數。
  static const int deviceUsageMax = 25;

  // ========== 能源使用數值範圍 ==========

  /// 能源基礎使用量（kWh）
  ///
  /// 預設 8.0 kWh。
  static const double energyBaseUsage = 8.0;

  /// 能源使用波動範圍
  ///
  /// 預設 10.0,最大變化量為基礎值 ±10.0。
  /// 實際使用量 = baseUsage + (variance × random)
  /// 範圍: 8.0 ~ 18.0 kWh
  static const double energyVariance = 10.0;

  /// 能源變化百分比最小值
  ///
  /// 預設 -15%。
  static const int energyChangeMin = -15;

  /// 能源變化百分比最大值
  ///
  /// 預設 15%。
  static const int energyChangeMax = 15;

  // ========== 房間活動數值範圍 ==========

  /// 房間活動百分比最小值
  ///
  /// 預設 10%。
  static const int roomActivityMin = 10;

  /// 房間活動百分比最大值
  ///
  /// 預設 35%。
  static const int roomActivityMax = 35;

  // ========== 變化百分比計算 ==========

  /// 變化百分比範圍
  ///
  /// 預設 40.0,用於計算 -20% 到 +20% 的隨機變化。
  /// 公式: (random × 40) - 20
  static const double changePercentageRange = 40.0;

  /// 變化百分比偏移
  ///
  /// 預設 20.0,是 changePercentageRange 的一半。
  /// 用於計算最終變化百分比。
  static const double changePercentageOffset = 20.0;
}
