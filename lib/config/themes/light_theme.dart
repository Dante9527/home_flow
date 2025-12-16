/// 淺色主題配置
///
/// 定義應用程式的淺色主題色彩方案、Material 3 主題設定
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/ui_tokens.dart';
import 'theme_components.dart';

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
      elevation: cardElevation,
      color: lightCard,
      surfaceTintColor: primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      margin: const EdgeInsets.all(spacingSmall),
    ),

    // ============================================
    // Button 主題 (使用共用元件)
    // ============================================
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: buildElevatedButtonStyle(),
    ),
    filledButtonTheme: FilledButtonThemeData(style: buildFilledButtonStyle()),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: buildOutlinedButtonStyle(borderColor: primary),
    ),
    textButtonTheme: TextButtonThemeData(style: buildTextButtonStyle()),

    // ============================================
    // Input 主題 (使用共用元件)
    // ============================================
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: lightBackground,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingBase,
        vertical: spacingMedium,
      ),
      border: buildInputBorder(borderColor: lightDivider),
      enabledBorder: buildInputBorder(borderColor: lightDivider),
      focusedBorder: buildInputBorder(borderColor: primary, width: 2),
      errorBorder: buildInputBorder(borderColor: error),
      focusedErrorBorder: buildInputBorder(borderColor: error, width: 2),
      labelStyle: bodyMedium,
      hintStyle: TextStyle(color: lightTextSecondary, fontSize: 14),
    ),

    // ============================================
    // Icon 主題
    // ============================================
    iconTheme: const IconThemeData(color: lightTextPrimary, size: iconLarge),

    // ============================================
    // Floating Action Button 主題
    // ============================================
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: fabElevation,
      backgroundColor: primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(dialogRadius),
      ),
    ),

    // ============================================
    // Dialog 主題 (使用共用元件)
    // ============================================
    dialogTheme: DialogThemeData(
      elevation: dialogElevation,
      backgroundColor: lightSurface,
      shape: dialogShape,
      titleTextStyle: h4.copyWith(color: lightTextPrimary),
      contentTextStyle: bodyMedium.copyWith(color: lightTextPrimary),
    ),

    // ============================================
    // BottomSheet 主題 (使用共用元件)
    // ============================================
    bottomSheetTheme: BottomSheetThemeData(
      elevation: bottomSheetElevation,
      backgroundColor: lightSurface,
      shape: bottomSheetShape,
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
    // Chip 主題 (使用共用元件)
    // ============================================
    chipTheme: ChipThemeData(
      elevation: elevationNone,
      padding: const EdgeInsets.symmetric(
        horizontal: spacingMedium,
        vertical: spacingSmall,
      ),
      labelStyle: labelSmall.copyWith(color: lightTextPrimary),
      backgroundColor: lightBackground,
      selectedColor: primaryLight,
      shape: chipShape,
    ),

    // ============================================
    // Scaffold 背景色
    // ============================================
    scaffoldBackgroundColor: lightBackground,
  );
}
