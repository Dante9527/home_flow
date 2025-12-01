/// 斷點常數配置測試
///
/// 驗證 breakpoints.dart 中的斷點、觸控目標與內容寬度設定。
///
/// ## 測試涵蓋範圍
/// - 標準斷點值與對應裝置寬度
/// - 特殊裝置與橫向/縱向斷點檢查
/// - 觸控目標尺寸與內容最大寬度常數
/// - 斷點遞增順序與手機/平板/桌面集合涵蓋
///
library;

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/responsive/breakpoints.dart';
import 'package:home_flow/config/responsive/screen_sizes.dart' as screen_sizes;

void main() {
  group('標準斷點常數', () {
    test('標準斷點值正確', () {
      expect(smallPhone, equals(360));
      expect(mobile, equals(600));
      expect(largeMobile, equals(800));
      expect(tablet, equals(1024));
      expect(desktop, equals(1440));
      expect(largeDesktop, equals(1920));
    });

    test('標準斷點對應正確的設備', () {
      expect(smallPhone, equals(screen_sizes.galaxyS21.width));
      expect(mobile, equals(screen_sizes.lenovoTabP11.width));
      expect(largeMobile, equals(screen_sizes.galaxyTabS7.width));
      expect(tablet, equals(screen_sizes.iPadPro12_9.width));
      expect(desktop, equals(screen_sizes.laptop15.width));
      expect(largeDesktop, equals(screen_sizes.desktopHD.width));
    });

    test('斷點值遞增順序正確', () {
      expect(smallPhone, lessThan(mobile));
      expect(mobile, lessThan(largeMobile));
      expect(largeMobile, lessThan(tablet));
      expect(tablet, lessThan(desktop));
      expect(desktop, lessThan(largeDesktop));
    });
  });

  group('特殊裝置斷點常數', () {
    test('特殊裝置斷點值正確', () {
      expect(tablet10inch, equals(810));
      expect(tablet12inch, equals(1366));
      expect(iPadMini, equals(744));
      expect(iPadPro, equals(1024));
    });

    test('特殊裝置斷點對應正確的設備', () {
      expect(tablet10inch, equals(screen_sizes.tablet10_1.width));
      expect(tablet12inch, equals(screen_sizes.iPadPro12_9.height));
      expect(iPadMini, equals(screen_sizes.iPadMini.width));
      expect(iPadPro, equals(screen_sizes.iPadPro12_9.width));
    });

    test('10.1 吋平板斷點在合理範圍內', () {
      expect(tablet10inch, greaterThan(mobile));
      expect(tablet10inch, lessThanOrEqualTo(tablet));
      expect(tablet10inch, lessThan(desktop));
    });

    test('iPad 斷點與 tablet 斷點的關係', () {
      expect(iPadPro, equals(tablet));
      expect(iPadMini, greaterThan(mobile));
      expect(iPadMini, lessThan(tablet));
    });
  });

  group('觸控目標尺寸常數', () {
    test('觸控目標尺寸值正確', () {
      expect(minTouchTargetMobile, equals(48.0));
      expect(minTouchTargetTablet, equals(56.0));
    });
  });

  group('內容寬度限制常數', () {
    test('內容寬度限制值正確', () {
      expect(maxContentWidth, equals(1200));
      expect(maxFormWidth, equals(600));
      expect(maxDialogWidth, equals(560));
    });

    test('maxFormWidth 與 mobile 斷點一致', () {
      expect(maxFormWidth, equals(mobile));
    });

    test('內容寬度關係正確', () {
      expect(maxDialogWidth, lessThan(maxFormWidth));
      expect(maxFormWidth, lessThan(maxContentWidth));
    });
  });

  group('斷點系統完整性', () {
    test('所有手機設備寬度 <= mobile 斷點', () {
      for (final phone in screen_sizes.allPhones) {
        expect(
          phone.width,
          lessThanOrEqualTo(mobile),
          reason: '${phone.width}px 應該 <= mobile ($mobile)',
        );
      }
    });

    test('所有平板設備在合理範圍內', () {
      for (final tabletDevice in screen_sizes.allTablets) {
        expect(
          tabletDevice.width,
          greaterThanOrEqualTo(mobile),
          reason: '${tabletDevice.width}px 應該 >= mobile ($mobile)',
        );
        expect(
          tabletDevice.width,
          lessThanOrEqualTo(tablet),
          reason: '${tabletDevice.width}px 應該 <= tablet ($tablet)',
        );
      }
    });

    test('所有桌面設備 >= tablet 斷點', () {
      for (final desktopDevice in screen_sizes.allDesktops) {
        expect(
          desktopDevice.width,
          greaterThanOrEqualTo(tablet),
          reason: '${desktopDevice.width}px 應該 >= tablet ($tablet)',
        );
      }
    });

    test('斷點分界點涵蓋所有設備類別', () {
      final maxPhoneWidth = screen_sizes.allPhones
          .map((p) => p.width)
          .reduce(max);
      expect(maxPhoneWidth, lessThanOrEqualTo(mobile));

      final minTabletWidth = screen_sizes.allTablets
          .map((t) => t.width)
          .reduce(min);
      expect(minTabletWidth, greaterThanOrEqualTo(mobile));

      final maxTabletWidth = screen_sizes.allTablets
          .map((t) => t.width)
          .reduce(max);
      expect(maxTabletWidth, lessThanOrEqualTo(tablet));
    });
  });
}
