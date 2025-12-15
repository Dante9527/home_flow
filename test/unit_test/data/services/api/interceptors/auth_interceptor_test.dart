/// AuthInterceptor 測試
///
/// 驗證攔截器在攜帶 token、遇到 401 時刷新，以及 error handling 的行為
///
/// ## 測試涵蓋範圍
/// - onRequest 會加入 Authorization header 並支援 refresh 共用 future
/// - 遇到 401 後使用 retry dioBuilder 重新發送並更新 token header
/// - refreshTokens 拋出 AuthenticationException 或其他例外時仍續傳原始錯誤
/// - onError/clearTokens 的錯誤處理會透過 _safeNext/重試 dioBuilder 處理例外
/// - token storage/cache 的錯誤 (讀取/清除) 不會中斷流程
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/services/api/interceptors/auth_interceptor.dart';
import 'package:home_flow/data/services/auth/token_refresh_service.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/utils/result.dart';

class _FakeTokenStorageService extends Fake implements TokenStorageService {
  AuthTokens? tokens;
  int clearCount = 0;

  @override
  Future<Result<void>> init() async => const Result.ok(null);

  @override
  Future<Result<void>> clearTokens() async {
    clearCount += 1;
    tokens = null;
    return const Result.ok(null);
  }

  @override
  Future<Result<AuthTokens>> getTokens() async {
    if (tokens == null) {
      return const Result.error(NotFoundException('未找到儲存的 Token'));
    }
    return Result.ok(tokens!);
  }

  @override
  Future<Result<void>> saveTokens(AuthTokens value) async {
    tokens = value;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> updateAccessToken({
    required String accessToken,
    required DateTime expiresAt,
  }) async {
    final current = tokens;
    if (current != null) {
      tokens = current.copyWith(accessToken: accessToken, expiresAt: expiresAt);
    }
    return const Result.ok(null);
  }
}

class _FakeTokenRefreshService extends Fake implements TokenRefreshService {
  AuthTokens? nextTokens;
  int refreshCount = 0;
  Completer<Result<AuthTokens>>? refreshCompleter;
  bool throwAuth = false;
  bool throwGeneric = false;

  @override
  Future<Result<void>> clearTokens() async {
    nextTokens = null;
    return const Result.ok(null);
  }

  @override
  Future<Result<AuthTokens>> getTokens() async {
    if (nextTokens == null) {
      return const Result.error(NotFoundException('未找到儲存的 Token'));
    }
    return Result.ok(nextTokens!);
  }

  @override
  Future<Result<AuthTokens>> refreshTokens() async {
    refreshCount += 1;
    if (throwAuth) {
      return const Result.error(AuthenticationException('auth'));
    }
    if (throwGeneric) {
      return Result.error(Exception('generic'));
    }
    if (refreshCompleter != null) {
      return refreshCompleter!.future;
    }
    if (nextTokens == null) {
      return const Result.error(NotFoundException('未找到儲存的 Token'));
    }
    return Result.ok(nextTokens!);
  }
}

class _FakeCacheService extends Fake implements CacheService {
  int clearUserCount = 0;
  bool returnErrorOnClear = false;

  @override
  Future<Result<void>> clearUser() async {
    clearUserCount += 1;
    if (returnErrorOnClear) {
      return const Result.error(ConnectivityException('清除使用者資料失敗'));
    }
    return const Result.ok(null);
  }
}

class _TestRequestHandler extends RequestInterceptorHandler {
  final Completer<void> completed = Completer<void>();
  bool nextCalled = false;

  @override
  void next(RequestOptions options) {
    nextCalled = true;
    super.next(options);
    if (!completed.isCompleted) {
      completed.complete();
    }
  }

  @override
  void resolve(
    Response response, [
    bool callFollowingResponseInterceptor = false,
  ]) {
    super.resolve(response, callFollowingResponseInterceptor);
    if (!completed.isCompleted) {
      completed.complete();
    }
  }

  @override
  void reject(DioException err, [bool callFollowingErrorInterceptor = false]) {
    super.reject(err, callFollowingErrorInterceptor);
    if (!completed.isCompleted) {
      completed.completeError(err);
    }
  }
}

class _TestErrorHandler extends ErrorInterceptorHandler {
  final Completer<void> completed = Completer<void>();
  bool nextCalled = false;

  @override
  void next(DioException err) {
    nextCalled = true;
    if (!completed.isCompleted) {
      completed.complete();
    }
  }

  @override
  void resolve(
    Response response, [
    bool callFollowingResponseInterceptor = false,
  ]) {
    if (!completed.isCompleted) {
      completed.complete();
    }
  }

  @override
  void reject(DioException err, [bool callFollowingErrorInterceptor = false]) {
    if (!completed.isCompleted) {
      completed.completeError(err);
    }
  }
}

class _ResolveErrorHandler extends ErrorInterceptorHandler {
  final Completer<Response> resolved = Completer<Response>();
  bool nextCalled = false;

  @override
  void next(DioException err) {
    nextCalled = true;
  }

  @override
  void resolve(
    Response response, [
    bool callFollowingResponseInterceptor = false,
  ]) {
    if (!resolved.isCompleted) {
      resolved.complete(response);
    }
  }
}

class _ThrowingErrorHandler extends ErrorInterceptorHandler {
  @override
  void next(DioException err) {
    throw StateError('no downstream');
  }
}

class _ThrowingTokenStorageService extends _FakeTokenStorageService {
  final bool throwOnRead;
  final bool throwOnClear;
  final bool actuallyThrowException;

  _ThrowingTokenStorageService({
    this.throwOnRead = false,
    this.throwOnClear = false,
    this.actuallyThrowException = false,
  });

  @override
  Future<Result<AuthTokens>> getTokens() async {
    if (actuallyThrowException) {
      throw Exception('actual exception from storage');
    }
    if (throwOnRead) {
      return Result.error(Exception('storage read failed'));
    }
    return super.getTokens();
  }

  @override
  Future<Result<void>> clearTokens() async {
    if (throwOnClear) {
      return Result.error(Exception('clear failed'));
    }
    return super.clearTokens();
  }
}

class _RetryDio extends Fake implements Dio {
  final Response response;

  _RetryDio(this.response);

  @override
  Future<Response<T>> fetch<T>(RequestOptions requestOptions) async {
    return Response<T>(
      data: response.data as T,
      requestOptions: requestOptions,
      statusCode: response.statusCode,
      statusMessage: response.statusMessage,
      headers: response.headers,
      redirects: response.redirects,
      isRedirect: response.isRedirect,
      extra: response.extra,
    );
  }
}

final _authInterceptorProvider = Provider<AuthInterceptor>(AuthInterceptor.new);

AuthTokens _token({required Duration expiresIn}) {
  return AuthTokens(
    accessToken: 'access',
    refreshToken: 'refresh',
    expiresAt: DateTime.now().toUtc().add(expiresIn),
  );
}

void main() {
  group('AuthInterceptor', () {
    late ProviderContainer container;
    late _FakeTokenStorageService tokenStorage;
    late _FakeTokenRefreshService tokenRefresh;
    late _FakeCacheService cache;

    setUp(() {
      tokenStorage = _FakeTokenStorageService();
      tokenRefresh = _FakeTokenRefreshService();
      cache = _FakeCacheService();

      container = ProviderContainer(
        overrides: [
          tokenRefreshServiceProvider.overrideWith((_) async => tokenRefresh),
          tokenStorageServiceProvider.overrideWith((_) async => tokenStorage),
          cacheServiceProvider.overrideWith((_) async => cache),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('onRequest 加入現有 Token', () async {
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/devices');

      tokenStorage.tokens = _token(expiresIn: const Duration(minutes: 30));

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      expect(options.headers['Authorization'], 'Bearer access');
      expect(handler.nextCalled, isTrue);
      expect(tokenRefresh.refreshCount, 0);
    });

    test('onRequest 過期 Token 會刷新並覆寫 header', () async {
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/secure');
      final refreshed = _token(
        expiresIn: const Duration(minutes: 15),
      ).copyWith(accessToken: 'new_access');

      tokenStorage.tokens = _token(expiresIn: const Duration(minutes: -1));
      tokenRefresh.nextTokens = refreshed;

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      expect(options.headers['Authorization'], 'Bearer new_access');
      expect(tokenRefresh.refreshCount, 1);
      expect(handler.nextCalled, isTrue);
    });

    test('onError 401 且刷新失敗會清除認證', () async {
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestErrorHandler();
      final requestOptions = RequestOptions(path: '/secure');
      final dioError = DioException(
        requestOptions: requestOptions,
        response: Response(statusCode: 401, requestOptions: requestOptions),
        type: DioExceptionType.badResponse,
      );

      tokenRefresh.nextTokens = null;

      interceptor.onError(dioError, handler);
      await handler.completed.future;

      expect(tokenStorage.clearCount, 1);
      expect(cache.clearUserCount, 1);
      expect(handler.nextCalled, isTrue);
    });

    test('公開端點應直接放行且不碰觸 token', () async {
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/auth/login');

      tokenStorage.tokens = _token(expiresIn: const Duration(minutes: 10));

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      expect(handler.nextCalled, isTrue);
      expect(options.headers.containsKey('Authorization'), isFalse);
      expect(tokenRefresh.refreshCount, 0);
    });

    test('即將過期的 token 應預先刷新並覆寫 header', () async {
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/secure');

      final expiring = _token(expiresIn: const Duration(minutes: 3));
      final refreshed = expiring.copyWith(accessToken: 'refreshed');
      tokenStorage.tokens = expiring;
      tokenRefresh.nextTokens = refreshed;

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      expect(options.headers['Authorization'], 'Bearer refreshed');
      expect(tokenRefresh.refreshCount, 1);
    });

    test('沒有 token 時 onRequest 應放行而不丟出例外', () async {
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/secure');

      tokenStorage.tokens = null;

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      expect(handler.nextCalled, isTrue);
      expect(options.headers.containsKey('Authorization'), isFalse);
    });

    test('預先刷新失敗時應使用舊 token', () async {
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/secure');

      final expiring = _token(expiresIn: const Duration(minutes: 3));
      tokenStorage.tokens = expiring;
      tokenRefresh.nextTokens = null;

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      expect(options.headers['Authorization'], 'Bearer access');
      expect(tokenRefresh.refreshCount, 1);
    });

    test('過期 token 且刷新失敗應直接放行', () async {
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/secure');

      tokenStorage.tokens = _token(expiresIn: const Duration(minutes: -1));
      tokenRefresh.nextTokens = null;

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      expect(handler.nextCalled, isTrue);
      expect(options.headers.containsKey('Authorization'), isFalse);
    });

    test('onRequest 內部錯誤時也應放行', () async {
      final throwingStorage = _ThrowingTokenStorageService(throwOnRead: true);
      container = ProviderContainer(
        overrides: [
          tokenRefreshServiceProvider.overrideWith((_) async => tokenRefresh),
          tokenStorageServiceProvider.overrideWith(
            (_) async => throwingStorage,
          ),
          cacheServiceProvider.overrideWith((_) async => cache),
        ],
      );
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/secure');

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      expect(handler.nextCalled, isTrue);
    });

    test('onError 非 401 應透過 _safeNext 傳遞', () async {
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _ThrowingErrorHandler();
      final requestOptions = RequestOptions(path: '/secure');
      final dioError = DioException(
        requestOptions: requestOptions,
        response: Response(statusCode: 500, requestOptions: requestOptions),
        type: DioExceptionType.badResponse,
      );

      expect(() => interceptor.onError(dioError, handler), returnsNormally);
    });

    test('公開端點的 401 直接交由 _safeNext 處理', () async {
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestErrorHandler();
      final requestOptions = RequestOptions(path: '/auth/login');
      final dioError = DioException(
        requestOptions: requestOptions,
        response: Response(statusCode: 401, requestOptions: requestOptions),
        type: DioExceptionType.badResponse,
      );

      interceptor.onError(dioError, handler);
      await handler.completed.future;

      expect(handler.nextCalled, isTrue);
    });

    test('401 時刷新成功應重試並 resolve 回應', () async {
      final refreshed = _token(
        expiresIn: const Duration(minutes: 30),
      ).copyWith(accessToken: 'new_token');
      tokenRefresh.nextTokens = refreshed;

      final options = RequestOptions(
        path: '/secure',
        baseUrl: 'https://example.com',
        method: 'GET',
      );
      final retryResponse = Response(
        requestOptions: options,
        statusCode: 200,
        data: 'ok',
      );

      container = ProviderContainer(
        overrides: [
          tokenRefreshServiceProvider.overrideWith((_) async => tokenRefresh),
          tokenStorageServiceProvider.overrideWith((_) async => tokenStorage),
          cacheServiceProvider.overrideWith((_) async => cache),
          _authInterceptorProvider.overrideWith(
            (ref) => AuthInterceptor(
              ref,
              dioBuilder: (_) => _RetryDio(retryResponse),
            ),
          ),
        ],
      );

      final interceptor = container.read(_authInterceptorProvider);
      final handler = _ResolveErrorHandler();
      final dioError = DioException(
        requestOptions: options,
        response: Response(statusCode: 401, requestOptions: options),
        type: DioExceptionType.badResponse,
      );

      interceptor.onError(dioError, handler);
      final response = await handler.resolved.future;

      expect(response.data, 'ok');
      expect(
        response.requestOptions.headers['Authorization'],
        'Bearer new_token',
      );
    });

    test('已有刷新中的 Future 時應等待同一結果', () async {
      final completer = Completer<Result<AuthTokens>>();
      tokenRefresh.refreshCompleter = completer;
      final refreshed = _token(
        expiresIn: const Duration(minutes: 10),
      ).copyWith(accessToken: 'shared');

      final interceptor = container.read(_authInterceptorProvider);
      final firstHandler = _TestRequestHandler();
      final secondHandler = _TestRequestHandler();
      final options1 = RequestOptions(path: '/secure');
      final options2 = RequestOptions(path: '/secure');

      tokenStorage.tokens = _token(expiresIn: const Duration(minutes: 1));
      tokenRefresh.nextTokens = refreshed;
      interceptor.onRequest(options1, firstHandler);
      interceptor.onRequest(options2, secondHandler);

      completer.complete(Result.ok(refreshed));
      await Future.wait([
        firstHandler.completed.future,
        secondHandler.completed.future,
      ]);

      expect(tokenRefresh.refreshCount, 1);
      expect(options1.headers['Authorization'], 'Bearer shared');
      expect(options2.headers['Authorization'], 'Bearer shared');
    });

    test('刷新流程拋出 AuthenticationException 應返回 null', () async {
      tokenRefresh.throwAuth = true;
      tokenStorage.tokens = _token(expiresIn: const Duration(minutes: -1));

      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/secure');

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      expect(handler.nextCalled, isTrue);
    });

    test('刷新流程拋出一般例外也應回傳 null', () async {
      tokenRefresh.throwGeneric = true;
      tokenStorage.tokens = _token(expiresIn: const Duration(minutes: -1));

      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/secure');

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      expect(handler.nextCalled, isTrue);
    });

    test('刷新失敗且清除認證時若發生例外應被捕捉', () async {
      final throwingStorage = _ThrowingTokenStorageService(throwOnClear: true);
      container = ProviderContainer(
        overrides: [
          tokenRefreshServiceProvider.overrideWith((_) async => tokenRefresh),
          tokenStorageServiceProvider.overrideWith(
            (_) async => throwingStorage,
          ),
          cacheServiceProvider.overrideWith((_) async => cache),
        ],
      );
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestErrorHandler();
      final requestOptions = RequestOptions(path: '/secure');
      final dioError = DioException(
        requestOptions: requestOptions,
        response: Response(statusCode: 401, requestOptions: requestOptions),
        type: DioExceptionType.badResponse,
      );

      tokenRefresh.nextTokens = null;

      interceptor.onError(dioError, handler);
      await handler.completed.future;

      expect(handler.nextCalled, isTrue);
    });

    test('onError 401 使用預設 dioBuilder 重試失敗亦應透過 _safeNext', () async {
      final refreshed = _token(
        expiresIn: const Duration(minutes: 10),
      ).copyWith(accessToken: 'new_token');
      tokenRefresh.nextTokens = refreshed;
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestErrorHandler();
      final options = RequestOptions(
        path: '/secure',
        baseUrl: 'http://127.0.0.1:0', // 無效連線以觸發重試失敗
        method: 'GET',
      );
      final dioError = DioException(
        requestOptions: options,
        response: Response(statusCode: 401, requestOptions: options),
        type: DioExceptionType.badResponse,
      );

      interceptor.onError(dioError, handler);
      await handler.completed.future;

      expect(handler.nextCalled, isTrue);
    });

    test('onError 若重試建構器拋出例外應交由 _safeNext 處理', () async {
      final refreshed = _token(
        expiresIn: const Duration(minutes: 5),
      ).copyWith(accessToken: 'retry');
      tokenRefresh.nextTokens = refreshed;
      container = ProviderContainer(
        overrides: [
          tokenRefreshServiceProvider.overrideWith((_) async => tokenRefresh),
          tokenStorageServiceProvider.overrideWith((_) async => tokenStorage),
          cacheServiceProvider.overrideWith((_) async => cache),
          _authInterceptorProvider.overrideWith(
            (ref) => AuthInterceptor(
              ref,
              dioBuilder: (_) => throw Exception('builder fail'),
            ),
          ),
        ],
      );
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestErrorHandler();
      final options = RequestOptions(
        path: '/secure',
        baseUrl: 'http://example.com',
        method: 'GET',
      );
      final dioError = DioException(
        requestOptions: options,
        response: Response(statusCode: 401, requestOptions: options),
        type: DioExceptionType.badResponse,
      );

      interceptor.onError(dioError, handler);
      await handler.completed.future;

      expect(handler.nextCalled, isTrue);
    });

    test('onRequest - tokenStorage.getTokens 拋出真正異常時應被 catch 並放行', () async {
      final throwingStorage = _ThrowingTokenStorageService(
        actuallyThrowException: true,
      );
      container = ProviderContainer(
        overrides: [
          tokenRefreshServiceProvider.overrideWith((_) async => tokenRefresh),
          tokenStorageServiceProvider.overrideWith(
            (_) async => throwingStorage,
          ),
          cacheServiceProvider.overrideWith((_) async => cache),
        ],
      );
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestRequestHandler();
      final options = RequestOptions(path: '/secure');

      interceptor.onRequest(options, handler);
      await handler.completed.future;

      // 即使發生異常,請求仍應放行
      expect(handler.nextCalled, isTrue);
    });

    test('_handleRefreshFailure - cache.clearUser 返回錯誤時應記錄但繼續執行', () async {
      cache.returnErrorOnClear = true;
      final interceptor = container.read(_authInterceptorProvider);
      final handler = _TestErrorHandler();
      final requestOptions = RequestOptions(path: '/secure');
      final dioError = DioException(
        requestOptions: requestOptions,
        response: Response(statusCode: 401, requestOptions: requestOptions),
        type: DioExceptionType.badResponse,
      );

      // 刷新失敗將觸發 _handleRefreshFailure
      tokenRefresh.nextTokens = null;

      interceptor.onError(dioError, handler);
      await handler.completed.future;

      // 即使 clearUser 返回錯誤,流程仍應繼續
      expect(cache.clearUserCount, 1);
      expect(handler.nextCalled, isTrue);
    });
  });
}
