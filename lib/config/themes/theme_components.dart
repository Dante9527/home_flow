/// 共用主題元件配置
///
/// 定義淺色和深色主題共用的元件樣式配置，減少重複程式碼
library;

import 'package:flutter/material.dart';

import '../tokens/ui_tokens.dart';

// ============================================
// 共用 TextTheme 映射
// ============================================

/// 建立基礎文字主題映射
///
/// 參數:
/// - [primaryColor] 主要文字顏色
/// - [secondaryColor] 次要文字顏色
///
/// 返回:
/// - 配置好的 [TextTheme] 物件
TextTheme buildTextTheme({
  required Color primaryColor,
  required Color secondaryColor,
}) {
  return TextTheme(
    displayLarge: h1.copyWith(color: primaryColor),
    displayMedium: h2.copyWith(color: primaryColor),
    displaySmall: h3.copyWith(color: primaryColor),
    headlineLarge: h3.copyWith(color: primaryColor),
    headlineMedium: h4.copyWith(color: primaryColor),
    headlineSmall: h5.copyWith(color: primaryColor),
    titleLarge: h4.copyWith(color: primaryColor),
    titleMedium: h5.copyWith(color: primaryColor),
    titleSmall: h6.copyWith(color: primaryColor),
    bodyLarge: bodyLarge.copyWith(color: primaryColor),
    bodyMedium: bodyMedium.copyWith(color: primaryColor),
    bodySmall: bodySmall.copyWith(color: secondaryColor),
    labelLarge: labelLarge.copyWith(color: primaryColor),
    labelMedium: labelMedium.copyWith(color: primaryColor),
    labelSmall: labelSmall.copyWith(color: secondaryColor),
  );
}

// ============================================
// 共用按鈕樣式
// ============================================

/// 建立共用的 ElevatedButton 樣式
///
/// 參數:
/// - [backgroundColor] 背景顏色（可選）
/// - [foregroundColor] 前景顏色（可選）
///
/// 返回:
/// - 配置好的 [ButtonStyle] 物件
ButtonStyle buildElevatedButtonStyle({
  Color? backgroundColor,
  Color? foregroundColor,
}) {
  return ElevatedButton.styleFrom(
    elevation: elevationLow,
    backgroundColor: backgroundColor,
    foregroundColor: foregroundColor,
    padding: const EdgeInsets.symmetric(
      horizontal: buttonPaddingHorizontal,
      vertical: buttonPaddingVertical,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(buttonRadius),
    ),
    textStyle: button,
  );
}

/// 建立共用的 FilledButton 樣式
///
/// 參數:
/// - [backgroundColor] 背景顏色（可選）
/// - [foregroundColor] 前景顏色（可選）
///
/// 返回:
/// - 配置好的 [ButtonStyle] 物件
ButtonStyle buildFilledButtonStyle({
  Color? backgroundColor,
  Color? foregroundColor,
}) {
  return FilledButton.styleFrom(
    backgroundColor: backgroundColor,
    foregroundColor: foregroundColor,
    padding: const EdgeInsets.symmetric(
      horizontal: buttonPaddingHorizontal,
      vertical: buttonPaddingVertical,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(buttonRadius),
    ),
    textStyle: button,
  );
}

/// 建立共用的 OutlinedButton 樣式
///
/// 參數:
/// - [borderColor] 邊框顏色
/// - [foregroundColor] 前景顏色（可選）
///
/// 返回:
/// - 配置好的 [ButtonStyle] 物件
ButtonStyle buildOutlinedButtonStyle({
  required Color borderColor,
  Color? foregroundColor,
}) {
  return OutlinedButton.styleFrom(
    foregroundColor: foregroundColor,
    padding: const EdgeInsets.symmetric(
      horizontal: buttonPaddingHorizontal,
      vertical: buttonPaddingVertical,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(buttonRadius),
    ),
    side: BorderSide(color: borderColor, width: 1.5),
    textStyle: button,
  );
}

/// 建立共用的 TextButton 樣式
///
/// 參數:
/// - [foregroundColor] 前景顏色（可選）
///
/// 返回:
/// - 配置好的 [ButtonStyle] 物件
ButtonStyle buildTextButtonStyle({Color? foregroundColor}) {
  return TextButton.styleFrom(
    foregroundColor: foregroundColor,
    padding: const EdgeInsets.symmetric(
      horizontal: spacingBase,
      vertical: spacingSmall,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(buttonRadius),
    ),
    textStyle: button,
  );
}

// ============================================
// 共用輸入框樣式
// ============================================

/// 建立共用的輸入框邊框
///
/// 參數:
/// - [borderColor] 邊框顏色
/// - [width] 邊框寬度（預設 1.0）
///
/// 返回:
/// - 配置好的 [OutlineInputBorder] 物件
OutlineInputBorder buildInputBorder({
  required Color borderColor,
  double width = 1.0,
}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(inputRadius),
    borderSide: BorderSide(color: borderColor, width: width),
  );
}

// ============================================
// 共用形狀常數
// ============================================

/// 共用的 Dialog 圓角形狀
final ShapeBorder dialogShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(dialogRadius),
);

/// 共用的 BottomSheet 圓角形狀
final ShapeBorder bottomSheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(bottomSheetRadius)),
);

/// 共用的卡片圓角形狀
final ShapeBorder cardShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(cardRadius),
);

/// 共用的 Chip 圓角形狀
final OutlinedBorder chipShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(chipRadius),
);

/// 共用的按鈕圓角形狀
final ShapeBorder buttonShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(buttonRadius),
);
