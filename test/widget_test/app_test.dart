/// HomeFlow 應用程式煙霧測試
///
/// 驗證 `HomeFlowApp` 能正確啟動並渲染基本畫面。
///
/// ## 測試涵蓋範圍
/// - App 能正確初始化
/// - MaterialApp 正確渲染
///
/// ## 注意事項
/// - 使用 mock providers 避免 async 初始化問題
/// - 模擬已初始化但未登入狀態，預期會顯示登入頁面
///
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/app.dart';
import 'package:home_flow/data/repositories/auth_repository_impl.dart';
import 'package:home_flow/data/services/app/app_initializer.dart';
import 'package:home_flow/data/services/auth/auth_state_notifier.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/domain/repositories/auth_repository.dart';
import 'package:home_flow/utils/result.dart';

/// 測試用 Fake AuthRepository
///
/// 模擬未登入狀態,用於 smoke test
class _FakeAuthRepository implements AuthRepository {
  @override
  Future<bool> isLoggedIn() async => false;

  @override
  Future<Result<({User user, AuthTokens tokens})>> login({
    required String email,
    required String password,
  }) async => throw UnimplementedError();

  @override
  Future<Result<({User user, AuthTokens tokens})>> register({
    required String email,
    required String name,
    required String password,
  }) async => throw UnimplementedError();

  @override
  Future<Result<void>> logout() async => throw UnimplementedError();

  @override
  Future<Result<AuthTokens>> refreshTokens() async =>
      throw UnimplementedError();

  @override
  Future<User?> getCurrentUser() async => null;

  @override
  Future<Result<void>> saveAuthData({
    required User user,
    required AuthTokens tokens,
  }) async => throw UnimplementedError();

  @override
  Future<Result<void>> clearAuthData() async => throw UnimplementedError();
}

void main() {
  testWidgets('HomeFlowApp smoke test', (WidgetTester tester) async {
    // 建立已初始化的 AuthStateNotifier（模擬未登入狀態）
    final authStateNotifier = AuthStateNotifier();
    authStateNotifier.updateStatus(false); // 未登入

    // 建立應用程式，使用 mock providers 避免 async 初始化問題
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // 覆蓋 AuthStateNotifier（已設為未登入狀態）
          authStateProvider.overrideWithValue(authStateNotifier),
          // 覆蓋 AppInitializer（直接返回未登入結果）
          appInitializerProvider.overrideWith(
            (ref) async => const InitializationResult(isLoggedIn: false),
          ),
          // 覆蓋 AuthRepository
          authRepositoryProvider.overrideWith(
            (_) async => _FakeAuthRepository(),
          ),
        ],
        child: const HomeFlowApp(),
      ),
    );

    // 等待所有非同步操作完成
    await tester.pumpAndSettle();

    // 驗證應用程式能正常啟動
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
