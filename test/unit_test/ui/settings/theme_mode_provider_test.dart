/// ThemeModeProvider 測試
///
/// 測試主題模式狀態管理邏輯，包含設定和持久化
///
/// ## 測試涵蓋範圍
/// - 初始化: 預設值 (ThemeMode.system)、SharedPreferences 載入、無效值處理
/// - setThemeMode: 淺色/深色/系統模式設定、持久化儲存
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/ui/settings/providers/theme_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeModeNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('初始化', () {
      test('預設應為 ThemeMode.system', () {
        final themeMode = container.read(themeModeProvider);

        expect(themeMode, ThemeMode.system);
      });

      test('應從 SharedPreferences 載入儲存的主題', () async {
        // 設定為深色模式 (index = 2)
        SharedPreferences.setMockInitialValues({'theme_mode': 2});
        container.dispose();
        container = ProviderContainer();

        // 監聽並等待狀態變化
        ThemeMode? loadedTheme;
        final subscription = container.listen(themeModeProvider, (_, next) {
          if (next == ThemeMode.dark) {
            loadedTheme = next;
          }
        }, fireImmediately: true);
        addTearDown(subscription.close);

        // 等待異步載入完成 (最多 500ms)
        for (var i = 0; i < 50 && loadedTheme == null; i++) {
          await Future.delayed(const Duration(milliseconds: 10));
        }

        final themeMode = container.read(themeModeProvider);

        expect(themeMode, ThemeMode.dark);
      });

      test('儲存的值超出範圍時應使用預設值', () async {
        // 設定無效索引
        SharedPreferences.setMockInitialValues({'theme_mode': 999});
        container.dispose();
        container = ProviderContainer();

        await Future.delayed(const Duration(milliseconds: 100));
        final themeMode = container.read(themeModeProvider);

        // 仍應為預設值
        expect(themeMode, ThemeMode.system);
      });
    });

    group('setThemeMode', () {
      test('應能設定為淺色模式', () async {
        await container
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.light);

        final themeMode = container.read(themeModeProvider);
        expect(themeMode, ThemeMode.light);
      });

      test('應能設定為深色模式', () async {
        await container
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.dark);

        final themeMode = container.read(themeModeProvider);
        expect(themeMode, ThemeMode.dark);
      });

      test('應能設定為系統模式', () async {
        // 先設為深色
        await container
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.dark);

        await container
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.system);

        final themeMode = container.read(themeModeProvider);
        expect(themeMode, ThemeMode.system);
      });

      test('設定後應持久化到 SharedPreferences', () async {
        await container
            .read(themeModeProvider.notifier)
            .setThemeMode(ThemeMode.dark);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getInt('theme_mode'), ThemeMode.dark.index);
      });
    });
  });
}
