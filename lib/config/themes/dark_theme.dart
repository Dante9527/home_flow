/// 深色主題配置
///
/// 定義應用程式的深色主題色彩方案、Material 3 主題設定
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/ui_tokens.dart';
import 'theme_components.dart';

/// 深色主題配置
///
/// 使用 Material 3 設計規範
ThemeData getDarkTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.dark,
    // 自定義色彩
    primary: primaryLight,
    onPrimary: darkTextPrimary,
    primaryContainer: primaryDark,
    onPrimaryContainer: primaryLight,
    secondary: secondaryLight,
    onSecondary: darkTextPrimary,
    secondaryContainer: secondaryDark,
    onSecondaryContainer: secondaryLight,
    tertiary: tertiaryLight,
    onTertiary: darkTextPrimary,
    error: error,
    onError: darkTextPrimary,
    surface: darkSurface,
    onSurface: darkTextPrimary,
  ).copyWith(surfaceContainerHighest: darkCard);

  return ThemeData(
    // ============================================
    // 基礎配置
    // ============================================
    useMaterial3: true,
    brightness: Brightness.dark,

    // ============================================
    // 色彩配置 (Material 3)
    // ============================================
    colorScheme: colorScheme,

    // ============================================
    // 字體配置
    // ============================================
    fontFamily: fontFamily,

    // 文字主題 (使用共用元件)
    textTheme: buildTextTheme(
      primaryColor: darkTextPrimary,
      secondaryColor: darkTextSecondary,
    ),

    // ============================================
    // AppBar 主題
    // ============================================
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: darkSurface,
      foregroundColor: darkTextPrimary,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: TextStyle(
        color: darkTextPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: darkTextPrimary),
    ),

    // ============================================
    // Card 主題
    // ============================================
    cardTheme: CardThemeData(
      elevation: cardElevation,
      color: darkCard,
      surfaceTintColor: primaryLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      margin: const EdgeInsets.all(spacingSmall),
    ),

    // ============================================
    // Button 主題 (使用共用元件)
    // ============================================
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: buildElevatedButtonStyle(
        backgroundColor: primaryLight,
        foregroundColor: darkTextPrimary,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: buildFilledButtonStyle(
        backgroundColor: primaryLight,
        foregroundColor: darkTextPrimary,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: buildOutlinedButtonStyle(
        borderColor: primaryLight,
        foregroundColor: primaryLight,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: buildTextButtonStyle(foregroundColor: primaryLight),
    ),

    // ============================================
    // Input 主題 (使用共用元件)
    // ============================================
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkBackground,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingBase,
        vertical: spacingMedium,
      ),
      border: buildInputBorder(borderColor: darkDivider),
      enabledBorder: buildInputBorder(borderColor: darkDivider),
      focusedBorder: buildInputBorder(borderColor: primaryLight, width: 2),
      errorBorder: buildInputBorder(borderColor: error),
      focusedErrorBorder: buildInputBorder(borderColor: error, width: 2),
      labelStyle: bodyMedium.copyWith(color: darkTextSecondary),
      hintStyle: TextStyle(color: darkTextDisabled, fontSize: 14),
    ),

    // ============================================
    // Icon 主題
    // ============================================
    iconTheme: const IconThemeData(color: darkTextPrimary, size: iconLarge),

    // ============================================
    // Floating Action Button 主題
    // ============================================
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: fabElevation,
      backgroundColor: primaryLight,
      foregroundColor: darkTextPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(dialogRadius),
      ),
    ),

    // ============================================
    // Dialog 主題 (使用共用元件)
    // ============================================
    dialogTheme: DialogThemeData(
      elevation: dialogElevation,
      backgroundColor: darkSurface,
      shape: dialogShape,
      titleTextStyle: h4.copyWith(color: darkTextPrimary),
      contentTextStyle: bodyMedium.copyWith(color: darkTextPrimary),
    ),

    // ============================================
    // BottomSheet 主題 (使用共用元件)
    // ============================================
    bottomSheetTheme: BottomSheetThemeData(
      elevation: bottomSheetElevation,
      backgroundColor: darkSurface,
      shape: bottomSheetShape,
    ),

    // ============================================
    // Divider 主題
    // ============================================
    dividerTheme: const DividerThemeData(
      color: darkDivider,
      thickness: 1,
      space: 1,
    ),

    // ============================================
    // Switch 主題
    // ============================================
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryLight;
        }
        return darkDivider;
      }),
      trackColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryDark;
        }
        return darkBackground;
      }),
    ),

    // ============================================
    // Slider 主題
    // ============================================
    sliderTheme: const SliderThemeData(
      activeTrackColor: primaryLight,
      inactiveTrackColor: darkDivider,
      thumbColor: primaryLight,
      overlayColor: focus,
    ),

    // ============================================
    // NavigationBar 主題 (Material 3)
    // ============================================
    navigationBarTheme: NavigationBarThemeData(
      elevation: 3,
      backgroundColor: darkSurface,
      indicatorColor: primaryDark,
      labelTextStyle: WidgetStateProperty.all(
        labelSmall.copyWith(color: darkTextPrimary),
      ),
    ),

    // ============================================
    // NavigationRail 主題
    // ============================================
    navigationRailTheme: NavigationRailThemeData(
      elevation: 0,
      backgroundColor: darkSurface,
      selectedIconTheme: const IconThemeData(color: primaryLight),
      unselectedIconTheme: IconThemeData(color: darkTextSecondary),
      selectedLabelTextStyle: labelSmall.copyWith(color: primaryLight),
      unselectedLabelTextStyle: labelSmall.copyWith(color: darkTextSecondary),
      indicatorColor: primaryDark,
    ),

    // ============================================
    // Chip 主題 (使用共用元件)
    // ============================================
    chipTheme: ChipThemeData(
      elevation: elevationNone,
      padding: const EdgeInsets.symmetric(
        horizontal: spacingMedium,
        vertical: spacingSmall,
      ),
      labelStyle: labelSmall.copyWith(color: darkTextPrimary),
      backgroundColor: darkBackground,
      selectedColor: primaryDark,
      shape: chipShape,
    ),

    // ============================================
    // Scaffold 背景色
    // ============================================
    scaffoldBackgroundColor: darkBackground,
  );
}
