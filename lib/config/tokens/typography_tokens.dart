/// Typography 設計 Token
///
/// 定義應用程式中所有文字排版相關的標準化常數
///
/// 包含字體家族、字體粗細、文字樣式、行數限制、數值格式化精度等
///
/// 範例：
/// ```dart
/// Text(
///   'Hello',
///   style: h4.copyWith(color: Colors.blue),
///   maxLines: maxLinesSingle,
/// )
/// ```
library;

import 'package:flutter/material.dart';

// ============================================
// 字體家族 (Font Families)
// ============================================

/// 主要字體 - 適用於英文和數字
///
/// 使用 Roboto 字體,符合 Material Design 規範。
const String fontFamily = 'Roboto';

/// 等寬字體 - 適用於代碼和資料
///
/// 使用 Roboto Mono 字體,適合顯示程式碼、ID、資料等。
const String monoFontFamily = 'Roboto Mono';

/// 中文字體 - 適用於繁體中文
///
/// 使用 Noto Sans TC 字體,提供更好的繁體中文顯示效果。
const String chineseFontFamily = 'Noto Sans TC';

// ============================================
// 字體粗細 (Font Weight Scale)
// ============================================

/// 細字體 - w300
///
/// 使用場景：次要文字、輔助說明
const FontWeight fontWeightLight = FontWeight.w300;

/// 標準字體 - w400
///
/// 使用場景：正文內容、一般文字
const FontWeight fontWeightRegular = FontWeight.w400;

/// 中等字體 - w500
///
/// 使用場景：強調文字、次標題
const FontWeight fontWeightMedium = FontWeight.w500;

/// 半粗字體 - w600
///
/// 使用場景：小標題、重要資訊
const FontWeight fontWeightSemiBold = FontWeight.w600;

/// 粗字體 - w700
///
/// 使用場景：標題、主要資料
const FontWeight fontWeightBold = FontWeight.w700;

/// 特粗字體 - w800
///
/// 使用場景：大標題、強調數值
const FontWeight fontWeightExtraBold = FontWeight.w800;

// ============================================
// 標題樣式 (Headlines)
// ============================================

/// 最大標題 - H1 (32pt)
///
/// 使用場景: 頁面主標題、歡迎訊息
///
/// 特性:
/// - 字體大小: 32pt
/// - 字重: Bold (700)
/// - 字距: -0.5
/// - 行高: 1.2
const TextStyle h1 = TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.bold,
  letterSpacing: -0.5,
  height: 1.2,
);

/// 大標題 - H2 (28pt)
///
/// 使用場景: 區段標題、重要訊息
///
/// 特性:
/// - 字體大小: 28pt
/// - 字重: Bold (700)
/// - 字距: -0.5
/// - 行高: 1.3
const TextStyle h2 = TextStyle(
  fontSize: 28,
  fontWeight: FontWeight.bold,
  letterSpacing: -0.5,
  height: 1.3,
);

/// 中標題 - H3 (24pt)
///
/// 使用場景: 小區段標題、卡片標題
///
/// 特性:
/// - 字體大小: 24pt
/// - 字重: Semi-bold (600)
/// - 字距: 0
/// - 行高: 1.3
const TextStyle h3 = TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.w600,
  letterSpacing: 0,
  height: 1.3,
);

/// 小標題 - H4 (20pt)
///
/// 使用場景: 列表項標題、設備名稱
///
/// 特性:
/// - 字體大小: 20pt
/// - 字重: Semi-bold (600)
/// - 字距: 0.15
/// - 行高: 1.4
const TextStyle h4 = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w600,
  letterSpacing: 0.15,
  height: 1.4,
);

/// 極小標題 - H5 (18pt)
///
/// 使用場景: 次要標題、分類標籤
///
/// 特性:
/// - 字體大小: 18pt
/// - 字重: Medium (500)
/// - 字距: 0.15
/// - 行高: 1.4
const TextStyle h5 = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.15,
  height: 1.4,
);

/// 最小標題 - H6 (16pt)
///
/// 使用場景: 輔助標題、表格標題
///
/// 特性:
/// - 字體大小: 16pt
/// - 字重: Medium (500)
/// - 字距: 0.15
/// - 行高: 1.5
const TextStyle h6 = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.15,
  height: 1.5,
);

// ============================================
// 內文樣式 (Body)
// ============================================

/// 大內文 (16pt)
///
/// 使用場景: 主要內容、說明文字
///
/// 特性:
/// - 字體大小: 16pt
/// - 字重: Normal (400)
/// - 字距: 0.5
/// - 行高: 1.5
const TextStyle bodyLarge = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.normal,
  letterSpacing: 0.5,
  height: 1.5,
);

/// 中內文 (14pt)
///
/// 使用場景: 一般內容、列表項文字
///
/// 特性:
/// - 字體大小: 14pt
/// - 字重: Normal (400)
/// - 字距: 0.25
/// - 行高: 1.5
const TextStyle bodyMedium = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.normal,
  letterSpacing: 0.25,
  height: 1.5,
);

/// 小內文 (12pt)
///
/// 使用場景: 次要內容、輔助說明
///
/// 特性:
/// - 字體大小: 12pt
/// - 字重: Normal (400)
/// - 字距: 0.4
/// - 行高: 1.5
const TextStyle bodySmall = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.normal,
  letterSpacing: 0.4,
  height: 1.5,
);

// ============================================
// 標籤樣式 (Labels)
// ============================================

/// 大標籤 (14pt)
///
/// 使用場景: 按鈕文字、標籤文字
///
/// 特性:
/// - 字體大小: 14pt
/// - 字重: Medium (500)
/// - 字距: 0.1
/// - 行高: 1.4
const TextStyle labelLarge = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.1,
  height: 1.4,
);

/// 中標籤 (12pt)
///
/// 使用場景: 小按鈕、Tab 標籤
///
/// 特性:
/// - 字體大小: 12pt
/// - 字重: Medium (500)
/// - 字距: 0.5
/// - 行高: 1.4
const TextStyle labelMedium = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.5,
  height: 1.4,
);

/// 小標籤 (11pt)
///
/// 使用場景: 狀態標籤、時間戳
///
/// 特性:
/// - 字體大小: 11pt
/// - 字重: Medium (500)
/// - 字距: 0.5
/// - 行高: 1.4
const TextStyle labelSmall = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.5,
  height: 1.4,
);

// ============================================
// 特殊樣式
// ============================================

/// 按鈕文字 (14pt)
///
/// 使用場景: 所有按鈕
///
/// 特性:
/// - 字體大小: 14pt
/// - 字重: Medium (500)
/// - 字距: 1.25
/// - 行高: 1.0
const TextStyle button = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  letterSpacing: 1.25,
  height: 1.0,
);

/// 刪除線文字 (14pt)
///
/// 使用場景: 已完成項目、刪除項目
///
/// 特性:
/// - 字體大小: 14pt
/// - 字重: Normal (400)
/// - 裝飾: 刪除線
/// - 字距: 0.25
/// - 行高: 1.5
const TextStyle strikethrough = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.normal,
  decoration: TextDecoration.lineThrough,
  letterSpacing: 0.25,
  height: 1.5,
);

/// 底線文字 (14pt)
///
/// 使用場景: 連結、可點擊文字
///
/// 特性:
/// - 字體大小: 14pt
/// - 字重: Normal (400)
/// - 裝飾: 底線
/// - 字距: 0.25
/// - 行高: 1.5
const TextStyle underline = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.normal,
  decoration: TextDecoration.underline,
  letterSpacing: 0.25,
  height: 1.5,
);

/// 等寬文字 (14pt)
///
/// 使用場景: 代碼、ID、資料
///
/// 特性:
/// - 字體家族: [monoFontFamily] (Roboto Mono)
/// - 字體大小: 14pt
/// - 字重: Normal (400)
/// - 字距: 0
/// - 行高: 1.6
const TextStyle mono = TextStyle(
  fontFamily: monoFontFamily,
  fontSize: 14,
  fontWeight: FontWeight.normal,
  letterSpacing: 0,
  height: 1.6,
);

// ============================================
// 數值顯示樣式
// ============================================

/// 大數值 (48pt)
///
/// 使用場景: 溫度顯示、統計資料
///
/// 特性:
/// - 字體大小: 48pt
/// - 字重: Light (300)
/// - 字距: -0.5
/// - 行高: 1.0
const TextStyle numberLarge = TextStyle(
  fontSize: 48,
  fontWeight: FontWeight.w300,
  letterSpacing: -0.5,
  height: 1.0,
);

/// 中數值 (32pt)
///
/// 使用場景: 計數器、百分比
///
/// 特性:
/// - 字體大小: 32pt
/// - 字重: Normal (400)
/// - 字距: 0
/// - 行高: 1.2
const TextStyle numberMedium = TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.w400,
  letterSpacing: 0,
  height: 1.2,
);

/// 小數值 (20pt)
///
/// 使用場景: 小型資料顯示
///
/// 特性:
/// - 字體大小: 20pt
/// - 字重: Medium (500)
/// - 字距: 0
/// - 行高: 1.4
const TextStyle numberSmall = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w500,
  letterSpacing: 0,
  height: 1.4,
);

// ============================================
// 文字行數限制 (Max Lines)
// ============================================

/// 單行文字
///
/// 使用場景：標題、標籤、狀態文字
const int maxLinesSingle = 1;

/// 雙行文字
///
/// 使用場景：描述文字、副標題
const int maxLinesDouble = 2;

/// 三行文字
///
/// 使用場景：較長描述、摘要文字
const int maxLinesTriple = 3;

// ============================================
// 數值格式化精度 (Decimal Precision)
// ============================================

/// 無小數位
///
/// 使用場景：整數顯示、百分比
const int decimalPrecisionNone = 0;

/// 一位小數
///
/// 使用場景：溫度、一般數值
const int decimalPrecisionLow = 1;

/// 兩位小數
///
/// 使用場景：電量 (kWh)、精確數值
const int decimalPrecisionHigh = 2;
