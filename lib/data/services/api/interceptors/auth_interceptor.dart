/// JWT 認證攔截器
///
/// 自動為 HTTP 請求添加 JWT Token,處理 Token 過期時的自動刷新與重試邏輯
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/data/services/auth/token_refresh_service.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/utils/result.dart';
import 'package:logger/logger.dart';

/// 認證攔截器
///
/// JWT Token 管理功能
class AuthInterceptor extends Interceptor {
  final Ref _ref;
  final Logger _logger = Logger();

  /// 建立重試用 Dio 的工廠 (方便測試與客製化)
  final Dio Function(BaseOptions options) _dioBuilder;

  /// Token 刷新服務 (避免循環依賴)
  late final TokenRefreshService _tokenRefreshService;

  /// 認證失效時的導頁/事件回呼
  final void Function()? _onAuthFailure;

  /// Token 刷新鎖 (避免併發刷新)
  ///
  /// 當多個請求同時收到 401 錯誤時,使用此 Future 確保只執行一次刷新
  /// 第一個請求執行刷新,其他請求等待此 Future 完成
  Future<AuthTokens?>? _refreshFuture;

  AuthInterceptor(
    this._ref, {
    void Function()? onAuthFailure,
    Dio Function(BaseOptions options)? dioBuilder,
  }) : _onAuthFailure = onAuthFailure,
       _dioBuilder = dioBuilder ?? _defaultDioBuilder {
    _tokenRefreshService = _ref.read(tokenRefreshServiceProvider);
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // 排除不需要 Token 的公開端點
    if (_isPublicEndpoint(options.path)) {
      return handler.next(options);
    }

    try {
      final tokens = await _getStoredTokens();

      // 未登入,直接放行 (API 會返回 401)
      if (tokens == null) {
        _logger.d('未找到 Token,放行請求: ${options.path}');
        return handler.next(options);
      }

      // 根據 Token 狀態決定處理策略
      final effectiveTokens = await _handleTokenState(tokens, options.path);

      // 設置 Authorization header
      if (effectiveTokens != null) {
        _setAuthHeader(options, effectiveTokens);
      }

      handler.next(options);
    } catch (e) {
      _logger.e('AuthInterceptor onRequest 錯誤: $e');
      handler.next(options);
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // 僅處理 401 錯誤
    if (!_shouldHandle401Error(err)) {
      _safeNext(handler, err);
      return;
    }

    _logger.w('收到 401 錯誤,嘗試刷新 Token: ${err.requestOptions.path}');

    try {
      await _handleUnauthorizedError(err, handler);
    } catch (e) {
      _logger.e('Token 刷新或重試失敗: $e');
      _safeNext(handler, err);
    }
  }

  /// 檢查是否應該處理 401 錯誤
  ///
  /// 排除非 401 錯誤和公開端點
  ///
  /// 參數:
  /// - [err] Dio 錯誤物件
  ///
  /// 返回:
  /// - [bool] 是否應該處理此 401 錯誤
  bool _shouldHandle401Error(DioException err) {
    if (err.response?.statusCode != 401) {
      return false;
    }

    if (_isPublicEndpoint(err.requestOptions.path)) {
      return false;
    }

    return true;
  }

  /// 處理未授權錯誤 (401)
  ///
  /// 嘗試刷新 Token 並重試原請求,若失敗則清除認證資料
  Future<void> _handleUnauthorizedError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // 1. 刷新 Token (使用併發鎖)
    final newTokens = await _refreshTokenIfNeeded();

    if (newTokens == null) {
      await _handleTokenRefreshFailure(handler, err);
      return;
    }

    // 2. 使用新 Token 重試原請求
    await _retryRequestWithNewToken(err, newTokens, handler);
  }

  /// 處理 Token 刷新失敗
  ///
  /// 清除認證資料並傳遞原始錯誤
  Future<void> _handleTokenRefreshFailure(
    ErrorInterceptorHandler handler,
    DioException err,
  ) async {
    _logger.e('Token 刷新失敗,清除認證資料');
    await _handleRefreshFailure();
    _safeNext(handler, err);
  }

  /// 使用新 Token 重試請求
  ///
  /// 建立新的 Dio 實例避免循環攔截,並執行重試
  Future<void> _retryRequestWithNewToken(
    DioException err,
    AuthTokens newTokens,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    _setAuthHeader(options, newTokens);

    _logger.d('使用新 Token 重試請求: ${options.path}');

    final dio = _createRetryDioClient(options);
    final response = await dio.fetch(options);

    _logger.d('重試成功: ${options.path}');
    handler.resolve(response);
  }

  /// 建立用於重試的 Dio 客戶端
  ///
  /// 建立不含攔截器的新 Dio 實例,避免循環攔截
  Dio _createRetryDioClient(RequestOptions options) {
    return _dioBuilder(
      BaseOptions(
        baseUrl: options.baseUrl,
        connectTimeout: options.connectTimeout,
        receiveTimeout: options.receiveTimeout,
        sendTimeout: options.sendTimeout,
      ),
    );
  }

  /// 刷新 Token (併發安全)
  ///
  /// 使用 Future 鎖確保多個併發請求只刷新一次 Token
  /// 第一個請求執行刷新,其他請求等待結果
  Future<AuthTokens?> _refreshTokenIfNeeded() async {
    // 如果已有進行中的刷新,等待結果
    if (_refreshFuture != null) {
      _logger.d('已有進行中的 Token 刷新,等待結果');
      return await _refreshFuture;
    }

    // 建立新的刷新 Future
    _refreshFuture = _performTokenRefresh();

    try {
      final result = await _refreshFuture;
      return result;
    } finally {
      // 清除鎖
      _refreshFuture = null;
    }
  }

  /// 實際執行 Token 刷新
  ///
  /// 透過 TokenRefreshService 呼叫刷新 API
  Future<AuthTokens?> _performTokenRefresh() async {
    // 使用 TokenRefreshService 執行刷新
    final result = await _tokenRefreshService.refreshTokens();

    return result.fold(
      onOk: (newTokens) {
        _logger.d('Token 刷新成功');
        return newTokens;
      },
      onError: (error) {
        if (error is AuthenticationException) {
          _logger.e('Refresh Token 無效: ${error.message}');
        } else {
          _logger.e('Token 刷新失敗: $error');
        }
        return null;
      },
    );
  }

  /// 處理 Token 刷新失敗
  ///
  /// 清除所有認證資料 (Token + User),並透過回呼通知上層執行導頁
  Future<void> _handleRefreshFailure() async {
    _logger.w('Refresh Token 失敗,清除認證資料');

    final tokenStorage = await _ref.read(tokenStorageServiceProvider.future);
    final clearTokensResult = await tokenStorage.clearTokens();
    if (clearTokensResult case Error(:final error)) {
      _logger.e('清除 Token 失敗: $error');
    }

    final cache = await _ref.read(cacheServiceProvider.future);
    final clearUserResult = await cache.clearUser();
    if (clearUserResult case Error(:final error)) {
      _logger.e('清除使用者資料失敗: $error');
    }

    _logger.w('需要重新登入,已清除本地認證資料');
    _onAuthFailure?.call();
  }

  /// 檢查是否為公開端點 (不需要 Token)
  ///
  /// 公開端點包含登入、註冊、忘記密碼等不需認證的 API
  bool _isPublicEndpoint(String path) {
    const publicPaths = [
      '/auth/login',
      '/auth/register',
      '/auth/forgot-password',
      '/auth/reset-password',
      '/auth/verify-email',
    ];

    return publicPaths.any((p) => path.contains(p));
  }

  void _safeNext(ErrorInterceptorHandler handler, DioException err) {
    try {
      handler.next(err);
    } catch (e, stackTrace) {
      _logger.w('?? 無下游攔截器時忽略錯誤傳遞異常: $e', error: e, stackTrace: stackTrace);
    }
  }

  static Dio _defaultDioBuilder(BaseOptions options) {
    return Dio(options);
  }

  /// 獲取儲存的 Token
  ///
  /// 從 Token Storage 讀取當前的認證 Token
  ///
  /// 返回:
  /// - [AuthTokens?] Token 資料,若未登入則為 null
  Future<AuthTokens?> _getStoredTokens() async {
    final tokenStorage = await _ref.read(tokenStorageServiceProvider.future);
    final result = await tokenStorage.getTokens();
    return result.fold(onOk: (tokens) => tokens, onError: (_) => null);
  }

  /// 根據 Token 狀態決定處理策略
  ///
  /// 根據 Token 的過期狀態,決定是否需要刷新,並返回有效的 Token
  ///
  /// 參數:
  /// - [tokens] 當前的 Token
  /// - [path] 請求路徑 (用於日誌)
  ///
  /// 返回:
  /// - [AuthTokens?] 有效的 Token,刷新失敗時可能為 null
  Future<AuthTokens?> _handleTokenState(AuthTokens tokens, String path) async {
    // Token 即將過期,預先刷新
    if (tokens.isExpiringSoon && !tokens.isExpired) {
      return await _handleExpiringSoonToken(tokens, path);
    }

    // Token 已過期,必須刷新
    if (tokens.isExpired) {
      return await _handleExpiredToken(path);
    }

    // Token 有效,直接使用
    _logger.d('使用現有 Token: $path');
    return tokens;
  }

  /// 處理即將過期的 Token
  ///
  /// 嘗試預先刷新 Token,若失敗則降級使用現有 Token
  Future<AuthTokens?> _handleExpiringSoonToken(
    AuthTokens currentTokens,
    String path,
  ) async {
    _logger.d('Token 即將過期,預先刷新');
    final newTokens = await _refreshTokenIfNeeded();

    if (newTokens != null) {
      _logger.d('使用預先刷新的 Token: $path');
      return newTokens;
    }

    // 預先刷新失敗,使用現有 Token (可能會觸發 401)
    _logger.w('預先刷新失敗,使用現有 Token: $path');
    return currentTokens;
  }

  /// 處理已過期的 Token
  ///
  /// 嘗試刷新 Token,若失敗則返回 null (會觸發 401)
  Future<AuthTokens?> _handleExpiredToken(String path) async {
    _logger.d('Token 已過期,嘗試刷新');
    final newTokens = await _refreshTokenIfNeeded();

    if (newTokens != null) {
      _logger.d('Token 刷新成功,使用新 Token: $path');
      return newTokens;
    }

    _logger.w('Token 刷新失敗,放行請求: $path');
    return null;
  }

  /// 設置 Authorization header
  ///
  /// 將 Token 添加到請求的 Authorization header 中
  void _setAuthHeader(RequestOptions options, AuthTokens tokens) {
    options.headers['Authorization'] =
        '${tokens.tokenType} ${tokens.accessToken}';
  }
}
