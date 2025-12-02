/// 淺色主題配置
///
/// 定義應用程式的淺色主題色彩方案、Material 3 主題設定。
///
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// 淺色主題配置
///
/// 使用 Material 3 設計規範
ThemeData getLightTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.light,
    // 自定義色彩
    primary: primary,
    onPrimary: Colors.white,
    primaryContainer: primaryLight,
    onPrimaryContainer: primaryDark,
    secondary: secondary,
    onSecondary: Colors.white,
    secondaryContainer: secondaryLight,
    onSecondaryContainer: secondaryDark,
    tertiary: tertiary,
    onTertiary: Colors.white,
    error: error,
    onError: Colors.white,
    surface: lightSurface,
    onSurface: lightTextPrimary,
  ).copyWith(surfaceContainerHighest: lightCard);

  return ThemeData(
    // ============================================
    // 基礎配置
    // ============================================
    useMaterial3: true,
    brightness: Brightness.light,

    // ============================================
    // 色彩配置 (Material 3)
    // ============================================
    colorScheme: colorScheme,

    // ============================================
    // 字體配置
    // ============================================
    fontFamily: fontFamily,

    // 文字主題
    textTheme: const TextTheme(
      displayLarge: h1,
      displayMedium: h2,
      displaySmall: h3,
      headlineLarge: h3,
      headlineMedium: h4,
      headlineSmall: h5,
      titleLarge: h4,
      titleMedium: h5,
      titleSmall: h6,
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
      labelLarge: labelLarge,
      labelMedium: labelMedium,
      labelSmall: labelSmall,
    ),

    // ============================================
    // AppBar 主題
    // ============================================
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: lightSurface,
      foregroundColor: lightTextPrimary,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        color: lightTextPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: lightTextPrimary),
    ),

    // ============================================
    // Card 主題
    // ============================================
    cardTheme: CardThemeData(
      elevation: 2,
      color: lightCard,
      surfaceTintColor: primary,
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
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: button,
      ),
    ),

    // Filled Button
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: button,
      ),
    ),

    // Outlined Button
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: const BorderSide(color: primary, width: 1.5),
        textStyle: button,
      ),
    ),

    // Text Button
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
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
      fillColor: lightBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: lightDivider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: lightDivider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: error, width: 2),
      ),
      labelStyle: bodyMedium,
      hintStyle: TextStyle(color: lightTextSecondary, fontSize: 14),
    ),

    // ============================================
    // Icon 主題
    // ============================================
    iconTheme: const IconThemeData(color: lightTextPrimary, size: 24),

    // ============================================
    // Floating Action Button 主題
    // ============================================
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 4,
      backgroundColor: primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),

    // ============================================
    // Dialog 主題
    // ============================================
    dialogTheme: DialogThemeData(
      elevation: 8,
      backgroundColor: lightSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: h4.copyWith(color: lightTextPrimary),
      contentTextStyle: bodyMedium.copyWith(color: lightTextPrimary),
    ),

    // ============================================
    // BottomSheet 主題
    // ============================================
    bottomSheetTheme: const BottomSheetThemeData(
      elevation: 8,
      backgroundColor: lightSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),

    // ============================================
    // Divider 主題
    // ============================================
    dividerTheme: const DividerThemeData(
      color: lightDivider,
      thickness: 1,
      space: 1,
    ),

    // ============================================
    // Switch 主題
    // ============================================
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.selected)) {
          return primary;
        }
        return lightDivider;
      }),
      trackColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryLight;
        }
        return lightBackground;
      }),
    ),

    // ============================================
    // Slider 主題
    // ============================================
    sliderTheme: const SliderThemeData(
      activeTrackColor: primary,
      inactiveTrackColor: lightDivider,
      thumbColor: primary,
      overlayColor: focus,
    ),

    // ============================================
    // NavigationBar 主題 (Material 3)
    // ============================================
    navigationBarTheme: NavigationBarThemeData(
      elevation: 3,
      backgroundColor: lightSurface,
      indicatorColor: primaryLight,
      labelTextStyle: WidgetStateProperty.all(
        labelSmall.copyWith(color: lightTextPrimary),
      ),
    ),

    // ============================================
    // NavigationRail 主題
    // ============================================
    navigationRailTheme: NavigationRailThemeData(
      elevation: 0,
      backgroundColor: lightSurface,
      selectedIconTheme: const IconThemeData(color: primary),
      unselectedIconTheme: IconThemeData(color: lightTextSecondary),
      selectedLabelTextStyle: labelSmall.copyWith(color: primary),
      unselectedLabelTextStyle: labelSmall.copyWith(color: lightTextSecondary),
      indicatorColor: primaryLight,
    ),

    // ============================================
    // Chip 主題
    // ============================================
    chipTheme: ChipThemeData(
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelStyle: labelSmall,
      backgroundColor: lightBackground,
      selectedColor: primaryLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),

    // ============================================
    // Scaffold 背景色
    // ============================================
    scaffoldBackgroundColor: lightBackground,
  );
}
