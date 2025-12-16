/// SettingsScreen Widget 測試
///
/// 測試設定頁面的渲染行為和設定選項顯示。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/ui/settings/providers/locale_provider.dart';
import 'package:home_flow/ui/settings/providers/theme_mode_provider.dart';
import 'package:home_flow/ui/settings/view_models/settings_view_model.dart';
import 'package:home_flow/ui/settings/widgets/settings_screen.dart';
import 'package:home_flow/ui/shared/adaptive_scaffold.dart';
import 'package:home_flow/ui/shared/section_header.dart';

// 響應式尺寸常數
import 'package:home_flow/config/responsive/screen_sizes.dart';

// 測試輔助工具
import '../../helpers/test_app.dart';

void main() {
  group('SettingsScreen', () {
    /// 建立測試 Widget
    Widget createTestWidget({
      SettingsState? settingsState,
      ThemeMode themeMode = ThemeMode.system,
      Size screenSize = galaxyS21,
    }) {
      return ProviderScope(
        overrides: [
          settingsViewModelProvider.overrideWith(
            () =>
                _MockSettingsViewModel(settingsState ?? const SettingsState()),
          ),
          themeModeProvider.overrideWith(
            () => _MockThemeModeNotifier(themeMode),
          ),
          // 修復: 覆寫 localeProvider 避免異步載入導致超時
          localeProvider.overrideWith(() => _MockLocaleNotifier()),
        ],
        child: TestApp(screenSize: screenSize, child: const SettingsScreen()),
      );
    }

    group('基本渲染', () {
      testWidgets('應顯示「設定」標題', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 「設定」可能在 AppBar 和導航元件中都有
        expect(find.text('設定'), findsWidgets);
      });

      testWidgets('應顯示 AdaptiveScaffold', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        expect(find.byType(AdaptiveScaffold), findsOneWidget);
      });

      testWidgets('應顯示「外觀」區塊標題', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('外觀'), findsOneWidget);
      });

      testWidgets('應顯示「通知」區塊標題', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 滾動到通知區塊
        await tester.drag(find.byType(ListView), const Offset(0, -200));
        await tester.pumpAndSettle();

        expect(find.text('通知'), findsOneWidget);
      });

      testWidgets('應顯示 SectionHeader', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 可見的 SectionHeader 數量
        expect(find.byType(SectionHeader), findsWidgets);
      });
    });

    group('主題設定區塊', () {
      testWidgets('應顯示三個主題選項', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('跟隨系統'), findsOneWidget);
        expect(find.text('淺色模式'), findsOneWidget);
        expect(find.text('深色模式'), findsOneWidget);
      });

      testWidgets('應顯示主題選項說明', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('自動根據系統設定切換'), findsOneWidget);
        expect(find.text('始終使用淺色主題'), findsOneWidget);
        expect(find.text('始終使用深色主題'), findsOneWidget);
      });

      testWidgets('應使用 RadioListTile 顯示選項', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        expect(find.byType(RadioListTile<ThemeMode>), findsNWidgets(3));
      });
    });

    group('通知設定區塊', () {
      testWidgets('應顯示啟用通知開關', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 滾動到通知區塊
        await tester.drag(find.byType(ListView), const Offset(0, -200));
        await tester.pumpAndSettle();

        expect(find.text('啟用通知'), findsOneWidget);
        expect(find.text('接收來自 HomeFlow 的通知'), findsOneWidget);
      });

      testWidgets('通知啟用時應顯示詳細設定', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            settingsState: const SettingsState(notificationsEnabled: true),
          ),
        );
        await tester.pumpAndSettle();

        // 滾動到通知詳細設定區塊
        await tester.drag(find.byType(ListView), const Offset(0, -250));
        await tester.pumpAndSettle();

        expect(find.text('設備警報'), findsOneWidget);
        expect(find.text('自動化警報'), findsOneWidget);
        expect(find.text('能源警報'), findsOneWidget);
      });

      testWidgets('通知停用時應隱藏詳細設定', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            settingsState: const SettingsState(notificationsEnabled: false),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('設備警報'), findsNothing);
        expect(find.text('自動化警報'), findsNothing);
        expect(find.text('能源警報'), findsNothing);
      });

      testWidgets('應使用 SwitchListTile 顯示開關', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            settingsState: const SettingsState(notificationsEnabled: true),
          ),
        );
        await tester.pumpAndSettle();

        // 滾動到通知詳細設定區塊
        await tester.drag(find.byType(ListView), const Offset(0, -250));
        await tester.pumpAndSettle();

        // 啟用通知 + 設備警報 + 自動化警報 + 能源警報 = 4 個
        expect(find.byType(SwitchListTile), findsNWidgets(4));
      });
    });

    group('帳號設定區塊 (需要滾動)', () {
      testWidgets('滾動後應顯示帳號資訊選項', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 滾動到底部（增加滾動距離以確保到達帳號區塊）
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pumpAndSettle();

        expect(find.text('帳號資訊'), findsOneWidget);
        expect(find.text('查看您的帳號詳情'), findsOneWidget);
      });

      testWidgets('滾動後應顯示登出選項', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 滾動到底部（增加滾動距離以確保到達帳號區塊）
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pumpAndSettle();

        expect(find.text('登出'), findsOneWidget);
      });

      testWidgets('點擊帳號資訊應顯示對話框', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 滾動到帳號區塊（需要更大的滾動距離）
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pumpAndSettle();

        await tester.tap(find.text('帳號資訊'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Email'), findsOneWidget);
        expect(find.text('user@example.com'), findsOneWidget);
      });
    });

    group('關於區塊 (需要滾動)', () {
      testWidgets('滾動後應顯示關於 HomeFlow 選項', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 滾動到底部（需要更大的滾動距離以到達關於區塊）
        await tester.drag(find.byType(ListView), const Offset(0, -700));
        await tester.pumpAndSettle();

        expect(find.text('關於 HomeFlow'), findsOneWidget);
      });

      testWidgets('滾動後應顯示使用條款選項', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 滾動到底部（需要更大的滾動距離以到達關於區塊）
        await tester.drag(find.byType(ListView), const Offset(0, -700));
        await tester.pumpAndSettle();

        expect(find.text('使用條款'), findsOneWidget);
      });

      testWidgets('滾動後應顯示隱私權政策選項', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 滾動到底部（需要更大的滾動距離以到達關於區塊）
        await tester.drag(find.byType(ListView), const Offset(0, -700));
        await tester.pumpAndSettle();

        expect(find.text('隱私權政策'), findsOneWidget);
      });

      testWidgets('點擊關於選項應顯示對話框', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // 滾動到底部（需要更大的滾動距離以到達關於區塊）
        await tester.drag(find.byType(ListView), const Offset(0, -700));
        await tester.pumpAndSettle();

        await tester.tap(find.text('關於 HomeFlow'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.textContaining('功能'), findsOneWidget);
      });
    });

    group('響應式佈局', () {
      testWidgets('平板版應正常顯示設定頁面', (tester) async {
        await tester.pumpWidget(createTestWidget(screenSize: iPadPro12_9));
        await tester.pumpAndSettle();

        expect(find.text('外觀'), findsOneWidget);

        // 即使在平板尺寸，通知區塊可能仍在視窗外，需要滾動
        await tester.drag(find.byType(ListView), const Offset(0, -200));
        await tester.pumpAndSettle();

        expect(find.text('通知'), findsOneWidget);
      });
    });
  });
}

/// Mock SettingsViewModel
class _MockSettingsViewModel extends SettingsViewModel {
  final SettingsState _mockState;

  _MockSettingsViewModel(this._mockState);

  @override
  SettingsState build() {
    return _mockState;
  }

  @override
  Future<void> toggleNotifications() async {}

  @override
  Future<void> toggleDeviceAlerts() async {}

  @override
  Future<void> toggleAutomationAlerts() async {}

  @override
  Future<void> toggleEnergyAlerts() async {}

  @override
  Future<void> logout() async {}
}

/// Mock ThemeModeNotifier
class _MockThemeModeNotifier extends ThemeModeNotifier {
  final ThemeMode _mockThemeMode;

  _MockThemeModeNotifier(this._mockThemeMode);

  @override
  ThemeMode build() {
    return _mockThemeMode;
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) async {}
}

/// Mock LocaleNotifier
class _MockLocaleNotifier extends LocaleNotifier {
  @override
  Future<Locale?> build() async {
    return null; // 跟隨系統語言
  }

  @override
  Future<void> setLocale(Locale? locale) async {}
}
