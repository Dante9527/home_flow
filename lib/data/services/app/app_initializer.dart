/// 應用程式初始化服務
///
/// 集中管理所有需要在啟動時初始化的 async 服務，
/// 確保在路由守衛執行前所有依賴都已就緒
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../auth/auth_state_notifier.dart';
import '../local/hive_service.dart';
import '../local/sqlite_service.dart';
import '../local/token_storage_service.dart';

part 'app_initializer.g.dart';

/// 初始化結果
///
/// 包含應用程式初始化完成後的狀態資訊。
class InitializationResult {
  /// 是否已登入
  final bool isLoggedIn;

  /// 建構初始化結果
  const InitializationResult({required this.isLoggedIn});
}

/// AppInitializer Provider
///
/// 執行應用程式初始化流程，包含：
/// 1. 初始化 TokenStorageService（SharedPreferences）
/// 2. 初始化 HiveService（Hive 快取層）
/// 3. 初始化 SqliteService（SQLite 離線持久化）
/// 4. 檢查登入狀態
/// 5. 更新 AuthStateNotifier
///
/// 此 provider 應在 SplashScreen 中被 watch，
/// 完成後 SplashScreen 會導航到適當的頁面。
///
/// 範例:
/// ```dart
/// // 在 SplashScreen 中
/// final initAsync = ref.watch(appInitializerProvider);
///
/// initAsync.when(
///   data: (result) {
///     if (result.isLoggedIn) {
///       context.go(RoutePaths.home);
///     } else {
///       context.go(RoutePaths.login);
///     }
///   },
///   loading: () => CircularProgressIndicator(),
///   error: (e, _) => ErrorWidget(error: e),
/// );
/// ```
@riverpod
Future<InitializationResult> appInitializer(Ref ref) async {
  // 1. 同時啟動所有獨立的 Provider（避免 async gap）
  final tokenStorageFuture = ref.watch(tokenStorageServiceProvider.future);
  final hiveFuture = ref.watch(hiveServiceProvider.future);
  final sqliteFuture = ref.watch(sqliteServiceProvider.future);

  // 2. 並發等待所有服務初始化完成
  final results = await Future.wait([
    tokenStorageFuture,
    hiveFuture,
    sqliteFuture,
  ]);

  final tokenStorage = results[0] as TokenStorageService;

  // 3. 檢查登入狀態
  final tokensResult = await tokenStorage.getTokens();
  final isLoggedIn = tokensResult.fold(
    onOk: (tokens) => !tokens.isExpired,
    onError: (_) => false,
  );

  // 4. 更新 AuthStateNotifier（同步狀態）
  final authStateNotifier = ref.read(authStateProvider);
  authStateNotifier.updateStatus(isLoggedIn);

  return InitializationResult(isLoggedIn: isLoggedIn);
}
