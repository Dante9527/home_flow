/// TokenRefreshService 行為測試
///
/// 驗證 token 刷新、錯誤封裝以及 provider 初始化的流程
///
/// ## 測試涵蓋範圍
/// - refreshTokens 成功時應保存新 tokens 並回傳 Result.ok
/// - refreshTokens 401/403 與無 token 時回傳 Result.error(AuthenticationException)
/// - 其他 DioException 或非 Dio 例外回傳 Result.error(ConnectivityException)
/// - getTokens/clearTokens 直接委派 TokenStorage 並回傳 Result
/// - provider 可使用 tokenStorageService 建構
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/services/auth/token_refresh_service.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'token_refresh_service_test.mocks.dart';

@GenerateMocks([Dio])
class _FakeStorage extends TokenStorageService {
  final Map<String, AuthTokens> _store = {};
  bool saveThrows = false;

  @override
  Future<Result<AuthTokens>> getTokens() async {
    final tokens = _store['tokens'];
    if (tokens == null) {
      return const Result.error(NotFoundException('未找到儲存的 Token'));
    }
    return Result.ok(tokens);
  }

  @override
  Future<Result<void>> saveTokens(AuthTokens tokens) async {
    if (saveThrows) {
      return const Result.error(ConnectivityException('儲存 Token 失敗'));
    }
    _store['tokens'] = tokens;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearTokens() async {
    _store.clear();
    return const Result.ok(null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TokenRefreshService', () {
    late _FakeStorage storage;
    late MockDio dio;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = _FakeStorage();
      dio = MockDio();
      container = ProviderContainer(
        overrides: [
          tokenStorageServiceProvider.overrideWith((_) async => storage),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('refreshTokens 成功時應保存並返回新 tokens', () async {
      final service = TokenRefreshService(storage, dio: dio);
      await storage.saveTokens(
        AuthTokens(
          accessToken: 'old',
          refreshToken: 'refresh',
          expiresAt: DateTime.utc(2020, 1, 1),
        ),
      );

      when(
        dio.post<Map<String, dynamic>>('/auth/refresh', data: anyNamed('data')),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          statusCode: 200,
          data: {
            'access_token': 'new',
            'refresh_token': 'refresh',
            'expires_at': '2030-01-01T00:00:00.000Z',
            'token_type': 'Bearer',
          },
        ),
      );

      final result = await service.refreshTokens();

      expect(result, isA<Ok<AuthTokens>>());
      expect((result as Ok<AuthTokens>).value.accessToken, 'new');
      final storedResult = await storage.getTokens();
      expect(storedResult, isA<Ok<AuthTokens>>());
      expect((storedResult as Ok<AuthTokens>).value.accessToken, 'new');
    });

    test('refreshTokens 401/403 時返回 AuthenticationException', () async {
      final service = TokenRefreshService(storage, dio: dio);
      await storage.saveTokens(
        AuthTokens(
          accessToken: 'old',
          refreshToken: 'refresh',
          expiresAt: DateTime.utc(2020, 1, 1),
        ),
      );

      when(
        dio.post<Map<String, dynamic>>('/auth/refresh', data: anyNamed('data')),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          response: Response(
            requestOptions: RequestOptions(path: '/auth/refresh'),
            statusCode: 401,
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await service.refreshTokens();

      expect(result, isA<Error<AuthTokens>>());
      expect(
        (result as Error<AuthTokens>).error,
        isA<AuthenticationException>(),
      );
    });

    test('無 token 時應直接返回 AuthenticationException', () async {
      final service = TokenRefreshService(storage, dio: dio);

      final result = await service.refreshTokens();

      expect(result, isA<Error<AuthTokens>>());
      expect(
        (result as Error<AuthTokens>).error,
        isA<AuthenticationException>(),
      );
    });

    test('非 401/403 的 DioException 應回傳 ConnectivityException', () async {
      final service = TokenRefreshService(storage, dio: dio);
      await storage.saveTokens(
        AuthTokens(
          accessToken: 'old',
          refreshToken: 'refresh',
          expiresAt: DateTime.utc(2020, 1, 1),
        ),
      );

      when(
        dio.post<Map<String, dynamic>>('/auth/refresh', data: anyNamed('data')),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          response: Response(
            requestOptions: RequestOptions(path: '/auth/refresh'),
            statusCode: 500,
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await service.refreshTokens();
      expect(result, isA<Error<AuthTokens>>());
      expect((result as Error<AuthTokens>).error, isA<ConnectivityException>());
    });

    test('非 Dio 例外應回傳 ConnectivityException', () async {
      final service = TokenRefreshService(storage, dio: dio);
      await storage.saveTokens(
        AuthTokens(
          accessToken: 'old',
          refreshToken: 'refresh',
          expiresAt: DateTime.utc(2020, 1, 1),
        ),
      );

      when(
        dio.post<Map<String, dynamic>>('/auth/refresh', data: anyNamed('data')),
      ).thenThrow(Exception('boom'));

      final result = await service.refreshTokens();
      expect(result, isA<Error<AuthTokens>>());
      expect((result as Error<AuthTokens>).error, isA<ConnectivityException>());
    });

    test('getTokens 與 clearTokens 應直接委派 TokenStorage', () async {
      final service = TokenRefreshService(storage, dio: dio);
      final tokens = AuthTokens(
        accessToken: 'access',
        refreshToken: 'refresh',
        expiresAt: DateTime.utc(2030, 1, 1),
      );

      await storage.saveTokens(tokens);
      final fetchedResult = await service.getTokens();
      expect(fetchedResult, isA<Ok<AuthTokens>>());
      expect((fetchedResult as Ok<AuthTokens>).value.accessToken, 'access');

      await service.clearTokens();
      final clearedResult = await service.getTokens();
      expect(clearedResult, isA<Error<AuthTokens>>());
      expect(
        (clearedResult as Error<AuthTokens>).error,
        isA<NotFoundException>(),
      );
    });

    test('provider 應使用 tokenStorageService 建立預設 Dio 實例', () async {
      await container.read(tokenStorageServiceProvider.future);
      final service = await container.read(tokenRefreshServiceProvider.future);

      expect(service, isA<TokenRefreshService>());
    });

    test('refreshTokens saveTokens 返回 Error 應傳遞該錯誤', () async {
      final service = TokenRefreshService(storage, dio: dio);
      await storage.saveTokens(
        AuthTokens(
          accessToken: 'old',
          refreshToken: 'refresh',
          expiresAt: DateTime.utc(2020, 1, 1),
        ),
      );

      // 設置 saveTokens 返回 Error
      storage.saveThrows = true;

      when(
        dio.post<Map<String, dynamic>>('/auth/refresh', data: anyNamed('data')),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          statusCode: 200,
          data: {
            'access_token': 'new',
            'refresh_token': 'refresh',
            'expires_at': '2030-01-01T00:00:00.000Z',
            'token_type': 'Bearer',
          },
        ),
      );

      final result = await service.refreshTokens();

      expect(result, isA<Error<AuthTokens>>());
      expect((result as Error<AuthTokens>).error, isA<ConnectivityException>());
      expect(
        (result.error as ConnectivityException).message,
        contains('儲存 Token 失敗'),
      );
    });
  });
}
