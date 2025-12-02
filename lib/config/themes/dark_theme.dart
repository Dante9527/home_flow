/// 深色主題配置
///
/// 定義應用程式的深色主題色彩方案、Material 3 主題設定。
///
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_typography.dart';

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

    // 文字主題
    textTheme: TextTheme(
      displayLarge: h1.copyWith(color: darkTextPrimary),
      displayMedium: h2.copyWith(color: darkTextPrimary),
      displaySmall: h3.copyWith(color: darkTextPrimary),
      headlineLarge: h3.copyWith(color: darkTextPrimary),
      headlineMedium: h4.copyWith(color: darkTextPrimary),
      headlineSmall: h5.copyWith(color: darkTextPrimary),
      titleLarge: h4.copyWith(color: darkTextPrimary),
      titleMedium: h5.copyWith(color: darkTextPrimary),
      titleSmall: h6.copyWith(color: darkTextPrimary),
      bodyLarge: bodyLarge.copyWith(color: darkTextPrimary),
      bodyMedium: bodyMedium.copyWith(color: darkTextPrimary),
      bodySmall: bodySmall.copyWith(color: darkTextSecondary),
      labelLarge: labelLarge.copyWith(color: darkTextPrimary),
      labelMedium: labelMedium.copyWith(color: darkTextPrimary),
      labelSmall: labelSmall.copyWith(color: darkTextSecondary),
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
      elevation: 2,
      color: darkCard,
      surfaceTintColor: primaryLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(8),
    ),

    // ============================================
    // Button 主題
    // ============================================
    // Elevated Button
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 2,
        backgroundColor: primaryLight,
        foregroundColor: darkTextPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: button,
      ),
    ),

    // Filled Button
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryLight,
        foregroundColor: darkTextPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: button,
      ),
    ),

    // Outlined Button
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryLight,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: const BorderSide(color: primaryLight, width: 1.5),
        textStyle: button,
      ),
    ),

    // Text Button
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primaryLight,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: button,
      ),
    ),

    // ============================================
    // Input 主題
    // ============================================
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: darkDivider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: darkDivider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryLight, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: error, width: 2),
      ),
      labelStyle: bodyMedium.copyWith(color: darkTextSecondary),
      hintStyle: TextStyle(color: darkTextDisabled, fontSize: 14),
    ),

    // ============================================
    // Icon 主題
    // ============================================
    iconTheme: const IconThemeData(color: darkTextPrimary, size: 24),

    // ============================================
    // Floating Action Button 主題
    // ============================================
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 4,
      backgroundColor: primaryLight,
      foregroundColor: darkTextPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),

    // ============================================
    // Dialog 主題
    // ============================================
    dialogTheme: DialogThemeData(
      elevation: 8,
      backgroundColor: darkSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: h4.copyWith(color: darkTextPrimary),
      contentTextStyle: bodyMedium.copyWith(color: darkTextPrimary),
    ),

    // ============================================
    // BottomSheet 主題
    // ============================================
    bottomSheetTheme: const BottomSheetThemeData(
      elevation: 8,
      backgroundColor: darkSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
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
    // Chip 主題
    // ============================================
    chipTheme: ChipThemeData(
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelStyle: labelSmall.copyWith(color: darkTextPrimary),
      backgroundColor: darkBackground,
      selectedColor: primaryDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),

    // ============================================
    // Scaffold 背景色
    // ============================================
    scaffoldBackgroundColor: darkBackground,
  );
}
