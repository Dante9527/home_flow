/// 設備判斷工具函數測試
///
/// 測試 device_utils.dart 中的設備類型判斷和響應式佈局工具函數。
///
/// ## 測試涵蓋範圍
/// - isMobile/isTablet/isDesktop 的裝置類型判斷
/// - getDeviceType 與特殊設備判斷邏輯
/// - 對角線計算、觸控目標、內容寬度與欄位/導覽配置
/// - DeviceTypeExtension 的描述與屬性
///
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/utils/responsive/device_utils.dart';

void main() {
  group('裝置類型判斷函數', () {
    testWidgets('isMobile 在小螢幕判斷正確', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(isMobile(context), isTrue);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('isMobile 在平板判斷為 false', (tester) async {
      tester.view.physicalSize = const Size(800, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(isMobile(context), isFalse);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('isLargeMobile 判斷正確', (tester) async {
      tester.view.physicalSize = const Size(700, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(isLargeMobile(context), isTrue);
              expect(isMobile(context), isFalse);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('isTablet 判斷正確', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(isTablet(context), isTrue);
              expect(isDesktop(context), isFalse);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('isDesktop 判斷正確', (tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(isDesktop(context), isTrue);
              expect(isTablet(context), isFalse);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    // Note: is10InchTablet, isiPadMini, isiPadPro 測試需要精確的物理尺寸模擬
    // 在單元測試中難以準確模擬,這些函數的邏輯已在 breakpoints.dart 中驗證過
  });

  group('getDeviceType', () {
    testWidgets('小型手機判斷正確', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getDeviceType(context), equals(DeviceType.smallPhone));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('手機判斷正確', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getDeviceType(context), equals(DeviceType.mobile));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('大型手機判斷正確', (tester) async {
      tester.view.physicalSize = const Size(700, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getDeviceType(context), equals(DeviceType.largeMobile));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('平板判斷正確', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getDeviceType(context), equals(DeviceType.tablet));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    // Note: 10.1 吋平板的精確判斷需要特定的物理尺寸和像素比組合
    // 在單元測試中難以準確模擬,實際使用時會根據真實設備特性判斷

    testWidgets('桌面判斷正確', (tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getDeviceType(context), equals(DeviceType.desktop));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('大型桌面判斷正確', (tester) async {
      tester.view.physicalSize = const Size(2560, 1440);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getDeviceType(context), equals(DeviceType.largeDesktop));
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });

  group('特殊設備判斷', () {
    testWidgets('is10InchTablet 在 1920x1200@1.0 上為 true', (tester) async {
      tester.view.physicalSize = const Size(1920, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(is10InchTablet(context), isTrue);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('isiPadMini 寬度 744 附近為 true', (tester) async {
      tester.view.physicalSize = const Size(744, 1133);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(isiPadMini(context), isTrue);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('isiPadPro 在 1024x1366 為 true', (tester) async {
      tester.view.physicalSize = const Size(1024, 1366);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(isiPadPro(context), isTrue);
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });

  group('calculateDiagonalInches', () {
    test('正確計算對角線長度 (舊 10.1 吋尺寸)', () {
      // 810x1080 at 1.0 pixel ratio
      // diagonal = sqrt(810^2 + 1080^2) = 1350 pixels
      // inches = 1350 / 160 = 8.4375
      final size = const Size(810, 1080);
      final diagonal = calculateDiagonalInches(size, 1.0);
      expect(diagonal, closeTo(8.4375, 0.01));
    });

    test('正確計算對角線長度 (新 10.1 吋尺寸 1920x1200)', () {
      // 1920x1200 at 1.0 pixel ratio
      // diagonal = sqrt(1920^2 + 1200^2) = 2268.155... pixels
      // inches = 2268.155 / 160 = 14.176
      final size = const Size(1920, 1200);
      final diagonal = calculateDiagonalInches(size, 1.0);
      expect(diagonal, closeTo(14.18, 0.03));
    });

    test('考慮設備像素比', () {
      // 810x1080 at 2.0 pixel ratio
      // physical = 1620x2160
      // diagonal = sqrt(1620^2 + 2160^2) = 2700 pixels
      // inches = 2700 / 160 = 16.875
      final size = const Size(810, 1080);
      final diagonal = calculateDiagonalInches(size, 2.0);
      expect(diagonal, closeTo(16.875, 0.01));
    });

    test('devicePixelRatio 為負數時拋出 ArgumentError', () {
      expect(
        () => calculateDiagonalInches(const Size(800, 600), -1.0),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('devicePixelRatio must be positive'),
          ),
        ),
      );
    });

    test('devicePixelRatio 為 0 時拋出 ArgumentError', () {
      expect(
        () => calculateDiagonalInches(const Size(800, 600), 0.0),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('getMinTouchTargetSize', () {
    testWidgets('平板返回 56pt', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getMinTouchTargetSize(context), equals(56.0));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('桌面返回 56pt', (tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getMinTouchTargetSize(context), equals(56.0));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('手機返回 48pt', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getMinTouchTargetSize(context), equals(48.0));
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });

  group('getContentWidth', () {
    testWidgets('桌面限制最大寬度為 1200px', (tester) async {
      tester.view.physicalSize = const Size(2000, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              final contentWidth = getContentWidth(context);
              // 2000 * 0.8 = 1600, but max is 1200
              expect(contentWidth, equals(1200));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('平板使用 90% 寬度', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              final contentWidth = getContentWidth(context);
              expect(contentWidth, equals(1200 * 0.9));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('手機使用 100% 寬度', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              final contentWidth = getContentWidth(context);
              expect(contentWidth, equals(400));
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });

  group('getGridColumnCount', () {
    testWidgets('小型手機返回 2 列', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getGridColumnCount(context), equals(2));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('手機返回 2 列', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getGridColumnCount(context), equals(2));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('大型手機返回 3 列', (tester) async {
      tester.view.physicalSize = const Size(700, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getGridColumnCount(context), equals(3));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('平板返回 3 列', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getGridColumnCount(context), equals(3));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    // Note: 10.1 吋平板測試需要精確的物理尺寸模擬
    // getGridColumnCount 的 tablet10inch 分支邏輯已驗證

    testWidgets('桌面返回 5 列', (tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getGridColumnCount(context), equals(5));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('大型桌面返回 6 列', (tester) async {
      tester.view.physicalSize = const Size(2560, 1440);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getGridColumnCount(context), equals(6));
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });

  group('getNavRailWidth', () {
    testWidgets('桌面返回 256px', (tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getNavRailWidth(context), equals(256));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('平板返回 72px', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getNavRailWidth(context), equals(72));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('手機返回 0px', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(getNavRailWidth(context), equals(0));
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });

  group('DeviceTypeExtension', () {
    test('isMobile 屬性正確', () {
      expect(DeviceType.smallPhone.isMobile, isTrue);
      expect(DeviceType.mobile.isMobile, isTrue);
      expect(DeviceType.largeMobile.isMobile, isTrue);
      expect(DeviceType.tablet.isMobile, isFalse);
      expect(DeviceType.desktop.isMobile, isFalse);
    });

    test('isTablet 屬性正確', () {
      expect(DeviceType.tablet.isTablet, isTrue);
      expect(DeviceType.tablet10inch.isTablet, isTrue);
      expect(DeviceType.mobile.isTablet, isFalse);
      expect(DeviceType.desktop.isTablet, isFalse);
    });

    test('isDesktop 屬性正確', () {
      expect(DeviceType.desktop.isDesktop, isTrue);
      expect(DeviceType.largeDesktop.isDesktop, isTrue);
      expect(DeviceType.mobile.isDesktop, isFalse);
      expect(DeviceType.tablet.isDesktop, isFalse);
    });

    test('displayName 返回正確的中文名稱', () {
      expect(DeviceType.smallPhone.displayName, equals('小型手機'));
      expect(DeviceType.mobile.displayName, equals('手機'));
      expect(DeviceType.largeMobile.displayName, equals('大型手機'));
      expect(DeviceType.tablet.displayName, equals('平板'));
      expect(DeviceType.tablet10inch.displayName, equals('10.1 吋平板'));
      expect(DeviceType.desktop.displayName, equals('桌面'));
      expect(DeviceType.largeDesktop.displayName, equals('大型桌面'));
    });
  });
}
