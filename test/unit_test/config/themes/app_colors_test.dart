/// 色彩常數配置測試
///
/// 驗證 app_colors.dart 的主色、語意色與裝置狀態色定義。
///
/// ## 測試涵蓋範圍
/// - 主色系與語意色常數
/// - 設備狀態與主題配色組
/// - 特殊用途色、溫度與亮度色帶
/// - RGB 色彩預設值
///
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/themes/app_colors.dart';

void main() {
  group('主要色彩常數', () {
    test('主色定義正確', () {
      expect(primary, equals(const Color(0xFF2196F3)));
      expect(primaryDark, equals(const Color(0xFF1976D2)));
      expect(primaryLight, equals(const Color(0xFF90CAF9)));
    });

    test('次要色定義正確', () {
      expect(secondary, equals(const Color(0xFF4CAF50)));
      expect(secondaryDark, equals(const Color(0xFF388E3C)));
      expect(secondaryLight, equals(const Color(0xFF81C784)));
    });

    test('第三色定義正確', () {
      expect(tertiary, equals(const Color(0xFF9C27B0)));
      expect(tertiaryDark, equals(const Color(0xFF7B1FA2)));
      expect(tertiaryLight, equals(const Color(0xFFBA68C8)));
    });
  });

  group('語意色彩常數', () {
    test('語意色定義正確', () {
      expect(success, equals(const Color(0xFF4CAF50)));
      expect(warning, equals(const Color(0xFFFF9800)));
      expect(error, equals(const Color(0xFFF44336)));
      expect(info, equals(const Color(0xFF2196F3)));
    });
  });

  group('設備狀態色彩常數', () {
    test('設備狀態色定義正確', () {
      expect(deviceOnline, equals(const Color(0xFF4CAF50)));
      expect(deviceOffline, equals(const Color(0xFF9E9E9E)));
      expect(deviceError, equals(const Color(0xFFF44336)));
      expect(deviceWarning, equals(const Color(0xFFFF9800)));
      expect(deviceOn, equals(const Color(0xFFFFC107)));
      expect(deviceOff, equals(const Color(0xFF757575)));
    });
  });

  group('淺色主題色彩常數', () {
    test('淺色主題定義正確', () {
      expect(lightBackground, equals(const Color(0xFFFAFAFA)));
      expect(lightSurface, equals(const Color(0xFFFFFFFF)));
      expect(lightCard, equals(const Color(0xFFFFFFFF)));
      expect(lightDivider, equals(const Color(0xFFE0E0E0)));
      expect(lightTextPrimary, equals(const Color(0xFF212121)));
      expect(lightTextSecondary, equals(const Color(0xFF757575)));
      expect(lightTextDisabled, equals(const Color(0xFFBDBDBD)));
    });
  });

  group('深色主題色彩常數', () {
    test('深色主題定義正確', () {
      expect(darkBackground, equals(const Color(0xFF121212)));
      expect(darkSurface, equals(const Color(0xFF1E1E1E)));
      expect(darkCard, equals(const Color(0xFF2C2C2C)));
      expect(darkDivider, equals(const Color(0xFF373737)));
      expect(darkTextPrimary, equals(const Color(0xFFFFFFFF)));
      expect(darkTextSecondary, equals(const Color(0xFFB3B3B3)));
      expect(darkTextDisabled, equals(const Color(0xFF666666)));
    });
  });

  group('特殊用途色彩常數', () {
    test('特殊色彩定義正確', () {
      expect(overlay, equals(const Color(0x80000000)));
      expect(shadow, equals(const Color(0x40000000)));
      expect(highlight, equals(const Color(0x1FFFFFFF)));
      expect(focus, equals(const Color(0x1F2196F3)));
      expect(hover, equals(const Color(0x0A000000)));
    });
  });

  group('溫度色彩常數', () {
    test('溫度色彩定義正確', () {
      expect(temperatureCold, equals(const Color(0xFF2196F3)));
      expect(temperatureCool, equals(const Color(0xFF00BCD4)));
      expect(temperatureComfortable, equals(const Color(0xFF4CAF50)));
      expect(temperatureWarm, equals(const Color(0xFFFF9800)));
      expect(temperatureHot, equals(const Color(0xFFF44336)));
    });
  });

  group('亮度色彩常數', () {
    test('亮度色彩定義正確', () {
      expect(brightnessDark, equals(const Color(0xFF424242)));
      expect(brightnessDim, equals(const Color(0xFF757575)));
      expect(brightnessMedium, equals(const Color(0xFFBDBDBD)));
      expect(brightnessBright, equals(const Color(0xFFEEEEEE)));
      expect(brightnessMax, equals(const Color(0xFFFFFFFF)));
    });
  });

  group('RGB 色彩常數', () {
    test('RGB 色彩定義正確', () {
      expect(red, equals(const Color(0xFFF44336)));
      expect(green, equals(const Color(0xFF4CAF50)));
      expect(blue, equals(const Color(0xFF2196F3)));
      expect(yellow, equals(const Color(0xFFFFC107)));
      expect(cyan, equals(const Color(0xFF00BCD4)));
      expect(magenta, equals(const Color(0xFFE91E63)));
      expect(white, equals(const Color(0xFFFFFFFF)));
    });
  });
}
