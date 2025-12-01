/// 字體工具函數
///
/// 提供響應式字體大小計算和 TextStyle 擴展方法。
library;

import 'package:flutter/material.dart';

// ============================================
// 響應式字體工具
// ============================================

/// 獲取響應式字體大小。
///
/// 根據螢幕寬度自動調整字體大小:
/// - 手機 (< 600px): baseSize × 0.9
/// - 平板 (600-1024px): baseSize × 1.0
/// - 桌面 (≥ 1024px): baseSize × 1.1
///
/// 參數:
/// - [context] BuildContext,用於獲取螢幕寬度
/// - [baseSize] 基礎字體大小,必須為正數
///
/// 返回計算後的響應式字體大小。
///
/// 拋出:
/// - [ArgumentError] 如果 baseSize 不是正數
///
/// 範例:
/// ```dart
/// final size = getResponsiveFontSize(context, 16.0);
/// // 在平板上返回 16.0
/// // 在手機上返回 14.4
/// // 在桌面上返回 17.6
/// ```
double getResponsiveFontSize(BuildContext context, double baseSize) {
  if (baseSize <= 0) {
    throw ArgumentError('baseSize must be positive, got: $baseSize');
  }

  final width = MediaQuery.of(context).size.width;

  // 手機(< 600)
  if (width < 600) return baseSize * 0.9;

  // 平板(600 - 1024)
  if (width < 1024) return baseSize;

  // 桌面(>= 1024)
  return baseSize * 1.1;
}

// ============================================
// TextStyle Extension
// ============================================

/// TextStyle 擴展方法,提供流暢的樣式鏈式調用。
///
/// 允許使用簡潔的語法修改 TextStyle:
/// ```dart
/// final style = bodyMedium.bold.colored(Colors.red).sized(18);
/// ```
extension TextStyleExtensions on TextStyle {
  /// 返回加粗版本的樣式。
  ///
  /// 將 fontWeight 設為 [FontWeight.bold]。
  ///
  /// 範例:
  /// ```dart
  /// final boldStyle = bodyMedium.bold;
  /// ```
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);

  /// 返回斜體版本的樣式。
  ///
  /// 將 fontStyle 設為 [FontStyle.italic]。
  ///
  /// 範例:
  /// ```dart
  /// final italicStyle = bodyMedium.italic;
  /// ```
  TextStyle get italic => copyWith(fontStyle: FontStyle.italic);

  /// 返回帶顏色的樣式。
  ///
  /// 參數:
  /// - [color] 文字顏色
  ///
  /// 返回帶指定顏色的新樣式。
  ///
  /// 範例:
  /// ```dart
  /// final redStyle = bodyMedium.colored(Colors.red);
  /// ```
  TextStyle colored(Color color) => copyWith(color: color);

  /// 返回特定字體大小的樣式。
  ///
  /// 參數:
  /// - [size] 字體大小,必須為正數
  ///
  /// 返回修改字體大小後的新樣式。
  ///
  /// 拋出:
  /// - [ArgumentError] 如果 size 不是正數
  ///
  /// 範例:
  /// ```dart
  /// final largeStyle = bodyMedium.sized(18.0);
  /// ```
  TextStyle sized(double size) {
    if (size <= 0) {
      throw ArgumentError('size must be positive, got: $size');
    }

    return copyWith(fontSize: size);
  }

  /// 返回響應式調整後的樣式。
  ///
  /// 根據螢幕寬度自動調整字體大小,使用 [getResponsiveFontSize] 計算。
  ///
  /// 參數:
  /// - [context] BuildContext,用於獲取螢幕寬度
  ///
  /// 返回響應式調整後的新樣式。如果原樣式沒有指定 fontSize,則使用 14.0 作為預設值。
  ///
  /// 範例:
  /// ```dart
  /// final responsiveStyle = bodyMedium.responsive(context);
  /// ```
  TextStyle responsive(BuildContext context) {
    final baseFontSize = fontSize ?? 14.0;
    final responsiveFontSize = getResponsiveFontSize(context, baseFontSize);

    return copyWith(fontSize: responsiveFontSize);
  }
}
