/// ResponsiveBuilder Widget 測試
///
/// 測試響應式建構器的渲染行為，包括:
/// - 不同設備尺寸的佈局選擇
/// - Fallback 行為（當 tablet/desktop 為 null 時）
/// - 斷點邊界測試
/// - responsiveValue 函數測試
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/responsive/screen_sizes.dart';
import 'package:home_flow/ui/shared/responsive_builder.dart';

import '../../helpers/test_app.dart';

void main() {
  group('ResponsiveBuilder', () {
    // 用於識別不同 builder 渲染結果的 Key
    const mobileKey = Key('mobile');
    const tabletKey = Key('tablet');
    const desktopKey = Key('desktop');

    /// 建立測試 Widget
    Widget createTestWidget({
      required Size screenSize,
      Widget Function(BuildContext)? tablet,
      Widget Function(BuildContext)? desktop,
    }) {
      return TestApp(
        screenSize: screenSize,
        child: Scaffold(
          body: ResponsiveBuilder(
            mobile: (context) => Container(key: mobileKey),
            tablet: tablet,
            desktop: desktop,
          ),
        ),
      );
    }

    group('基本渲染測試', () {
      testWidgets('手機尺寸應渲染 mobile builder', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: galaxyS21, // 360x800
            tablet: (context) => Container(key: tabletKey),
            desktop: (context) => Container(key: desktopKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(mobileKey), findsOneWidget);
        expect(find.byKey(tabletKey), findsNothing);
        expect(find.byKey(desktopKey), findsNothing);
      });

      testWidgets('平板尺寸應渲染 tablet builder', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: iPadPro12_9, // 1024x1366
            tablet: (context) => Container(key: tabletKey),
            desktop: (context) => Container(key: desktopKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(mobileKey), findsNothing);
        expect(find.byKey(tabletKey), findsOneWidget);
        expect(find.byKey(desktopKey), findsNothing);
      });

      testWidgets('桌面尺寸應渲染 desktop builder', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: laptop15, // 1440x900
            tablet: (context) => Container(key: tabletKey),
            desktop: (context) => Container(key: desktopKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(mobileKey), findsNothing);
        expect(find.byKey(tabletKey), findsNothing);
        expect(find.byKey(desktopKey), findsOneWidget);
      });
    });

    group('Fallback 行為測試', () {
      testWidgets('tablet 為 null 時，平板尺寸應使用 mobile builder', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: iPadPro12_9, // 1024x1366
            tablet: null,
            desktop: (context) => Container(key: desktopKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(mobileKey), findsOneWidget);
        expect(find.byKey(desktopKey), findsNothing);
      });

      testWidgets('desktop 為 null 時，桌面尺寸應 fallback 到 mobile', (tester) async {
        // 注意：ResponsiveBuilder 的邏輯是根據 deviceType 判斷，
        // 桌面設備 (isDesktop=true) 如果 desktop 為 null，
        // 不會檢查 tablet (因為 isTablet=false)，直接 fallback 到 mobile
        await tester.pumpWidget(
          createTestWidget(
            screenSize: laptop15, // 1440x900
            tablet: (context) => Container(key: tabletKey),
            desktop: null,
          ),
        );
        await tester.pumpAndSettle();

        // 桌面設備 fallback 到 mobile，不是 tablet
        expect(find.byKey(mobileKey), findsOneWidget);
        expect(find.byKey(tabletKey), findsNothing);
      });

      testWidgets('tablet 和 desktop 都為 null 時，所有尺寸應使用 mobile builder', (
        tester,
      ) async {
        // 桌面尺寸
        await tester.pumpWidget(
          createTestWidget(
            screenSize: laptop15, // 1440x900
            tablet: null,
            desktop: null,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(mobileKey), findsOneWidget);
      });
    });

    group('斷點邊界測試', () {
      testWidgets('寬度 599px 應渲染 mobile', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: const Size(599, 800),
            tablet: (context) => Container(key: tabletKey),
            desktop: (context) => Container(key: desktopKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(mobileKey), findsOneWidget);
      });

      testWidgets('寬度 600px (largeMobile) 無 tablet 時應 fallback 到 mobile', (
        tester,
      ) async {
        // largeMobile 範圍，但沒有 tablet callback
        await tester.pumpWidget(
          createTestWidget(
            screenSize: const Size(600, 800),
            tablet: null,
            desktop: (context) => Container(key: desktopKey),
          ),
        );
        await tester.pumpAndSettle();

        // 應該 fallback 到 mobile
        expect(find.byKey(mobileKey), findsOneWidget);
      });

      testWidgets('寬度 1023px (largeMobile) 無 tablet 時應 fallback 到 mobile', (
        tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: const Size(1023, 800),
            tablet: null,
            desktop: (context) => Container(key: desktopKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(mobileKey), findsOneWidget);
      });

      testWidgets('寬度 1024px 應渲染 tablet', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: const Size(1024, 800),
            tablet: (context) => Container(key: tabletKey),
            desktop: (context) => Container(key: desktopKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(tabletKey), findsOneWidget);
      });

      testWidgets('寬度 1439px 應渲染 tablet', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: const Size(1439, 800),
            tablet: (context) => Container(key: tabletKey),
            desktop: (context) => Container(key: desktopKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(tabletKey), findsOneWidget);
      });

      testWidgets('寬度 1440px 應渲染 desktop', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: const Size(1440, 800),
            tablet: (context) => Container(key: tabletKey),
            desktop: (context) => Container(key: desktopKey),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(desktopKey), findsOneWidget);
      });
    });
  });

  group('responsiveValue', () {
    /// 建立測試 Widget 來測試 responsiveValue 函數
    Widget createResponsiveValueTestWidget({
      required Size screenSize,
      required double mobileValue,
      double? tabletValue,
      double? desktopValue,
    }) {
      return TestApp(
        screenSize: screenSize,
        child: Builder(
          builder: (context) {
            final value = responsiveValue(
              context,
              mobile: mobileValue,
              tablet: tabletValue,
              desktop: desktopValue,
            );
            return Text(value.toString());
          },
        ),
      );
    }

    group('基本值選擇', () {
      testWidgets('手機尺寸應返回 mobile 值', (tester) async {
        await tester.pumpWidget(
          createResponsiveValueTestWidget(
            screenSize: galaxyS21, // 360x800
            mobileValue: 16.0,
            tabletValue: 24.0,
            desktopValue: 32.0,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('16.0'), findsOneWidget);
      });

      testWidgets('平板尺寸應返回 tablet 值', (tester) async {
        await tester.pumpWidget(
          createResponsiveValueTestWidget(
            screenSize: iPadPro12_9, // 1024x1366
            mobileValue: 16.0,
            tabletValue: 24.0,
            desktopValue: 32.0,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('24.0'), findsOneWidget);
      });

      testWidgets('桌面尺寸應返回 desktop 值', (tester) async {
        await tester.pumpWidget(
          createResponsiveValueTestWidget(
            screenSize: laptop15, // 1440x900
            mobileValue: 16.0,
            tabletValue: 24.0,
            desktopValue: 32.0,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('32.0'), findsOneWidget);
      });
    });

    group('Fallback 行為', () {
      testWidgets('tablet 為 null 時，平板尺寸應返回 mobile 值', (tester) async {
        await tester.pumpWidget(
          createResponsiveValueTestWidget(
            screenSize: iPadPro12_9, // 1024x1366
            mobileValue: 16.0,
            tabletValue: null,
            desktopValue: 32.0,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('16.0'), findsOneWidget);
      });

      testWidgets('desktop 為 null 時，桌面尺寸應 fallback 到 mobile 值', (tester) async {
        // 注意：responsiveValue 的邏輯與 ResponsiveBuilder 相同，
        // 桌面設備如果 desktop 為 null，不會使用 tablet，直接 fallback 到 mobile
        await tester.pumpWidget(
          createResponsiveValueTestWidget(
            screenSize: laptop15, // 1440x900
            mobileValue: 16.0,
            tabletValue: 24.0,
            desktopValue: null,
          ),
        );
        await tester.pumpAndSettle();

        // 桌面設備 fallback 到 mobile 值
        expect(find.text('16.0'), findsOneWidget);
      });

      testWidgets('兩者皆為 null 時，所有尺寸應返回 mobile 值', (tester) async {
        await tester.pumpWidget(
          createResponsiveValueTestWidget(
            screenSize: laptop15, // 1440x900
            mobileValue: 16.0,
            tabletValue: null,
            desktopValue: null,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('16.0'), findsOneWidget);
      });
    });

    group('泛型類型測試', () {
      testWidgets('應支援 String 類型', (tester) async {
        await tester.pumpWidget(
          TestApp(
            screenSize: galaxyS21,
            child: Builder(
              builder: (context) {
                final value = responsiveValue(
                  context,
                  mobile: 'mobile',
                  tablet: 'tablet',
                  desktop: 'desktop',
                );
                return Text(value);
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('mobile'), findsOneWidget);
      });

      testWidgets('應支援 int 類型', (tester) async {
        await tester.pumpWidget(
          TestApp(
            screenSize: iPadPro12_9,
            child: Builder(
              builder: (context) {
                final value = responsiveValue(
                  context,
                  mobile: 2,
                  tablet: 3,
                  desktop: 4,
                );
                return Text(value.toString());
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('3'), findsOneWidget);
      });
    });
  });
}
