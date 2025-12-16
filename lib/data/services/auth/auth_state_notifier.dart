/// 認證狀態通知器
///
/// 使用 ChangeNotifier 管理同步的認證狀態,供 GoRouter 的 refreshListenable 使用
///
/// 解決 async redirect 阻塞主執行緒的問題
library;

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_state_notifier.g.dart';

/// 認證狀態枚舉
///
/// 表示應用程式的認證狀態：
/// - [initial]: 尚未檢查認證狀態（應用程式啟動中）
/// - [authenticated]: 已認證（有效的 Token）
/// - [unauthenticated]: 未認證（無 Token 或 Token 已過期）
enum AuthStatus {
  /// 初始化中，尚未檢查認證狀態
  initial,

  /// 已認證
  authenticated,

  /// 未認證
  unauthenticated,
}

/// AuthStateNotifier Provider
///
/// 提供全域的認證狀態通知器實例。
/// 使用 `keepAlive: true` 確保在整個應用程式生命週期內保持單例。
///
/// 注意：生成的 provider 名稱為 `authStateProvider`（移除 Notifier 後綴）。
///
/// 範例:
/// ```dart
/// // 讀取當前認證狀態
/// final authState = ref.read(authStateProvider);
/// if (authState.isAuthenticated) {
///   // 已登入
/// }
///
/// // 用於 GoRouter refreshListenable
/// GoRouter(
///   refreshListenable: ref.watch(authStateProvider),
/// )
/// ```
@Riverpod(keepAlive: true)
AuthStateNotifier authStateNotifier(Ref ref) {
  return AuthStateNotifier();
}

/// 認證狀態通知器
///
/// 管理同步的認證狀態，當狀態變更時通知監聽者。
/// 用於 GoRouter 的 refreshListenable，實現路由守衛的響應式更新。
///
/// 設計目的：
/// - 提供同步的認證狀態查詢，避免在 GoRouter redirect 中使用 async
/// - 當認證狀態變更時（登入/登出），自動觸發路由重新評估
///
/// 使用流程：
/// 1. App 啟動時，狀態為 [AuthStatus.initial]
/// 2. SplashScreen 完成初始化後，呼叫 [updateStatus] 設定實際狀態
/// 3. 登入成功時，呼叫 `updateStatus(true)`
/// 4. 登出時，呼叫 `updateStatus(false)`
///
/// 範例:
/// ```dart
/// // 登入成功後
/// ref.read(authStateNotifierProvider).updateStatus(true);
///
/// // 登出後
/// ref.read(authStateNotifierProvider).updateStatus(false);
/// ```
class AuthStateNotifier extends ChangeNotifier {
  AuthStatus _status = AuthStatus.initial;

  /// 當前認證狀態
  AuthStatus get status => _status;

  /// 是否已完成初始化
  ///
  /// 返回 `true` 表示已知道認證狀態（authenticated 或 unauthenticated）。
  /// 返回 `false` 表示仍在初始化中。
  bool get isInitialized => _status != AuthStatus.initial;

  /// 是否已認證
  ///
  /// 返回 `true` 表示使用者已登入且 Token 有效。
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// 更新認證狀態
  ///
  /// 根據登入狀態更新內部狀態，並在狀態變更時通知監聽者。
  ///
  /// 參數:
  /// - [isLoggedIn] 是否已登入
  ///
  /// 範例:
  /// ```dart
  /// // 初始化完成，使用者已登入
  /// authStateNotifier.updateStatus(true);
  ///
  /// // 登出
  /// authStateNotifier.updateStatus(false);
  /// ```
  void updateStatus(bool isLoggedIn) {
    final newStatus = isLoggedIn
        ? AuthStatus.authenticated
        : AuthStatus.unauthenticated;

    if (_status != newStatus) {
      _status = newStatus;
      notifyListeners();
    }
  }

  /// 重置為初始狀態
  ///
  /// 將狀態重置為 [AuthStatus.initial]。
  /// 通常用於測試或需要重新初始化的情況。
  void reset() {
    if (_status != AuthStatus.initial) {
      _status = AuthStatus.initial;
      notifyListeners();
    }
  }
}
