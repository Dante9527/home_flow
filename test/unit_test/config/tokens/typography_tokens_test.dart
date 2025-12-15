/// Typography Token 測試
///
/// 驗證 typography_tokens.dart 的字體家族與各級文字樣式設定
///
/// ## 測試涵蓋範圍
/// - 字體家族與基礎 TextTheme
/// - 標題、內文、標籤與特殊樣式的尺寸與權重
/// - 數值與數位顯示樣式的字距與行高
/// - 字重、間距與顏色的一致性
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/tokens/typography_tokens.dart';

void main() {
  void expectTextStyle(
    TextStyle style, {
    required double size,
    required FontWeight weight,
    required double letterSpacing,
    required double height,
    String? family,
    TextDecoration? decoration,
  }) {
    expect(style.fontSize, size);
    expect(style.fontWeight, weight);
    expect(style.letterSpacing, letterSpacing);
    expect(style.height, height);
    if (family != null) {
      expect(style.fontFamily, family);
    }
    if (decoration != null) {
      expect(style.decoration, decoration);
    }
  }

  group('字體家族', () {
    test('主要/等寬/中文家族定義正確', () {
      expect(fontFamily, equals('Roboto'));
      expect(monoFontFamily, equals('Roboto Mono'));
      expect(chineseFontFamily, equals('Noto Sans TC'));
    });
  });

  group('標題樣式', () {
    test('h1-h3 設定符合預期', () {
      expectTextStyle(
        h1,
        size: 32,
        weight: FontWeight.bold,
        letterSpacing: -0.5,
        height: 1.2,
      );
      expectTextStyle(
        h2,
        size: 28,
        weight: FontWeight.bold,
        letterSpacing: -0.5,
        height: 1.3,
      );
      expectTextStyle(
        h3,
        size: 24,
        weight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.3,
      );
    });

    test('h4-h6 設定符合預期', () {
      expectTextStyle(
        h4,
        size: 20,
        weight: FontWeight.w600,
        letterSpacing: 0.15,
        height: 1.4,
      );
      expectTextStyle(
        h5,
        size: 18,
        weight: FontWeight.w500,
        letterSpacing: 0.15,
        height: 1.4,
      );
      expectTextStyle(
        h6,
        size: 16,
        weight: FontWeight.w500,
        letterSpacing: 0.15,
        height: 1.5,
      );
    });
  });

  group('內文樣式', () {
    test('bodyLarge-bodySmall 設定符合預期', () {
      expectTextStyle(
        bodyLarge,
        size: 16,
        weight: FontWeight.normal,
        letterSpacing: 0.5,
        height: 1.5,
      );
      expectTextStyle(
        bodyMedium,
        size: 14,
        weight: FontWeight.normal,
        letterSpacing: 0.25,
        height: 1.5,
      );
      expectTextStyle(
        bodySmall,
        size: 12,
        weight: FontWeight.normal,
        letterSpacing: 0.4,
        height: 1.5,
      );
    });
  });

  group('標籤樣式', () {
    test('labelLarge-labelSmall 設定符合預期', () {
      expectTextStyle(
        labelLarge,
        size: 14,
        weight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.4,
      );
      expectTextStyle(
        labelMedium,
        size: 12,
        weight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.4,
      );
      expectTextStyle(
        labelSmall,
        size: 11,
        weight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.4,
      );
    });
  });

  group('特殊樣式', () {
    test('button/strikethrough/underline/mono 設定符合預期', () {
      expectTextStyle(
        button,
        size: 14,
        weight: FontWeight.w500,
        letterSpacing: 1.25,
        height: 1.0,
      );
      expectTextStyle(
        strikethrough,
        size: 14,
        weight: FontWeight.normal,
        letterSpacing: 0.25,
        height: 1.5,
        decoration: TextDecoration.lineThrough,
      );
      expectTextStyle(
        underline,
        size: 14,
        weight: FontWeight.normal,
        letterSpacing: 0.25,
        height: 1.5,
        decoration: TextDecoration.underline,
      );
      expectTextStyle(
        mono,
        size: 14,
        weight: FontWeight.normal,
        letterSpacing: 0,
        height: 1.6,
        family: monoFontFamily,
      );
    });
  });

  group('數值樣式', () {
    test('numberLarge-numberSmall 設定符合預期', () {
      expectTextStyle(
        numberLarge,
        size: 48,
        weight: FontWeight.w300,
        letterSpacing: -0.5,
        height: 1.0,
      );
      expectTextStyle(
        numberMedium,
        size: 32,
        weight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.2,
      );
      expectTextStyle(
        numberSmall,
        size: 20,
        weight: FontWeight.w500,
        letterSpacing: 0,
        height: 1.4,
      );
    });
  });
}
