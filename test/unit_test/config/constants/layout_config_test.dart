/// 佈局配置常數測試
///
/// 驗證 layout_config.dart 中的佈局寬度限制、面板寬度和網格配置
///
/// ## 測試涵蓋範圍
/// - 內容區域寬度限制值
/// - 面板寬度常數
/// - 網格列數配置
/// - 常數之間的關係與一致性
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/constants/layout_config.dart';
import 'package:home_flow/config/responsive/breakpoints.dart' as breakpoints;

void main() {
  group('內容區域寬度限制常數', () {
    test('內容寬度限制值正確', () {
      expect(maxContentWidth, equals(1200.0));
      expect(maxFormWidth, equals(600.0));
      expect(maxDialogWidth, equals(560.0));
    });

    test('maxFormWidth 與 mobile 斷點一致', () {
      expect(maxFormWidth, equals(breakpoints.mobile));
    });

    test('內容寬度關係正確', () {
      expect(maxDialogWidth, lessThan(maxFormWidth));
      expect(maxFormWidth, lessThan(maxContentWidth));
    });

    test('所有內容寬度為正數', () {
      expect(maxContentWidth, greaterThan(0));
      expect(maxFormWidth, greaterThan(0));
      expect(maxDialogWidth, greaterThan(0));
    });
  });

  group('面板寬度常數', () {
    test('面板寬度值正確', () {
      expect(deviceControlMaxWidth, equals(500.0));
      expect(roomDetailPanelWidth, equals(360.0));
    });

    test('面板寬度為正數', () {
      expect(deviceControlMaxWidth, greaterThan(0));
      expect(roomDetailPanelWidth, greaterThan(0));
    });

    test('面板寬度在合理範圍內', () {
      // 面板不應該超過最大內容寬度
      expect(deviceControlMaxWidth, lessThan(maxContentWidth));
      expect(roomDetailPanelWidth, lessThan(maxContentWidth));
    });
  });

  group('網格配置常數', () {
    test('網格列數值正確', () {
      expect(mobileGridColumns, equals(2));
      expect(tabletGridColumns, equals(3));
      expect(desktopGridColumns, equals(4));
    });

    test('網格列數遞增順序正確', () {
      expect(mobileGridColumns, lessThan(tabletGridColumns));
      expect(tabletGridColumns, lessThan(desktopGridColumns));
    });

    test('網格列數為正整數', () {
      expect(mobileGridColumns, greaterThan(0));
      expect(tabletGridColumns, greaterThan(0));
      expect(desktopGridColumns, greaterThan(0));
    });
  });

  group('向後相容性', () {
    test('breakpoints.dart 重新導出佈局常數', () {
      // 透過 breakpoints.dart 的 export 存取佈局常數
      // 這確保現有程式碼不會因為重構而中斷
      expect(breakpoints.maxContentWidth, equals(maxContentWidth));
      expect(breakpoints.maxFormWidth, equals(maxFormWidth));
      expect(breakpoints.maxDialogWidth, equals(maxDialogWidth));
      expect(breakpoints.deviceControlMaxWidth, equals(deviceControlMaxWidth));
      expect(breakpoints.roomDetailPanelWidth, equals(roomDetailPanelWidth));
      expect(breakpoints.mobileGridColumns, equals(mobileGridColumns));
      expect(breakpoints.tabletGridColumns, equals(tabletGridColumns));
      expect(breakpoints.desktopGridColumns, equals(desktopGridColumns));
    });
  });
}
