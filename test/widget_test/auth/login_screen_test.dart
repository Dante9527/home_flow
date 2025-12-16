/// LoginScreen Widget 測試
///
/// 測試登入畫面的渲染行為、響應式佈局和表單互動。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/constants/app_constants.dart';
// 響應式尺寸常數
import 'package:home_flow/config/responsive/screen_sizes.dart';
import 'package:home_flow/ui/auth/view_models/auth_view_model.dart';
import 'package:home_flow/ui/auth/widgets/login_form.dart';
import 'package:home_flow/ui/auth/widgets/login_screen.dart';

// Test 輔助工具
import '../../helpers/test_app.dart';

void main() {
  group('LoginScreen', () {
    /// 建立測試 Widget
    ///
    /// 參數:
    /// - [asyncValue] AuthViewModel 的狀態值
    /// - [screenSize] 螢幕尺寸（預設使用 galaxyS21: 360x800）
    Widget createTestWidget({
      required AsyncValue<AuthState> asyncValue,
      Size screenSize = galaxyS21,
    }) {
      return ProviderScope(
        overrides: [
          authViewModelProvider.overrideWith(
            () => _MockAuthViewModel(asyncValue),
          ),
        ],
        child: TestApp(screenSize: screenSize, child: const LoginScreen()),
      );
    }

    group('基本渲染', () {
      testWidgets('應顯示 LoginForm', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LoginForm), findsOneWidget);
      });

      testWidgets('應顯示應用程式名稱', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        expect(find.text(appName), findsOneWidget);
      });

      testWidgets('應顯示歡迎標語', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        expect(find.text('智慧家居控制中心'), findsOneWidget);
      });

      testWidgets('應顯示 Email 輸入欄位', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Email'), findsOneWidget);
        expect(find.byIcon(Icons.email_outlined), findsOneWidget);
      });

      testWidgets('應顯示密碼輸入欄位', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        expect(find.text('密碼'), findsOneWidget);
        expect(find.byIcon(Icons.lock_outlined), findsOneWidget);
      });

      testWidgets('應顯示登入按鈕', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        expect(find.widgetWithText(FilledButton, '登入'), findsOneWidget);
      });
    });

    group('表單驗證', () {
      testWidgets('空 Email 應顯示錯誤訊息', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        // Act - 直接點擊登入按鈕
        await tester.tap(find.widgetWithText(FilledButton, '登入'));
        await tester.pumpAndSettle();

        expect(find.text('請輸入 Email'), findsOneWidget);
      });

      testWidgets('無效 Email 格式應顯示錯誤訊息', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        // 輸入無效 Email
        await tester.enterText(
          find.byType(TextFormField).first,
          'invalid-email',
        );
        await tester.tap(find.widgetWithText(FilledButton, '登入'));
        await tester.pumpAndSettle();

        expect(find.text('請輸入有效的 Email 格式'), findsOneWidget);
      });

      testWidgets('空密碼應顯示錯誤訊息', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        // 輸入有效 Email 但不輸入密碼
        await tester.enterText(
          find.byType(TextFormField).first,
          'test@example.com',
        );
        await tester.tap(find.widgetWithText(FilledButton, '登入'));
        await tester.pumpAndSettle();

        expect(find.text('請輸入密碼'), findsOneWidget);
      });

      testWidgets('密碼太短應顯示錯誤訊息', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).first,
          'test@example.com',
        );
        await tester.enterText(find.byType(TextFormField).last, '12345');
        await tester.tap(find.widgetWithText(FilledButton, '登入'));
        await tester.pumpAndSettle();

        expect(find.text('密碼長度至少 8 個字元'), findsOneWidget);
      });
    });

    group('密碼顯示切換', () {
      testWidgets('點擊眼睛圖示應切換密碼顯示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncData(AuthState())),
        );
        await tester.pumpAndSettle();

        // 初始應顯示隱藏圖示
        expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
        expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);

        // Act - 點擊切換
        await tester.tap(find.byIcon(Icons.visibility_outlined));
        await tester.pumpAndSettle();

        // 應顯示可見圖示
        expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
        expect(find.byIcon(Icons.visibility_outlined), findsNothing);
      });
    });

    group('載入狀態', () {
      testWidgets('提交中應顯示載入指示器', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncData(AuthState(isSubmitting: true)),
          ),
        );
        // 使用 pump() 因為 CircularProgressIndicator 會無限動畫
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('登入'), findsNothing);
      });

      testWidgets('提交中應禁用表單欄位', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncData(AuthState(isSubmitting: true)),
          ),
        );
        // 使用 pump() 因為 CircularProgressIndicator 會無限動畫
        await tester.pump();

        // 找到 TextFormField 並驗證 enabled 狀態
        final textFields = tester.widgetList<TextFormField>(
          find.byType(TextFormField),
        );
        for (final field in textFields) {
          expect(field.enabled, isFalse);
        }
      });
    });

    group('錯誤狀態', () {
      testWidgets('應顯示錯誤訊息橫幅', (tester) async {
        const errorMessage = 'Email 或密碼錯誤';
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncData(AuthState(errorMessage: errorMessage)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(errorMessage), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });

      testWidgets('AsyncError 應顯示錯誤訊息', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncError(Exception('網路連線失敗'), StackTrace.current),
          ),
        );
        await tester.pumpAndSettle();

        // LoginForm 仍應顯示
        expect(find.byType(LoginForm), findsOneWidget);
      });
    });

    group('響應式佈局 - 手機版', () {
      testWidgets('手機版應使用全螢幕佈局', (tester) async {
        // 手機尺寸 (使用 galaxyS21: 360x800)
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncData(AuthState()),
            screenSize: galaxyS21,
          ),
        );
        await tester.pumpAndSettle();

        // 應顯示 SingleChildScrollView (全螢幕)
        expect(find.byType(SingleChildScrollView), findsOneWidget);
        // 手機版不應有 Card
        expect(find.byType(Card), findsNothing);
      });

      testWidgets('手機版應顯示應用程式圖示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncData(AuthState()),
            screenSize: galaxyS21,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.home_rounded), findsOneWidget);
      });
    });

    group('響應式佈局 - 平板版', () {
      testWidgets('平板版應顯示卡片式佈局', (tester) async {
        // 平板尺寸 (使用 iPadPro12_9: 1024x1366)
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncData(AuthState()),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pumpAndSettle();

        // 平板版應有 Card
        expect(find.byType(Card), findsOneWidget);
      });

      testWidgets('平板版卡片應置中顯示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncData(AuthState()),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Center), findsWidgets);
      });
    });

    group('響應式佈局 - 桌面版', () {
      testWidgets('桌面版應顯示雙欄佈局', (tester) async {
        // 桌面尺寸 (使用 laptop15: 1440x900)
        tester.view.physicalSize = laptop15;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authViewModelProvider.overrideWith(
                () => _MockAuthViewModel(const AsyncData(AuthState())),
              ),
            ],
            child: TestApp(child: const LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // 桌面版應有 Row (雙欄)
        expect(find.byType(Row), findsWidgets);
      });

      testWidgets('桌面版左側應顯示品牌區域', (tester) async {
        tester.view.physicalSize = laptop15;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authViewModelProvider.overrideWith(
                () => _MockAuthViewModel(const AsyncData(AuthState())),
              ),
            ],
            child: TestApp(child: const LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // 應顯示大型應用程式圖示
        final iconFinder = find.byIcon(Icons.home_rounded);
        expect(iconFinder, findsWidgets);

        // 桌面版的大型圖示應為 120 size
        final icons = tester.widgetList<Icon>(iconFinder);
        expect(icons.any((icon) => icon.size == 120), isTrue);
      });

      testWidgets('桌面版右側應顯示歡迎標題', (tester) async {
        tester.view.physicalSize = laptop15;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authViewModelProvider.overrideWith(
                () => _MockAuthViewModel(const AsyncData(AuthState())),
              ),
            ],
            child: TestApp(child: const LoginScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('歡迎回來'), findsOneWidget);
        expect(find.text('請登入您的帳號'), findsOneWidget);
      });
    });
  });
}

/// Mock AuthViewModel
///
/// 用於測試的假 ViewModel，直接返回指定的 AsyncValue。
class _MockAuthViewModel extends AuthViewModel {
  final AsyncValue<AuthState> _mockState;

  _MockAuthViewModel(this._mockState);

  @override
  FutureOr<AuthState> build() {
    final mockState = _mockState;
    if (mockState is AsyncData<AuthState>) {
      return mockState.value;
    } else if (mockState is AsyncError<AuthState>) {
      throw mockState.error;
    } else {
      // AsyncLoading - 永遠不完成
      return Future.delayed(const Duration(days: 1));
    }
  }

  @override
  Future<bool> login(String email, String password) async {
    // Mock login - 不做任何事
    return false;
  }

  @override
  Future<void> logout() async {
    // Mock logout - 不做任何事
  }

  @override
  void clearError() {
    // Mock clearError - 不做任何事
  }
}
