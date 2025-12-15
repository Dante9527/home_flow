/// 共用主題元件配置測試
///
/// 驗證 theme_components.dart 中定義的共用元件樣式配置是否正確
///
/// ## 測試涵蓋範圍
/// - buildTextTheme 文字主題建立函數
/// - buildElevatedButtonStyle、buildFilledButtonStyle、buildOutlinedButtonStyle、buildTextButtonStyle 按鈕樣式函數
/// - buildInputBorder 輸入框邊框函數
/// - dialogShape、bottomSheetShape、cardShape、chipShape、buttonShape 共用形狀常數
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/themes/theme_components.dart';
import 'package:home_flow/config/tokens/elevation_tokens.dart';
import 'package:home_flow/config/tokens/radius_tokens.dart';
import 'package:home_flow/config/tokens/spacing_tokens.dart';
import 'package:home_flow/config/tokens/typography_tokens.dart';

void main() {
  group('theme_components', () {
    group('buildTextTheme', () {
      late TextTheme textTheme;
      const primaryColor = Colors.black;
      const secondaryColor = Colors.grey;

      setUp(() {
        textTheme = buildTextTheme(
          primaryColor: primaryColor,
          secondaryColor: secondaryColor,
        );
      });

      test('displayLarge 使用 h1 樣式並套用 primaryColor', () {
        expect(textTheme.displayLarge?.fontSize, h1.fontSize);
        expect(textTheme.displayLarge?.fontWeight, h1.fontWeight);
        expect(textTheme.displayLarge?.letterSpacing, h1.letterSpacing);
        expect(textTheme.displayLarge?.color, primaryColor);
      });

      test('displayMedium 使用 h2 樣式並套用 primaryColor', () {
        expect(textTheme.displayMedium?.fontSize, h2.fontSize);
        expect(textTheme.displayMedium?.fontWeight, h2.fontWeight);
        expect(textTheme.displayMedium?.letterSpacing, h2.letterSpacing);
        expect(textTheme.displayMedium?.color, primaryColor);
      });

      test('displaySmall 使用 h3 樣式並套用 primaryColor', () {
        expect(textTheme.displaySmall?.fontSize, h3.fontSize);
        expect(textTheme.displaySmall?.fontWeight, h3.fontWeight);
        expect(textTheme.displaySmall?.letterSpacing, h3.letterSpacing);
        expect(textTheme.displaySmall?.color, primaryColor);
      });

      test('headlineLarge 使用 h3 樣式並套用 primaryColor', () {
        expect(textTheme.headlineLarge?.fontSize, h3.fontSize);
        expect(textTheme.headlineLarge?.fontWeight, h3.fontWeight);
        expect(textTheme.headlineLarge?.color, primaryColor);
      });

      test('headlineMedium 使用 h4 樣式並套用 primaryColor', () {
        expect(textTheme.headlineMedium?.fontSize, h4.fontSize);
        expect(textTheme.headlineMedium?.fontWeight, h4.fontWeight);
        expect(textTheme.headlineMedium?.color, primaryColor);
      });

      test('headlineSmall 使用 h5 樣式並套用 primaryColor', () {
        expect(textTheme.headlineSmall?.fontSize, h5.fontSize);
        expect(textTheme.headlineSmall?.fontWeight, h5.fontWeight);
        expect(textTheme.headlineSmall?.color, primaryColor);
      });

      test('titleLarge 使用 h4 樣式並套用 primaryColor', () {
        expect(textTheme.titleLarge?.fontSize, h4.fontSize);
        expect(textTheme.titleLarge?.fontWeight, h4.fontWeight);
        expect(textTheme.titleLarge?.color, primaryColor);
      });

      test('titleMedium 使用 h5 樣式並套用 primaryColor', () {
        expect(textTheme.titleMedium?.fontSize, h5.fontSize);
        expect(textTheme.titleMedium?.fontWeight, h5.fontWeight);
        expect(textTheme.titleMedium?.color, primaryColor);
      });

      test('titleSmall 使用 h6 樣式並套用 primaryColor', () {
        expect(textTheme.titleSmall?.fontSize, h6.fontSize);
        expect(textTheme.titleSmall?.fontWeight, h6.fontWeight);
        expect(textTheme.titleSmall?.color, primaryColor);
      });

      test('bodyLarge 使用 bodyLarge 樣式並套用 primaryColor', () {
        expect(textTheme.bodyLarge?.fontSize, bodyLarge.fontSize);
        expect(textTheme.bodyLarge?.fontWeight, bodyLarge.fontWeight);
        expect(textTheme.bodyLarge?.color, primaryColor);
      });

      test('bodyMedium 使用 bodyMedium 樣式並套用 primaryColor', () {
        expect(textTheme.bodyMedium?.fontSize, bodyMedium.fontSize);
        expect(textTheme.bodyMedium?.fontWeight, bodyMedium.fontWeight);
        expect(textTheme.bodyMedium?.color, primaryColor);
      });

      test('bodySmall 使用 bodySmall 樣式並套用 secondaryColor', () {
        expect(textTheme.bodySmall?.fontSize, bodySmall.fontSize);
        expect(textTheme.bodySmall?.fontWeight, bodySmall.fontWeight);
        expect(textTheme.bodySmall?.color, secondaryColor);
      });

      test('labelLarge 使用 labelLarge 樣式並套用 primaryColor', () {
        expect(textTheme.labelLarge?.fontSize, labelLarge.fontSize);
        expect(textTheme.labelLarge?.fontWeight, labelLarge.fontWeight);
        expect(textTheme.labelLarge?.color, primaryColor);
      });

      test('labelMedium 使用 labelMedium 樣式並套用 primaryColor', () {
        expect(textTheme.labelMedium?.fontSize, labelMedium.fontSize);
        expect(textTheme.labelMedium?.fontWeight, labelMedium.fontWeight);
        expect(textTheme.labelMedium?.color, primaryColor);
      });

      test('labelSmall 使用 labelSmall 樣式並套用 secondaryColor', () {
        expect(textTheme.labelSmall?.fontSize, labelSmall.fontSize);
        expect(textTheme.labelSmall?.fontWeight, labelSmall.fontWeight);
        expect(textTheme.labelSmall?.color, secondaryColor);
      });
    });

    group('buildElevatedButtonStyle', () {
      test('不傳入顏色時建立預設樣式', () {
        final style = buildElevatedButtonStyle();

        expect(style.elevation?.resolve({}), elevationLow);
        expect(style.textStyle?.resolve({}), button);

        final padding = style.padding?.resolve({}) as EdgeInsets;
        expect(padding.left, buttonPaddingHorizontal);
        expect(padding.right, buttonPaddingHorizontal);
        expect(padding.top, buttonPaddingVertical);
        expect(padding.bottom, buttonPaddingVertical);

        final shape = style.shape?.resolve({}) as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(buttonRadius));
      });

      test('傳入顏色時正確套用', () {
        const backgroundColor = Colors.blue;
        const foregroundColor = Colors.white;

        final style = buildElevatedButtonStyle(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
        );

        expect(style.backgroundColor?.resolve({}), backgroundColor);
        expect(style.foregroundColor?.resolve({}), foregroundColor);
      });
    });

    group('buildFilledButtonStyle', () {
      test('不傳入顏色時建立預設樣式', () {
        final style = buildFilledButtonStyle();

        expect(style.textStyle?.resolve({}), button);

        final padding = style.padding?.resolve({}) as EdgeInsets;
        expect(padding.left, buttonPaddingHorizontal);
        expect(padding.right, buttonPaddingHorizontal);
        expect(padding.top, buttonPaddingVertical);
        expect(padding.bottom, buttonPaddingVertical);

        final shape = style.shape?.resolve({}) as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(buttonRadius));
      });

      test('傳入顏色時正確套用', () {
        const backgroundColor = Colors.green;
        const foregroundColor = Colors.black;

        final style = buildFilledButtonStyle(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
        );

        expect(style.backgroundColor?.resolve({}), backgroundColor);
        expect(style.foregroundColor?.resolve({}), foregroundColor);
      });
    });

    group('buildOutlinedButtonStyle', () {
      test('建立正確的邊框樣式', () {
        const borderColor = Colors.blue;

        final style = buildOutlinedButtonStyle(borderColor: borderColor);

        expect(style.textStyle?.resolve({}), button);

        final padding = style.padding?.resolve({}) as EdgeInsets;
        expect(padding.left, buttonPaddingHorizontal);
        expect(padding.right, buttonPaddingHorizontal);
        expect(padding.top, buttonPaddingVertical);
        expect(padding.bottom, buttonPaddingVertical);

        final shape = style.shape?.resolve({}) as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(buttonRadius));

        final side = style.side?.resolve({});
        expect(side?.color, borderColor);
        expect(side?.width, 1.5);
      });

      test('傳入 foregroundColor 時正確套用', () {
        const borderColor = Colors.blue;
        const foregroundColor = Colors.blue;

        final style = buildOutlinedButtonStyle(
          borderColor: borderColor,
          foregroundColor: foregroundColor,
        );

        expect(style.foregroundColor?.resolve({}), foregroundColor);
      });
    });

    group('buildTextButtonStyle', () {
      test('建立預設樣式', () {
        final style = buildTextButtonStyle();

        expect(style.textStyle?.resolve({}), button);

        final padding = style.padding?.resolve({}) as EdgeInsets;
        expect(padding.left, spacingBase);
        expect(padding.right, spacingBase);
        expect(padding.top, spacingSmall);
        expect(padding.bottom, spacingSmall);

        final shape = style.shape?.resolve({}) as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(buttonRadius));
      });

      test('傳入 foregroundColor 時正確套用', () {
        const foregroundColor = Colors.red;

        final style = buildTextButtonStyle(foregroundColor: foregroundColor);

        expect(style.foregroundColor?.resolve({}), foregroundColor);
      });
    });

    group('buildInputBorder', () {
      test('建立預設寬度的邊框', () {
        const borderColor = Colors.grey;

        final border = buildInputBorder(borderColor: borderColor);

        expect(border.borderRadius, BorderRadius.circular(inputRadius));
        expect(border.borderSide.color, borderColor);
        expect(border.borderSide.width, 1.0);
      });

      test('傳入自訂寬度時正確套用', () {
        const borderColor = Colors.blue;
        const customWidth = 2.0;

        final border = buildInputBorder(
          borderColor: borderColor,
          width: customWidth,
        );

        expect(border.borderSide.color, borderColor);
        expect(border.borderSide.width, customWidth);
      });
    });

    group('共用形狀常數', () {
      test('dialogShape 使用 dialogRadius 圓角', () {
        final shape = dialogShape as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(dialogRadius));
      });

      test('bottomSheetShape 僅頂部使用 bottomSheetRadius 圓角', () {
        final shape = bottomSheetShape as RoundedRectangleBorder;
        expect(
          shape.borderRadius,
          BorderRadius.vertical(top: Radius.circular(bottomSheetRadius)),
        );
      });

      test('cardShape 使用 cardRadius 圓角', () {
        final shape = cardShape as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(cardRadius));
      });

      test('chipShape 使用 chipRadius 圓角', () {
        final shape = chipShape as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(chipRadius));
      });

      test('buttonShape 使用 buttonRadius 圓角', () {
        final shape = buttonShape as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(buttonRadius));
      });
    });
  });
}
