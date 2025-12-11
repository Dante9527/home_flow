/// 認證資料儲存庫介面
///
/// 定義認證流程與使用者資料管理的抽象層,包含登入、註冊、登出與 Token 儲存等操作。
library;

import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/utils/result.dart';

/// 認證資料儲存庫介面,定義認證流程與使用者資料管理契約
///
/// 所有方法可能拋出:
/// - [AuthenticationException] 當憑證無效或 Token 被撤銷
/// - [ConnectivityException] 當網路連線失敗或 API 無響應時
/// - [ValidationException] 當輸入資料格式不符或缺少必要欄位時
abstract class AuthRepository {
  /// 使用電子郵件和密碼登入
  ///
  /// 呼叫登入 API,驗證使用者憑證,取得 Access Token 與 Refresh Token。
  /// 成功登入後會自動儲存使用者資料與 Token 到本地。
  ///
  /// 參數:
  /// - [email] 使用者電子郵件
  /// - [password] 使用者密碼
  ///
  /// 返回 [Result]:
  /// - Success: 包含使用者資料與 Token 的 Record (`user`, `tokens`)
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [AuthenticationException] 當登入憑證錯誤時 (帳號或密碼錯誤)
  /// - [ConnectivityException] 當網路連線失敗或 API 錯誤時
  /// - [ValidationException] 當 email 或 password 格式無效時
  ///
  /// 範例:
  /// ```dart
  /// final result = await authRepo.login(
  ///   email: 'user@example.com',
  ///   password: 'password123',
  /// );
  /// result.when(
  ///   onOk: (data) {
  ///     print('歡迎回來,${data.user.name}!');
  ///     print('Token 類型: ${data.tokens.tokenType}');
  ///   },
  ///   onError: (error) {
  ///     if (error is AuthenticationException) {
  ///       print('帳號或密碼錯誤');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Result<({User user, AuthTokens tokens})>> login({
    required String email,
    required String password,
  });

  /// 註冊新使用者
  ///
  /// 建立新的使用者帳號,包含 email、名稱、密碼。註冊成功後會自動登入並
  /// 儲存使用者資料與 Token 到本地。
  ///
  /// 參數:
  /// - [email] 使用者電子郵件,必須唯一
  /// - [name] 使用者顯示名稱
  /// - [password] 使用者密碼,需符合安全性要求
  ///
  /// 返回 [Result]:
  /// - Success: 包含使用者資料與 Token 的 Record (`user`, `tokens`)
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConflictException] 當 email 已被其他使用者使用時
  /// - [ConnectivityException] 當網路連線失敗或 API 錯誤時
  /// - [ValidationException] 當輸入資料不符合驗證規則時
  ///   * email 格式無效
  ///   * password 太短或不符合安全性要求
  ///   * name 為空
  ///
  /// 範例:
  /// ```dart
  /// final result = await authRepo.register(
  ///   email: 'newuser@example.com',
  ///   name: 'John Doe',
  ///   password: 'SecurePass123!',
  /// );
  /// result.when(
  ///   onOk: (data) => print('註冊成功,歡迎 ${data.user.name}!'),
  ///   onError: (error) {
  ///     if (error is ConflictException) {
  ///       print('此 email 已被使用');
  ///     } else if (error is ValidationException) {
  ///       print('驗證失敗: ${error.message}');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Result<({User user, AuthTokens tokens})>> register({
    required String email,
    required String name,
    required String password,
  });

  /// 登出當前使用者
  ///
  /// 清除本地儲存的 Token 與使用者資料,並通知後端伺服器登出 (使 Token 失效)。
  ///
  /// 登出流程:
  /// 1. 呼叫後端登出 API (若失敗則記錄錯誤但繼續)
  /// 2. 清除本地 Token (TokenStorageService)
  /// 3. 清除本地使用者資料 (CacheService)
  ///
  /// 返回 [Result]:
  /// - Success: 登出成功
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當網路連線失敗時 (僅記錄,不影響本地清除)
  ///
  /// 範例:
  /// ```dart
  /// final result = await authRepo.logout();
  /// result.when(
  ///   onOk: (_) => router.go('/login'),
  ///   onError: (error) => print('登出失敗: $error'),
  /// );
  /// ```
  Future<Result<void>> logout();

  /// 刷新 Access Token
  ///
  /// 使用 Refresh Token 取得新的 Access Token。當 Access Token 過期或即將
  /// 過期時呼叫此方法。
  ///
  /// 刷新流程:
  /// 1. 從本地讀取現有 Refresh Token
  /// 2. 呼叫後端刷新 API
  /// 3. 取得新的 Access Token 與 Refresh Token
  /// 4. 儲存新 Token 到本地
  ///
  /// 返回 [Result]:
  /// - Success: 新的 AuthTokens
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [AuthenticationException] 當 Refresh Token 無效、過期或撤銷時
  ///   * 此時應清除所有認證資料並導向登入頁
  /// - [ConnectivityException] 當網路連線失敗或 API 錯誤時
  ///
  /// 範例:
  /// ```dart
  /// final result = await authRepo.refreshTokens();
  /// result.when(
  ///   onOk: (tokens) => print('Token 刷新成功,新的過期時間: ${tokens.expiresAt}'),
  ///   onError: (error) {
  ///     if (error is AuthenticationException) {
  ///       // Refresh Token 無效,清除資料並導向登入
  ///       await authRepo.clearAuthData();
  ///       router.go('/login');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Result<AuthTokens>> refreshTokens();

  /// 取得當前已登入的使用者資料
  ///
  /// 從本地快取讀取使用者資料。若無快取或使用者未登入,返回 null。
  ///
  /// 此方法不會呼叫 API,僅從本地快取讀取,因此速度很快且不需網路連線。
  ///
  /// 返回當前登入的 User,若未登入則返回 null。
  ///
  /// 範例:
  /// ```dart
  /// final user = await authRepo.getCurrentUser();
  /// if (user != null) {
  ///   print('目前登入使用者: ${user.name}');
  /// } else {
  ///   print('尚未登入');
  /// }
  /// ```
  Future<User?> getCurrentUser();

  /// 儲存使用者資料與 Token 到本地
  ///
  /// 將使用者資料儲存到 CacheService,Token 儲存到 TokenStorageService。
  /// 通常在登入或註冊成功後呼叫。
  ///
  /// 參數:
  /// - [user] 使用者資料
  /// - [tokens] 認證 Token
  ///
  /// 返回 [Result]:
  /// - Success: 儲存成功
  /// - Failure: 包含錯誤原因
  ///
  /// 範例:
  /// ```dart
  /// final result = await authRepo.saveAuthData(
  ///   user: currentUser,
  ///   tokens: newTokens,
  /// );
  /// result.when(
  ///   onOk: (_) => print('認證資料已儲存'),
  ///   onError: (error) => print('儲存失敗: $error'),
  /// );
  /// ```
  Future<Result<void>> saveAuthData({
    required User user,
    required AuthTokens tokens,
  });

  /// 清除本地所有認證資料
  ///
  /// 清除 TokenStorageService 中的 Token 與 CacheService 中的使用者資料。
  /// 通常在以下情況呼叫:
  /// - 登出時
  /// - Refresh Token 失敗時
  /// - 使用者手動清除資料時
  ///
  /// 返回 [Result]:
  /// - Success: 清除成功
  /// - Failure: 包含錯誤原因
  ///
  /// 範例:
  /// ```dart
  /// final result = await authRepo.clearAuthData();
  /// result.when(
  ///   onOk: (_) => print('所有認證資料已清除'),
  ///   onError: (error) => print('清除失敗: $error'),
  /// );
  /// ```
  Future<Result<void>> clearAuthData();

  /// 檢查是否已登入 (本地有有效 Token)
  ///
  /// 檢查本地是否儲存有 Token,且 Token 尚未過期。
  ///
  /// 返回:
  /// `true` 表示已登入且 Token 有效,`false` 表示未登入或 Token 已過期。
  ///
  /// 此方法僅檢查本地 Token,不驗證 Token 是否仍然有效 (不呼叫 API)。
  /// 實際驗證會在 API 請求時由後端進行。
  ///
  /// 範例:
  /// ```dart
  /// final isLoggedIn = await authRepo.isLoggedIn();
  /// if (isLoggedIn) {
  ///   // 導向首頁
  ///   router.go('/home');
  /// } else {
  ///   // 導向登入頁
  ///   router.go('/login');
  /// }
  /// ```
  Future<bool> isLoggedIn();
}
