/// 光源控制常數測試
///
/// 驗證 lighting_constants.dart 中的亮度和色溫常數
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/constants/lighting_constants.dart';

void main() {
  group('亮度常數', () {
    test('亮度範圍值正確', () {
      expect(minBrightness, 0);
      expect(maxBrightness, 100);
      expect(defaultBrightness, maxBrightness); // 驗證引用關係
      expect(brightnessStep, 10);
    });

    test('亮度預設值列表正確', () {
      expect(brightnessPresets, [25, 50, 75, 100]);
      expect(brightnessPresets.length, 4);
    });

    test('亮度範圍邏輯正確', () {
      expect(minBrightness, lessThan(maxBrightness));
      expect(defaultBrightness, equals(maxBrightness));
      expect(brightnessStep, greaterThan(0));
    });
  });

  group('色溫常數', () {
    test('色溫範圍值正確', () {
      expect(minColorTemperature, 2700);
      expect(maxColorTemperature, 6500);
      expect(colorTemperatureStep, 100);
    });

    test('色溫範圍邏輯正確', () {
      expect(minColorTemperature, lessThan(maxColorTemperature));
      expect(colorTemperatureStep, greaterThan(0));
    });

    test('色溫單位為開爾文 (K)', () {
      // 暖白光 2700K，冷白光 6500K
      expect(minColorTemperature, greaterThanOrEqualTo(2000));
      expect(maxColorTemperature, lessThanOrEqualTo(10000));
    });
  });
}
