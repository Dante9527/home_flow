/// 淺色主題配置測試
///
/// 驗證 getLightTheme() 產生的 ThemeData 是否符合設計要求。
///
/// ## 測試涵蓋範圍
/// - Material3 淺色模式與字體家族設定
/// - ColorScheme 主色/背景/容器/文字顏色映射
/// - AppBar、FAB、Scaffold 及 Navigation 元件的配色
/// - Switch、Slider 等控制元件的狀態顏色
///
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/themes/app_colors.dart';
import 'package:home_flow/config/themes/app_typography.dart';
import 'package:home_flow/config/themes/light_theme.dart';

void main() {
  group('淺色主題', () {
    test('基本設定為淺色 Material3', () {
      final theme = getLightTheme();

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.textTheme.bodyMedium?.fontFamily, fontFamily);
    });

    test('色彩配置符合定義', () {
      final theme = getLightTheme();
      final scheme = theme.colorScheme;

      expect(scheme.primary, primary);
      expect(scheme.onPrimary, Colors.white);
      expect(scheme.primaryContainer, primaryLight);
      expect(scheme.onPrimaryContainer, primaryDark);
      expect(scheme.secondary, secondary);
      expect(scheme.onSecondary, Colors.white);
      expect(scheme.surface, lightSurface);
      expect(scheme.onSurface, lightTextPrimary);
      expect(scheme.surfaceContainerHighest, lightCard);
    });

    test('文字主題沿用定義樣式', () {
      final theme = getLightTheme();
      final textTheme = theme.textTheme;

      expect(textTheme.displayLarge?.fontSize, h1.fontSize);
      expect(textTheme.displayLarge?.fontWeight, h1.fontWeight);
      expect(textTheme.headlineMedium?.fontSize, h4.fontSize);
      expect(textTheme.headlineMedium?.fontWeight, h4.fontWeight);
      expect(textTheme.bodyMedium?.fontSize, bodyMedium.fontSize);
      expect(textTheme.bodyMedium?.fontWeight, bodyMedium.fontWeight);
      expect(textTheme.labelSmall?.fontSize, labelSmall.fontSize);
      expect(textTheme.labelSmall?.fontWeight, labelSmall.fontWeight);
    });

    test('AppBar、FAB 與 Scaffold 主色正確', () {
      final theme = getLightTheme();

      expect(theme.appBarTheme.backgroundColor, lightSurface);
      expect(theme.appBarTheme.foregroundColor, lightTextPrimary);
      expect(theme.appBarTheme.systemOverlayStyle, SystemUiOverlayStyle.dark);
      expect(theme.floatingActionButtonTheme.backgroundColor, primary);
      expect(theme.floatingActionButtonTheme.foregroundColor, Colors.white);
      expect(theme.scaffoldBackgroundColor, lightBackground);
    });

    test('Switch 與 Slider 主題顏色符合狀態', () {
      final theme = getLightTheme();
      final switchTheme = theme.switchTheme;
      final selectedState = {WidgetState.selected};
      final normalState = <WidgetState>{};

      expect(switchTheme.thumbColor?.resolve(selectedState), primary);
      expect(switchTheme.thumbColor?.resolve(normalState), lightDivider);
      expect(switchTheme.trackColor?.resolve(selectedState), primaryLight);
      expect(switchTheme.trackColor?.resolve(normalState), lightBackground);

      final sliderTheme = theme.sliderTheme;
      expect(sliderTheme.activeTrackColor, primary);
      expect(sliderTheme.inactiveTrackColor, lightDivider);
      expect(sliderTheme.thumbColor, primary);
      expect(sliderTheme.overlayColor, focus);
    });

    test('NavigationBar 與 NavigationRail 配色正確', () {
      final theme = getLightTheme();

      expect(theme.navigationBarTheme.backgroundColor, lightSurface);
      expect(theme.navigationBarTheme.indicatorColor, primaryLight);
      expect(
        theme.navigationBarTheme.labelTextStyle
            ?.resolve(<WidgetState>{})
            ?.color,
        lightTextPrimary,
      );

      expect(theme.navigationRailTheme.backgroundColor, lightSurface);
      expect(theme.navigationRailTheme.indicatorColor, primaryLight);
      expect(theme.navigationRailTheme.selectedIconTheme?.color, primary);
      expect(
        theme.navigationRailTheme.unselectedIconTheme?.color,
        lightTextSecondary,
      );
    });
  });
}
