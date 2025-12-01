/// 應用程式色彩配置
///
/// 定義所有應用中使用的顏色常數和色彩工具函數。
///
/// 包含 Material 3 主題色、語意色、設備狀態色、溫度/亮度漸變色等。
library;

import 'package:flutter/material.dart';

// ============================================
// 主要色彩 (Material 3)
// ============================================

/// 主色 - 藍色系 (#2196F3)
const Color primary = Color(0xFF2196F3);

/// 主色變體 - 深藍色 (#1976D2)
const Color primaryDark = Color(0xFF1976D2);

/// 主色變體 - 淺藍色 (#90CAF9)
const Color primaryLight = Color(0xFF90CAF9);

/// 次要色 - 綠色系 (#4CAF50)
const Color secondary = Color(0xFF4CAF50);

/// 次要色變體 - 深綠色 (#388E3C)
const Color secondaryDark = Color(0xFF388E3C);

/// 次要色變體 - 淺綠色 (#81C784)
const Color secondaryLight = Color(0xFF81C784);

/// 第三色 - 紫色系 (#9C27B0)
const Color tertiary = Color(0xFF9C27B0);

/// 第三色變體 - 深紫色 (#7B1FA2)
const Color tertiaryDark = Color(0xFF7B1FA2);

/// 第三色變體 - 淺紫色 (#BA68C8)
const Color tertiaryLight = Color(0xFFBA68C8);

// ============================================
// 語意色彩
// ============================================

/// 成功色 - 綠色 (#4CAF50)
const Color success = Color(0xFF4CAF50);

/// 警告色 - 橙色 (#FF9800)
const Color warning = Color(0xFFFF9800);

/// 錯誤色 - 紅色 (#F44336)
const Color error = Color(0xFFF44336);

/// 資訊色 - 藍色 (#2196F3)
const Color info = Color(0xFF2196F3);

// ============================================
// 設備狀態色彩
// ============================================

/// 設備線上狀態色 - 綠色 (#4CAF50)
const Color deviceOnline = Color(0xFF4CAF50);

/// 設備離線狀態色 - 灰色 (#9E9E9E)
const Color deviceOffline = Color(0xFF9E9E9E);

/// 設備錯誤狀態色 - 紅色 (#F44336)
const Color deviceError = Color(0xFFF44336);

/// 設備警告狀態色 - 橙色 (#FF9800)
const Color deviceWarning = Color(0xFFFF9800);

/// 設備開啟狀態色 - 黃色 (#FFC107)
const Color deviceOn = Color(0xFFFFC107);

/// 設備關閉狀態色 - 灰色 (#757575)
const Color deviceOff = Color(0xFF757575);

// ============================================
// 淺色主題色彩
// ============================================

/// 淺色主題背景色 (#FAFAFA)
const Color lightBackground = Color(0xFFFAFAFA);

/// 淺色主題表面色 (#FFFFFF)
const Color lightSurface = Color(0xFFFFFFFF);

/// 淺色主題卡片色 (#FFFFFF)
const Color lightCard = Color(0xFFFFFFFF);

/// 淺色主題分隔線色 (#E0E0E0)
const Color lightDivider = Color(0xFFE0E0E0);

/// 淺色主題主要文字色 (#212121)
const Color lightTextPrimary = Color(0xFF212121);

/// 淺色主題次要文字色 (#757575)
const Color lightTextSecondary = Color(0xFF757575);

/// 淺色主題禁用文字色 (#BDBDBD)
const Color lightTextDisabled = Color(0xFFBDBDBD);

// ============================================
// 深色主題色彩
// ============================================

/// 深色主題背景色 (#121212)
const Color darkBackground = Color(0xFF121212);

/// 深色主題表面色 (#1E1E1E)
const Color darkSurface = Color(0xFF1E1E1E);

/// 深色主題卡片色 (#2C2C2C)
const Color darkCard = Color(0xFF2C2C2C);

/// 深色主題分隔線色 (#373737)
const Color darkDivider = Color(0xFF373737);

/// 深色主題主要文字色 (#FFFFFF)
const Color darkTextPrimary = Color(0xFFFFFFFF);

/// 深色主題次要文字色 (#B3B3B3)
const Color darkTextSecondary = Color(0xFFB3B3B3);

/// 深色主題禁用文字色 (#666666)
const Color darkTextDisabled = Color(0xFF666666);

// ============================================
// 特殊用途色彩
// ============================================

/// 遮罩背景色 (黑色 50% 透明度)
const Color overlay = Color(0x80000000);

/// 陰影色 (黑色 25% 透明度)
const Color shadow = Color(0x40000000);

/// 高亮色 (白色 12% 透明度)
const Color highlight = Color(0x1FFFFFFF);

/// 焦點色 (主色 12% 透明度)
const Color focus = Color(0x1F2196F3);

/// 懸停色 (黑色 4% 透明度)
const Color hover = Color(0x0A000000);

// ============================================
// 溫度色彩漸變
// ============================================

/// 冷色 - 藍色 (#2196F3)
///
/// 對應溫度: < 18°C
const Color temperatureCold = Color(0xFF2196F3);

/// 涼色 - 青色 (#00BCD4)
///
/// 對應溫度: 18-22°C
const Color temperatureCool = Color(0xFF00BCD4);

/// 適溫 - 綠色 (#4CAF50)
///
/// 對應溫度: 22-26°C
const Color temperatureComfortable = Color(0xFF4CAF50);

/// 暖色 - 橙色 (#FF9800)
///
/// 對應溫度: 26-29°C
const Color temperatureWarm = Color(0xFFFF9800);

/// 熱色 - 紅色 (#F44336)
///
/// 對應溫度: ≥ 29°C
const Color temperatureHot = Color(0xFFF44336);

// ============================================
// 亮度色彩漸變
// ============================================

/// 極暗 - 深灰色 (#424242)
///
/// 對應亮度: 0-19%
const Color brightnessDark = Color(0xFF424242);

/// 暗 - 灰色 (#757575)
///
/// 對應亮度: 20-39%
const Color brightnessDim = Color(0xFF757575);

/// 中等 - 淺灰色 (#BDBDBD)
///
/// 對應亮度: 40-59%
const Color brightnessMedium = Color(0xFFBDBDBD);

/// 亮 - 淺色 (#EEEEEE)
///
/// 對應亮度: 60-79%
const Color brightnessBright = Color(0xFFEEEEEE);

/// 極亮 - 白色 (#FFFFFF)
///
/// 對應亮度: 80-100%
const Color brightnessMax = Color(0xFFFFFFFF);

// ============================================
// RGB 色彩控制
// ============================================

/// 紅色 (#F44336)
const Color red = Color(0xFFF44336);

/// 綠色 (#4CAF50)
const Color green = Color(0xFF4CAF50);

/// 藍色 (#2196F3)
const Color blue = Color(0xFF2196F3);

/// 黃色 (#FFC107)
const Color yellow = Color(0xFFFFC107);

/// 青色 (#00BCD4)
const Color cyan = Color(0xFF00BCD4);

/// 洋紅色 (#E91E63)
const Color magenta = Color(0xFFE91E63);

/// 白色 (#FFFFFF)
const Color white = Color(0xFFFFFFFF);
