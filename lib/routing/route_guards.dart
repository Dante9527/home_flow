/// 路由守衛
///
/// 定義應用程式的路由守衛邏輯,用於控制路由訪問權限
///
/// 使用同步檢查避免阻塞主執行緒
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/services/auth/auth_state_notifier.dart';
import 'route_paths.dart';

/// 路由守衛輔助類別
///
/// 提供路由守衛相關的靜態方法,用於 GoRouter 的 redirect 配置
///
/// 使用 [AuthStateNotifier] 進行同步狀態檢查，避免 async 操作阻塞主執行緒
abstract final class RouteGuards {
  /// 認證守衛（同步版本）
  ///
  /// 使用已快取的 [AuthStateNotifier] 狀態進行同步檢查。
  /// 此方法為同步函數，不會阻塞主執行緒。
  ///
  /// 路由邏輯：
  /// 1. 尚未初始化 → 只允許 Splash 頁面
  /// 2. 在 Splash 頁面且已初始化 → 不重導向（由 SplashScreen 處理導航）
  /// 3. 未認證且不在登入頁 → 重導向到登入頁面
  /// 4. 已認證且在登入頁 → 重導向到首頁
  /// 5. 其他情況 → 不重導向
  ///
  /// 參數:
  /// - [ref] Riverpod 的 Ref,用於存取 Provider
  /// - [state] GoRouter 的路由狀態
  ///
  /// 返回:
  /// - 重導向路徑字串,或 `null` 表示不重導向
  ///
  /// 範例:
  /// ```dart
  /// GoRouter(
  ///   redirect: (context, state) => RouteGuards.authGuard(ref, state),
  ///   refreshListenable: ref.watch(authStateProvider),
  /// )
  /// ```
  static String? authGuard(Ref ref, GoRouterState state) {
    final authState = ref.read(authStateProvider);
    final currentPath = state.uri.path;

    // 檢查是否為特殊頁面
    final isOnSplashPage = currentPath == RoutePaths.splash;
    final isOnLoginPage = currentPath == RoutePaths.login;

    // 1. 尚未初始化時,只允許 Splash 頁面
    if (!authState.isInitialized) {
      return isOnSplashPage ? null : RoutePaths.splash;
    }

    // 2. 在 Splash 頁面但已初始化 → 讓 SplashScreen 處理導航
    if (isOnSplashPage) {
      return null;
    }

    final isAuthenticated = authState.isAuthenticated;

    // 3. 未認證且不在登入頁面 → 重導向到登入頁面
    if (!isAuthenticated && !isOnLoginPage) {
      return RoutePaths.login;
    }

    // 4. 已認證但在登入頁面 → 重導向到首頁
    if (isAuthenticated && isOnLoginPage) {
      return RoutePaths.home;
    }

    // 5. 其他情況不進行重導向
    return null;
  }
}
