/// 字體工具與 TextStyle 擴展測試
///
/// 驗證響應式字體計算與 TextStyleExtensions 行為。
///
/// ## 測試涵蓋範圍
/// - getResponsiveFontSize 依螢幕寬度調整字級
/// - TextStyleExtensions 的粗體、斜體、字色與字級設定
/// - 響應式字級、行高與字距的驗證與錯誤處理
///
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/utils/ui/typography_utils.dart';

void main() {
  group('getResponsiveFontSize', () {
    Future<double> pumpAndGetSize(
      WidgetTester tester, {
      required double width,
      required double baseSize,
    }) async {
      double? result;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: Size(width, 800)),
            child: Builder(
              builder: (context) {
                result = getResponsiveFontSize(context, baseSize);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      return result!;
    }

    testWidgets('手機寬度返回 baseSize × 0.9', (tester) async {
      final size = await pumpAndGetSize(tester, width: 500, baseSize: 20);
      expect(size, 18.0);
    });

    testWidgets('平板寬度返回 baseSize', (tester) async {
      final size = await pumpAndGetSize(tester, width: 800, baseSize: 16);
      expect(size, 16.0);
    });

    testWidgets('桌面寬度返回 baseSize × 1.1', (tester) async {
      final size = await pumpAndGetSize(tester, width: 1200, baseSize: 20);
      expect(size, 22.0);
    });

    testWidgets('baseSize 非正數時拋出 ArgumentError', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(500, 800)),
            child: Builder(
              builder: (context) {
                expect(
                  () => getResponsiveFontSize(context, 0),
                  throwsArgumentError,
                );
                expect(
                  () => getResponsiveFontSize(context, -4),
                  throwsArgumentError,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
    });
  });

  group('TextStyleExtensions', () {
    const baseStyle = TextStyle(fontSize: 16);

    test('bold 設置粗體', () {
      expect(baseStyle.bold.fontWeight, FontWeight.bold);
    });

    test('italic 設置斜體', () {
      expect(baseStyle.italic.fontStyle, FontStyle.italic);
    });

    test('colored 設置文字顏色', () {
      final coloredStyle = baseStyle.colored(Colors.red);
      expect(coloredStyle.color, Colors.red);
    });

    test('sized 設置字體大小', () {
      final sizedStyle = baseStyle.sized(18);
      expect(sizedStyle.fontSize, 18);
    });

    test('sized 遇到非正數時拋出 ArgumentError', () {
      expect(() => baseStyle.sized(0), throwsArgumentError);
      expect(() => baseStyle.sized(-2), throwsArgumentError);
    });

    testWidgets('responsive 依螢幕寬度調整 fontSize', (tester) async {
      late TextStyle mobileStyle;
      late TextStyle desktopStyle;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(500, 800)),
            child: Builder(
              builder: (context) {
                mobileStyle = baseStyle.responsive(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(1300, 800)),
            child: Builder(
              builder: (context) {
                desktopStyle = baseStyle.responsive(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(mobileStyle.fontSize, 14.4);
      expect(desktopStyle.fontSize, 17.6);
    });

    testWidgets('responsive 在未指定 fontSize 時使用 14.0 為基準', (tester) async {
      const styleWithoutSize = TextStyle();
      late TextStyle responsiveStyle;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(1100, 800)),
            child: Builder(
              builder: (context) {
                responsiveStyle = styleWithoutSize.responsive(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(responsiveStyle.fontSize, closeTo(15.4, 0.0001));
    });
  });
}
