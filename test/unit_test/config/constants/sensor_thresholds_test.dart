/// 環境感測器閾值常數測試
///
/// 驗證 sensor_thresholds.dart 中的 CO2 等環境閾值常數
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/constants/sensor_thresholds.dart';

void main() {
  group('CO2 閾值常數', () {
    test('CO2 閾值值正確', () {
      expect(co2ThresholdGood, 800.0);
      expect(co2ThresholdWarning, 1000.0);
    });

    test('CO2 閾值邏輯正確', () {
      // 良好閾值應小於警告閾值
      expect(co2ThresholdGood, lessThan(co2ThresholdWarning));
    });

    test('CO2 閾值在合理範圍內', () {
      // 正常室內 CO2 濃度約 400-1000 ppm
      expect(co2ThresholdGood, greaterThan(400));
      expect(co2ThresholdWarning, lessThanOrEqualTo(2000));
    });
  });
}
