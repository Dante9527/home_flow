/// 色彩工具函數測試
///
/// 測試 color_utils.dart 中的色彩轉換和映射函數。
///
/// ## 測試涵蓋範圍
/// - 溫度區間對應的顏色映射與異常檢查
/// - 亮度百分比的顏色分段與範圍驗證
/// - 設備狀態顏色的映射與邊界條件
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/themes/app_colors.dart';
import 'package:home_flow/utils/ui/color_utils.dart';

void main() {
  group('getTemperatureColor', () {
    test('溫度 < 18°C 返回 temperatureCold', () {
      expect(getTemperatureColor(17.9), equals(temperatureCold));
      expect(getTemperatureColor(10.0), equals(temperatureCold));
      expect(getTemperatureColor(0.0), equals(temperatureCold));
      expect(getTemperatureColor(-5.0), equals(temperatureCold));
    });

    test('溫度 18-22°C 返回 temperatureCool', () {
      expect(getTemperatureColor(18.0), equals(temperatureCool));
      expect(getTemperatureColor(20.0), equals(temperatureCool));
      expect(getTemperatureColor(21.9), equals(temperatureCool));
    });

    test('溫度 22-26°C 返回 temperatureComfortable', () {
      expect(getTemperatureColor(22.0), equals(temperatureComfortable));
      expect(getTemperatureColor(24.5), equals(temperatureComfortable));
      expect(getTemperatureColor(25.9), equals(temperatureComfortable));
    });

    test('溫度 26-29°C 返回 temperatureWarm', () {
      expect(getTemperatureColor(26.0), equals(temperatureWarm));
      expect(getTemperatureColor(27.5), equals(temperatureWarm));
      expect(getTemperatureColor(28.9), equals(temperatureWarm));
    });

    test('溫度 ≥ 29°C 返回 temperatureHot', () {
      expect(getTemperatureColor(29.0), equals(temperatureHot));
      expect(getTemperatureColor(35.0), equals(temperatureHot));
      expect(getTemperatureColor(50.0), equals(temperatureHot));
    });

    test('溫度為 NaN 時拋出 ArgumentError', () {
      expect(
        () => getTemperatureColor(double.nan),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('Temperature must be a finite number'),
          ),
        ),
      );
    });

    test('溫度為無限大時拋出 ArgumentError', () {
      expect(
        () => getTemperatureColor(double.infinity),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('Temperature must be a finite number'),
          ),
        ),
      );

      expect(
        () => getTemperatureColor(double.negativeInfinity),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('Temperature must be a finite number'),
          ),
        ),
      );
    });
  });

  group('getBrightnessColor', () {
    test('亮度 0-19% 返回 brightnessDark', () {
      expect(getBrightnessColor(0), equals(brightnessDark));
      expect(getBrightnessColor(10), equals(brightnessDark));
      expect(getBrightnessColor(19), equals(brightnessDark));
    });

    test('亮度 20-39% 返回 brightnessDim', () {
      expect(getBrightnessColor(20), equals(brightnessDim));
      expect(getBrightnessColor(30), equals(brightnessDim));
      expect(getBrightnessColor(39), equals(brightnessDim));
    });

    test('亮度 40-59% 返回 brightnessMedium', () {
      expect(getBrightnessColor(40), equals(brightnessMedium));
      expect(getBrightnessColor(50), equals(brightnessMedium));
      expect(getBrightnessColor(59), equals(brightnessMedium));
    });

    test('亮度 60-79% 返回 brightnessBright', () {
      expect(getBrightnessColor(60), equals(brightnessBright));
      expect(getBrightnessColor(70), equals(brightnessBright));
      expect(getBrightnessColor(79), equals(brightnessBright));
    });

    test('亮度 80-100% 返回 brightnessMax', () {
      expect(getBrightnessColor(80), equals(brightnessMax));
      expect(getBrightnessColor(90), equals(brightnessMax));
      expect(getBrightnessColor(100), equals(brightnessMax));
    });

    test('亮度 < 0 時拋出 RangeError', () {
      expect(
        () => getBrightnessColor(-1),
        throwsA(
          isA<RangeError>().having(
            (e) => e.toString(),
            'message',
            contains('brightness'),
          ),
        ),
      );

      expect(() => getBrightnessColor(-100), throwsA(isA<RangeError>()));
    });

    test('亮度 > 100 時拋出 RangeError', () {
      expect(
        () => getBrightnessColor(101),
        throwsA(
          isA<RangeError>().having(
            (e) => e.toString(),
            'message',
            contains('brightness'),
          ),
        ),
      );

      expect(() => getBrightnessColor(255), throwsA(isA<RangeError>()));
    });
  });

  group('getDeviceStatusColor', () {
    test('設備線上且無錯誤返回 deviceOnline', () {
      expect(
        getDeviceStatusColor(isOnline: true, hasError: false),
        equals(deviceOnline),
      );

      // hasError 預設為 false
      expect(getDeviceStatusColor(isOnline: true), equals(deviceOnline));
    });

    test('設備離線且無錯誤返回 deviceOffline', () {
      expect(
        getDeviceStatusColor(isOnline: false, hasError: false),
        equals(deviceOffline),
      );

      // hasError 預設為 false
      expect(getDeviceStatusColor(isOnline: false), equals(deviceOffline));
    });

    test('設備有錯誤時返回 deviceError (無論是否線上)', () {
      // 線上但有錯誤
      expect(
        getDeviceStatusColor(isOnline: true, hasError: true),
        equals(deviceError),
      );

      // 離線且有錯誤
      expect(
        getDeviceStatusColor(isOnline: false, hasError: true),
        equals(deviceError),
      );
    });

    test('優先順序: hasError > isOnline', () {
      // 錯誤優先於線上狀態
      final errorColor = getDeviceStatusColor(isOnline: true, hasError: true);
      expect(errorColor, equals(deviceError));
      expect(errorColor, isNot(equals(deviceOnline)));
    });
  });
}
