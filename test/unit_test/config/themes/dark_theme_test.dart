/// 深色主題配置測試
///
/// 驗證 getDarkTheme() 產生的 ThemeData 是否符合設計要求。
///
/// ## 測試涵蓋範圍
/// - Material3 深色模式與字體家族設定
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
import 'package:home_flow/config/themes/dark_theme.dart';

void main() {
  group('深色主題', () {
    test('基本設定為深色 Material3', () {
      final theme = getDarkTheme();

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.textTheme.bodyMedium?.fontFamily, fontFamily);
    });

    test('色彩配置符合定義', () {
      final theme = getDarkTheme();
      final scheme = theme.colorScheme;

      expect(scheme.primary, primaryLight);
      expect(scheme.onPrimary, darkTextPrimary);
      expect(scheme.primaryContainer, primaryDark);
      expect(scheme.secondary, secondaryLight);
      expect(scheme.onSecondary, darkTextPrimary);
      expect(scheme.surface, darkSurface);
      expect(scheme.onSurface, darkTextPrimary);
      expect(scheme.surfaceContainerHighest, darkCard);
    });

    test('文字主題套用深色文字顏色', () {
      final theme = getDarkTheme();
      final textTheme = theme.textTheme;

      expect(textTheme.displayLarge?.color, darkTextPrimary);
      expect(textTheme.headlineSmall?.color, darkTextPrimary);
      expect(textTheme.bodySmall?.color, darkTextSecondary);
      expect(textTheme.labelSmall?.color, darkTextSecondary);
    });

    test('AppBar、FAB 與 Scaffold 主色正確', () {
      final theme = getDarkTheme();

      expect(theme.appBarTheme.backgroundColor, darkSurface);
      expect(theme.appBarTheme.foregroundColor, darkTextPrimary);
      expect(theme.appBarTheme.systemOverlayStyle, SystemUiOverlayStyle.light);
      expect(theme.floatingActionButtonTheme.backgroundColor, primaryLight);
      expect(theme.floatingActionButtonTheme.foregroundColor, darkTextPrimary);
      expect(theme.scaffoldBackgroundColor, darkBackground);
    });

    test('Switch 與 Slider 主題顏色符合狀態', () {
      final theme = getDarkTheme();
      final switchTheme = theme.switchTheme;
      final selectedState = {WidgetState.selected};
      final normalState = <WidgetState>{};

      expect(switchTheme.thumbColor?.resolve(selectedState), primaryLight);
      expect(switchTheme.thumbColor?.resolve(normalState), darkDivider);
      expect(switchTheme.trackColor?.resolve(selectedState), primaryDark);
      expect(switchTheme.trackColor?.resolve(normalState), darkBackground);

      final sliderTheme = theme.sliderTheme;
      expect(sliderTheme.activeTrackColor, primaryLight);
      expect(sliderTheme.inactiveTrackColor, darkDivider);
      expect(sliderTheme.thumbColor, primaryLight);
      expect(sliderTheme.overlayColor, focus);
    });

    test('NavigationBar 與 NavigationRail 配色正確', () {
      final theme = getDarkTheme();

      expect(theme.navigationBarTheme.backgroundColor, darkSurface);
      expect(theme.navigationBarTheme.indicatorColor, primaryDark);
      expect(
        theme.navigationBarTheme.labelTextStyle
            ?.resolve(<WidgetState>{})
            ?.color,
        darkTextPrimary,
      );

      expect(theme.navigationRailTheme.backgroundColor, darkSurface);
      expect(theme.navigationRailTheme.indicatorColor, primaryDark);
      expect(theme.navigationRailTheme.selectedIconTheme?.color, primaryLight);
      expect(
        theme.navigationRailTheme.unselectedIconTheme?.color,
        darkTextSecondary,
      );
    });
  });
}
