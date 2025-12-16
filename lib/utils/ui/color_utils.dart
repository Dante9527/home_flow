/// 色彩處理工具函數
///
/// 提供色彩轉換、映射和狀態判斷等工具函數
library;

import 'package:flutter/material.dart';
import 'package:home_flow/config/tokens/color_tokens.dart';

// ============================================
// 溫度色彩映射
// ============================================

/// 根據溫度獲取對應的顏色。
///
/// 使用預定義的色彩範圍映射溫度值:
/// - < 18°C: [temperatureCold] (藍色 #2196F3)
/// - 18-22°C: [temperatureCool] (青色 #00BCD4)
/// - 22-26°C: [temperatureComfortable] (綠色 #4CAF50)
/// - 26-29°C: [temperatureWarm] (橙色 #FF9800)
/// - ≥ 29°C: [temperatureHot] (紅色 #F44336)
///
/// 參數:
/// - [temperature] 溫度值(攝氏度),必須為有限數值
///
/// 返回對應的 [Color] 物件。
///
/// 拋出:
/// - [ArgumentError] 如果 temperature 為 NaN 或無限大
///
/// 範例:
/// ```dart
/// final color = getTemperatureColor(24.5); // 綠色
/// final coldColor = getTemperatureColor(15.0); // 藍色
/// final hotColor = getTemperatureColor(31.0); // 紅色
/// ```
Color getTemperatureColor(double temperature) {
  if (!temperature.isFinite) {
    throw ArgumentError(
      'Temperature must be a finite number, got: $temperature',
    );
  }

  if (temperature < 18) return temperatureCold;
  if (temperature < 22) return temperatureCool;
  if (temperature < 26) return temperatureComfortable;
  if (temperature < 29) return temperatureWarm;

  return temperatureHot;
}

// ============================================
// 亮度色彩映射
// ============================================

/// 根據亮度百分比獲取對應的顏色。
///
/// 將亮度值映射到預定義的色彩範圍:
/// - 0-19%: [brightnessDark] (深灰 #424242)
/// - 20-39%: [brightnessDim] (灰色 #757575)
/// - 40-59%: [brightnessMedium] (淺灰 #BDBDBD)
/// - 60-79%: [brightnessBright] (淺色 #EEEEEE)
/// - 80-100%: [brightnessMax] (白色 #FFFFFF)
///
/// 參數:
/// - [brightness] 亮度百分比,範圍 0-100
///
/// 返回對應的 [Color] 物件。
///
/// 拋出:
/// - [RangeError] 如果 brightness 不在 0-100 範圍內
///
/// 範例:
/// ```dart
/// final color = getBrightnessColor(50); // 淺灰色
/// final darkColor = getBrightnessColor(10); // 深灰色
/// final maxColor = getBrightnessColor(100); // 白色
/// ```
Color getBrightnessColor(int brightness) {
  if (brightness < 0 || brightness > 100) {
    throw RangeError.range(
      brightness,
      0,
      100,
      'brightness',
      'Brightness must be between 0 and 100',
    );
  }

  if (brightness < 20) return brightnessDark;
  if (brightness < 40) return brightnessDim;
  if (brightness < 60) return brightnessMedium;
  if (brightness < 80) return brightnessBright;

  return brightnessMax;
}

// ============================================
// 設備狀態色彩映射
// ============================================

/// 根據設備狀態獲取對應的顏色。
///
/// 根據設備的線上狀態和錯誤狀態返回適當的顏色:
/// - 有錯誤: [deviceError] (紅色 #F44336)
/// - 離線: [deviceOffline] (灰色 #9E9E9E)
/// - 線上: [deviceOnline] (綠色 #4CAF50)
///
/// 參數:
/// - [isOnline] 設備是否線上
/// - [hasError] 設備是否有錯誤,預設為 `false`
///
/// 返回對應的 [Color] 物件。
///
/// 範例:
/// ```dart
/// final color = getDeviceStatusColor(isOnline: true); // 綠色
/// final offlineColor = getDeviceStatusColor(isOnline: false); // 灰色
/// final errorColor = getDeviceStatusColor(
///   isOnline: true,
///   hasError: true,
/// ); // 紅色
/// ```
Color getDeviceStatusColor({required bool isOnline, bool hasError = false}) {
  if (hasError) return deviceError;
  if (!isOnline) return deviceOffline;

  return deviceOnline;
}
