/// 通用常數設定測試
///
/// 驗證 app_constants.dart 中的應用資訊、時間設定、UI 尺寸與開關旗標
///
/// ## 測試涵蓋範圍
/// - 應用名稱、版本與開發者資訊
/// - 超時、重試、快取與影像快取參數
/// - UI 間距、圓角、高度等尺寸常數
/// - 動畫時長與分頁預設值
/// - 驗證規則與錯誤提示訊息
/// - 溫度/亮度控制預設值與功能開關旗標
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/constants/app_constants.dart';
import 'package:home_flow/config/constants/temperature_constants.dart';
import 'package:home_flow/config/tokens/ui_tokens.dart';

void main() {
  group('應用資訊', () {
    test('名稱與版本號符合定義', () {
      expect(appName, 'HomeFlow');
      expect(appVersion, '1.0.0');
      expect(buildNumber, 1);
      expect(developer, 'Dante');
    });
  });

  group('時間與快取設定', () {
    test('超時與重試時間正確', () {
      expect(apiTimeout, const Duration(seconds: 30));
      expect(mqttConnectTimeout, const Duration(seconds: 10));
      expect(mqttKeepAlive, const Duration(seconds: 60));
      expect(reconnectInterval, const Duration(seconds: 5));
      expect(refreshInterval, const Duration(seconds: 5));
      expect(maxRetryAttempts, 3);
    });

    test('快取設定正確', () {
      expect(cacheExpiration, const Duration(hours: 1));
      expect(maxCacheSize, 50 * 1024 * 1024);
      expect(maxImageCacheCount, 100);
      expect(maxImageCacheSize, 20 * 1024 * 1024);
    });
  });

  group('UI 尺寸設定', () {
    test('圓角、間距與高度符合定義', () {
      // 圓角
      expect(cardRadius, 12.0);
      expect(buttonRadius, 8.0);
      expect(dialogRadius, 16.0);
      expect(bottomSheetRadius, 16.0);
      // 間距
      expect(spacingBase, 16.0);
      expect(spacingSmall, 8.0);
      expect(spacingExtraLarge, 24.0);
      // UI 高度
      expect(listItemHeight, 72.0);
      expect(listItemHeightSmall, 56.0);
      expect(appBarHeight, 56.0);
      expect(bottomNavBarHeight, 80.0);
    });
  });

  group('動畫與分頁設定', () {
    test('動畫時長與分頁參數符合定義', () {
      // 動畫時長
      expect(durationMedium, const Duration(milliseconds: 300));
      expect(durationQuick, const Duration(milliseconds: 150));
      expect(durationSlower, const Duration(milliseconds: 500));
      expect(animationPageTransition, const Duration(milliseconds: 350));
      // 分頁參數
      expect(pageSize, 20);
      expect(initialPage, 1);
      expect(maxPages, 100);
    });
  });

  group('驗證與錯誤訊息', () {
    test('驗證規則與錯誤訊息符合定義', () {
      expect(minPasswordLength, 8);
      expect(maxPasswordLength, 32);
      expect(minUsernameLength, 3);
      expect(maxUsernameLength, 20);
      expect(emailRegex, r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
      expect(
        passwordRegex,
        r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d@$!%*?&]{8,}$',
      );

      expect(networkErrorMessage, '網路連線錯誤,請檢查網路設定');
      expect(timeoutErrorMessage, '請求超時,請稍後再試');
      expect(serverErrorMessage, '伺服器錯誤,請稍後再試');
      expect(unknownErrorMessage, '發生未知錯誤,請稍後再試');
      expect(noDataMessage, '目前無資料');
      expect(loadingMessage, '載入中...');
    });
  });

  group('設備控制與功能開關', () {
    test('空調溫度常數符合定義', () {
      expect(acDefaultTemperature, 24.0);
      expect(acMinTemperature, 16.0);
      expect(acMaxTemperature, 30.0);
      expect(acTemperatureStep, 0.5);
    });

    test('溫控器溫度常數符合定義', () {
      expect(thermostatMinTemperature, 10.0);
      expect(thermostatMaxTemperature, 35.0);
    });

    test('感測器閾值常數符合定義', () {
      expect(sensorThresholdCold, 18.0);
      expect(sensorThresholdComfortable, 25.0);
      expect(sensorThresholdHot, 30.0);
    });

    test('溫度預設模式常數符合定義', () {
      expect(presetTemperatureEco, 18.0);
      expect(presetTemperatureComfort, 22.0);
      expect(presetTemperatureWarm, 26.0);
    });

    test('功能開關旗標正確', () {
      expect(enableLogging, isTrue);
      expect(enableDebugMode, isFalse);
      expect(enablePerformanceMonitoring, isTrue);
      expect(enableErrorReporting, isTrue);
      expect(enableCache, isTrue);
      expect(enableOfflineMode, isTrue);
    });
  });
}
