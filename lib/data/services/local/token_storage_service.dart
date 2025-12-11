/// Token 儲存服務
///
/// 管理認證 Token 的本地儲存、讀取、更新與刪除,使用 SharedPreferences 作為底層儲存機制
library;

import 'package:home_flow/data/services/local/shared_preferences_wrapper.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/utils/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'token_storage_service.g.dart';

/// Token Storage Service Provider
///
/// 提供 Token 儲存服務實例,使用 SharedPreferences 作為底層儲存
///
/// 拋出:
/// - [ConnectivityException] 當初始化失敗時
@riverpod
Future<TokenStorageService> tokenStorageService(Ref ref) async {
  final service = TokenStorageService();
  final result = await service.init();
  if (result case Error(:final error)) {
    throw error;
  }
  return service;
}

/// Token 儲存服務
///
/// 管理認證 Token 的本地儲存、讀取、更新與刪除,使用 SharedPreferences
/// 作為底層儲存機制。
///
/// 功能:
/// - 儲存完整的 AuthTokens (access token, refresh token, expires_at, token_type)
/// - 讀取儲存的 AuthTokens
/// - 僅更新 Access Token (用於 Token 刷新後)
/// - 清除所有 Token
///
/// 儲存格式:
/// - `auth_access_token`: Access Token 字串
/// - `auth_refresh_token`: Refresh Token 字串
/// - `auth_expires_at`: 過期時間 (milliseconds since epoch, UTC)
/// - `auth_token_type`: Token 類型 (通常為 "Bearer")
///
/// 測試支援:
/// - 可注入 [SharedPreferencesWrapper] 來測試異常處理路徑
///
/// 使用範例:
/// ```dart
/// final tokenStorage = await ref.read(tokenStorageServiceProvider.future);
///
/// // 儲存 Token
/// await tokenStorage.saveTokens(authTokens);
///
/// // 讀取 Token
/// final tokens = await tokenStorage.getTokens();
/// if (tokens != null && !tokens.isExpired) {
///   print('Token 有效');
/// }
///
/// // 刷新後僅更新 Access Token
/// await tokenStorage.updateAccessToken(
///   accessToken: newAccessToken,
///   expiresAt: newExpiresAt,
/// );
///
/// // 清除所有 Token (登出時)
/// await tokenStorage.clearTokens();
/// ```
class TokenStorageService {
  /// 建構 Token 儲存服務
  ///
  /// 參數:
  /// - [wrapper] 可選的 SharedPreferencesWrapper，用於測試注入
  TokenStorageService({SharedPreferencesWrapper? wrapper}) : _wrapper = wrapper;

  SharedPreferencesWrapper? _wrapper;

  /// 儲存 Key 常數
  static const String _accessTokenKey = 'auth_access_token';
  static const String _refreshTokenKey = 'auth_refresh_token';
  static const String _expiresAtKey = 'auth_expires_at';
  static const String _tokenTypeKey = 'auth_token_type';

  /// 初始化 SharedPreferences
  ///
  /// 如果已注入 wrapper 則直接返回成功，否則初始化 SharedPreferences
  /// Provider 會自動呼叫此方法。
  ///
  /// 返回:
  /// - [Result.ok] 當初始化成功時
  /// - [Result.error] 當初始化失敗時
  Future<Result<void>> init() async {
    // 如果已注入 wrapper，直接返回成功
    if (_wrapper != null) {
      return const Result.ok(null);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      _wrapper = DefaultSharedPreferencesWrapper(prefs);
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('初始化 Token 儲存失敗: $e'));
    }
  }

  /// 取得 wrapper (內部使用)
  SharedPreferencesWrapper get _prefs {
    if (_wrapper == null) {
      throw StateError('TokenStorageService 尚未初始化，請先呼叫 init()');
    }
    return _wrapper!;
  }

  /// 儲存完整的 AuthTokens
  ///
  /// 將 access token、refresh token、過期時間與 token type 全部儲存到
  /// SharedPreferences。
  ///
  /// 參數:
  /// - [tokens] 要儲存的 AuthTokens
  ///
  /// 返回:
  /// - [Result.ok] 當儲存成功時
  /// - [Result.error] 當儲存失敗時
  ///
  /// 範例:
  /// ```dart
  /// final tokens = AuthTokens(
  ///   accessToken: 'eyJ...',
  ///   refreshToken: 'eyJ...',
  ///   expiresAt: DateTime.now().add(Duration(hours: 1)).toUtc(),
  /// );
  /// final result = await tokenStorage.saveTokens(tokens);
  /// result.when(
  ///   onOk: (_) => print('儲存成功'),
  ///   onError: (e) => print('儲存失敗: $e'),
  /// );
  /// ```
  Future<Result<void>> saveTokens(AuthTokens tokens) async {
    try {
      await _prefs.setString(_accessTokenKey, tokens.accessToken);
      await _prefs.setString(_refreshTokenKey, tokens.refreshToken);
      await _prefs.setInt(
        _expiresAtKey,
        tokens.expiresAt.millisecondsSinceEpoch,
      );
      await _prefs.setString(_tokenTypeKey, tokens.tokenType);
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('儲存 Token 失敗: $e'));
    }
  }

  /// 讀取儲存的 AuthTokens
  ///
  /// 從 SharedPreferences 讀取所有 Token 相關資料並建構 AuthTokens 實例
  ///
  /// 返回:
  /// - [Result.ok] 包含 AuthTokens 實例當所有必要資料都存在時
  /// - [Result.error] 包含 NotFoundException 當任何必要資料不存在時
  ///
  /// 注意: 此方法不檢查 Token 是否過期,僅讀取儲存的資料。
  /// 使用者應自行檢查 `isExpired` 或 `isExpiringSoon`。
  ///
  /// 範例:
  /// ```dart
  /// final result = await tokenStorage.getTokens();
  /// result.when(
  ///   onOk: (tokens) {
  ///     if (tokens.isExpired) {
  ///       print('Token 已過期,需要刷新');
  ///     } else {
  ///       print('Token 有效,可使用');
  ///     }
  ///   },
  ///   onError: (e) => print('未登入或 Token 已清除'),
  /// );
  /// ```
  Future<Result<AuthTokens>> getTokens() async {
    try {
      final accessToken = _prefs.getString(_accessTokenKey);
      final refreshToken = _prefs.getString(_refreshTokenKey);
      final expiresAtMs = _prefs.getInt(_expiresAtKey);
      final tokenType = _prefs.getString(_tokenTypeKey) ?? 'Bearer';

      // 若任何必要資料不存在,返回 Error
      if (accessToken == null || refreshToken == null || expiresAtMs == null) {
        return const Result.error(NotFoundException('未找到儲存的 Token'));
      }

      return Result.ok(
        AuthTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
          expiresAt: DateTime.fromMillisecondsSinceEpoch(
            expiresAtMs,
            isUtc: true,
          ),
          tokenType: tokenType,
        ),
      );
    } on Exception catch (e) {
      return Result.error(ConnectivityException('讀取 Token 失敗: $e'));
    }
  }

  /// 僅更新 Access Token (用於 Token 刷新)
  ///
  /// 當使用 Refresh Token 刷新 Access Token 時,僅更新 access token 與
  /// expires_at,不影響 refresh token。
  ///
  /// 參數:
  /// - [accessToken] 新的 Access Token
  /// - [expiresAt] 新的過期時間 (UTC)
  ///
  /// 返回:
  /// - [Result.ok] 當更新成功時
  /// - [Result.error] 當更新失敗時
  ///
  /// 範例:
  /// ```dart
  /// // Token 刷新後
  /// final result = await tokenStorage.updateAccessToken(
  ///   accessToken: newAccessToken,
  ///   expiresAt: DateTime.now().add(Duration(hours: 1)).toUtc(),
  /// );
  /// ```
  Future<Result<void>> updateAccessToken({
    required String accessToken,
    required DateTime expiresAt,
  }) async {
    try {
      await _prefs.setString(_accessTokenKey, accessToken);
      await _prefs.setInt(_expiresAtKey, expiresAt.millisecondsSinceEpoch);
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('更新 Access Token 失敗: $e'));
    }
  }

  /// 清除所有 Token
  ///
  /// 刪除所有儲存的 Token 相關資料,通常在登出或 Refresh Token 失敗時呼叫
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  ///
  /// 範例:
  /// ```dart
  /// // 登出時
  /// final result = await tokenStorage.clearTokens();
  ///
  /// // Refresh Token 失敗時
  /// final refreshResult = await authRepo.refreshTokens();
  /// if (refreshResult.isError) {
  ///   await tokenStorage.clearTokens();
  ///   // 導向登入頁
  /// }
  /// ```
  Future<Result<void>> clearTokens() async {
    try {
      await _prefs.remove(_accessTokenKey);
      await _prefs.remove(_refreshTokenKey);
      await _prefs.remove(_expiresAtKey);
      await _prefs.remove(_tokenTypeKey);
      return const Result.ok(null);
    } on Exception catch (e) {
      return Result.error(ConnectivityException('清除 Token 失敗: $e'));
    }
  }
}
