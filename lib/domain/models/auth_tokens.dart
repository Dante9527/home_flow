/// 認證 Token 模型
///
/// 描述 Access/Refresh Token 與過期時間的資料封裝,用於管理 API 請求授權與自動刷新策略。
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_tokens.freezed.dart';

/// 認證 Token 封裝
///
/// 包含 access token、refresh token 與過期時間。用於管理使用者認證狀態與
/// API 請求授權
///
/// Token 過期策略:
/// - Access Token: 短期有效 (通常 1-2 小時),用於 API 請求授權
/// - Refresh Token: 長期有效 (通常 7-30 天),用於取得新的 Access Token
/// - 當 Access Token 即將過期 (< 5 分鐘) 時,應預先刷新
/// - 當 Refresh Token 過期時,使用者需要重新登入
///
/// 欄位:
/// - [accessToken] Access Token,用於 API 請求的 Authorization header
/// - [refreshToken] Refresh Token,用於取得新的 Access Token
/// - [expiresAt] Access Token 過期時間 (UTC),用於判斷是否需要刷新
/// - [tokenType] Token 類型,通常為 "Bearer"
///
/// 範例:
/// ```dart
/// final tokens = AuthTokens(
///   accessToken: 'eyJhbGciOiJIUzI1NiIs...',
///   refreshToken: 'eyJhbGciOiJIUzI1NiIs...',
///   expiresAt: DateTime.now().add(Duration(hours: 1)).toUtc(),
///   tokenType: 'Bearer',
/// );
///
/// // 檢查 Token 是否已過期
/// if (tokens.isExpired) {
///   print('Token 已過期,需要刷新');
/// }
///
/// // 檢查 Token 是否即將過期 (5 分鐘內)
/// if (tokens.isExpiringSoon) {
///   print('Token 即將過期,建議預先刷新');
/// }
///
/// // 取得剩餘有效時間
/// print('Token 剩餘 ${tokens.timeUntilExpiry.inMinutes} 分鐘');
///
/// // 使用自動生成的 copyWith 刷新 accessToken
/// final refreshed = tokens.copyWith(
///   accessToken: 'new_access_token',
///   expiresAt: DateTime.now().add(Duration(hours: 1)).toUtc(),
/// );
/// ```
@freezed
abstract class AuthTokens with _$AuthTokens {
  /// 用於自訂方法的私有建構子
  const AuthTokens._();

  /// 建構 AuthTokens 實例
  ///
  /// 參數:
  /// - [accessToken] Access Token 字串
  /// - [refreshToken] Refresh Token 字串
  /// - [expiresAt] Access Token 過期時間,必須為 UTC 時間
  /// - [tokenType] Token 類型,預設為 "Bearer"
  @Assert('accessToken != ""', 'accessToken 不可為空')
  @Assert('refreshToken != ""', 'refreshToken 不可為空')
  const factory AuthTokens({
    required String accessToken,
    required String refreshToken,
    required DateTime expiresAt,
    @Default('Bearer') String tokenType,
  }) = _AuthTokens;

  /// 檢查 Access Token 是否已過期
  ///
  /// 透過比較當前 UTC 時間與 [expiresAt] 判斷。
  ///
  /// 返回 `true` 表示 Token 已過期,需要使用 Refresh Token 刷新。
  bool get isExpired => DateTime.now().toUtc().isAfter(expiresAt);

  /// 檢查 Access Token 是否即將過期 (5 分鐘內)
  ///
  /// 用於預先刷新策略:當 Token 即將過期但尚未過期時,可主動刷新以避免
  /// API 請求失敗。
  ///
  /// 返回 `true` 表示 Token 將在 5 分鐘內過期,建議預先刷新。
  ///
  /// 範例:
  /// ```dart
  /// // 在 AuthInterceptor 中預先刷新
  /// if (tokens.isExpiringSoon && !tokens.isExpired) {
  ///   final newTokens = await authRepository.refreshTokens();
  ///   // 使用新 Token 發送請求
  /// }
  /// ```
  bool get isExpiringSoon {
    final now = DateTime.now().toUtc();
    final fiveMinutesLater = now.add(const Duration(minutes: 5));
    return !expiresAt.isAfter(fiveMinutesLater);
  }

  /// 計算 Token 剩餘有效時間
  ///
  /// 回傳從當前時間到 [expiresAt] 的時間差。
  ///
  /// 若已過期,回傳負數 Duration。
  ///
  /// 範例:
  /// ```dart
  /// final remaining = tokens.timeUntilExpiry;
  /// if (remaining.isNegative) {
  ///   print('Token 已過期');
  /// } else {
  ///   print('Token 剩餘 ${remaining.inMinutes} 分鐘');
  /// }
  /// ```
  Duration get timeUntilExpiry {
    final now = DateTime.now().toUtc();
    return expiresAt.difference(now);
  }

  @override
  String toString() {
    return 'AuthTokens(accessToken: $accessToken, refreshToken: $refreshToken, '
        'expiresAt: $expiresAt, tokenType: $tokenType, '
        'isExpired: $isExpired, isExpiringSoon: $isExpiringSoon)';
  }
}
