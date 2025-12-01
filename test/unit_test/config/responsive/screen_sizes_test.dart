/// 預設螢幕尺寸常數測試
///
/// 驗證常用手機、平板、桌面等螢幕尺寸常數與分類列表，確保與響應式斷點設定一致。
///
/// ## 測試涵蓋範圍
/// - 各平台螢幕尺寸常數的寬高值
/// - 10.1 吋平板尺寸與合理範圍檢查
/// - allPhones/allTablets/allDesktops 的集合完整性
///
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/responsive/screen_sizes.dart';

void main() {
  group('iPhone 系列常數', () {
    test('iPhone SE 尺寸正確', () {
      expect(iPhoneSE, const Size(375, 667));
    });

    test('iPhone 14 尺寸正確', () {
      expect(iPhone14, const Size(390, 844));
    });

    test('iPhone 14 Pro Max 尺寸正確', () {
      expect(iPhone14ProMax, const Size(430, 932));
    });
  });

  group('iPad 系列常數', () {
    test('iPad Mini 尺寸正確', () {
      expect(iPadMini, const Size(744, 1133));
    });

    test('iPad Pro 12.9" 尺寸正確', () {
      expect(iPadPro12_9, const Size(1024, 1366));
    });
  });

  group('Android 系列常數', () {
    test('Pixel 5 尺寸正確', () {
      expect(pixel5, const Size(393, 851));
    });

    test('Galaxy S21 尺寸正確', () {
      expect(galaxyS21, const Size(360, 800));
    });
  });

  group('桌面尺寸常數', () {
    test('Desktop HD 尺寸正確', () {
      expect(desktopHD, const Size(1920, 1080));
    });

    test('Desktop 4K 尺寸正確', () {
      expect(desktop4K, const Size(3840, 2160));
    });
  });

  group('特殊尺寸常數', () {
    test('tablet10_1 尺寸正確 (邏輯像素)', () {
      expect(tablet10_1, const Size(810, 1280));
      expect(tablet10_1.width, 810);
      expect(tablet10_1.height, 1280);
    });

    test('tablet10_1 在合理範圍內', () {
      // 10.1" 平板寬度應介於手機與標準平板之間
      expect(tablet10_1.width, greaterThan(600));
      expect(tablet10_1.width, lessThanOrEqualTo(1024));
      // 與響應式斷點 tablet10inch (810px) 保持一致
      expect(tablet10_1.width, equals(810));
    });
  });

  group('尺寸分類列表', () {
    test('allPhones 包含所有手機尺寸', () {
      expect(allPhones.length, 19);
      expect(allPhones, contains(iPhoneSE));
      expect(allPhones, contains(iPhone14));
      expect(allPhones, contains(pixel5));
      expect(allPhones, contains(galaxyS21));
    });

    test('allTablets 包含所有平板尺寸', () {
      expect(allTablets.length, 8);
      expect(allTablets, contains(iPadMini));
      expect(allTablets, contains(iPadPro12_9));
      expect(allTablets, contains(galaxyTabS7));
    });

    test('allTablets 不包含 tablet10_1', () {
      expect(allTablets, isNot(contains(tablet10_1)));
    });

    test('allDesktops 包含所有桌面尺寸', () {
      expect(allDesktops.length, 5);
      expect(allDesktops, contains(laptop13));
      expect(allDesktops, contains(desktopHD));
      expect(allDesktops, contains(desktop4K));
    });
  });
}
