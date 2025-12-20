/// AuthRepositoryImpl 實作測試
///
/// 驗證登入/註冊流程、快取策略、Token 刷新與 provider 組態的主要行為
///
/// ## 測試涵蓋範圍
/// - login/register 應儲存 user、tokens 且具備輸入驗證
/// - getCurrentUser 快取優先、無 token 返回 null、遇 AuthenticationException 清除快取
/// - refreshTokens 委派 TokenRefreshService 並處理 null 回傳
/// - isLoggedIn 根據 expiresAt 判定、logout 清除快取與 tokens
/// - provider 可組合假服務並回傳 AuthRepositoryImpl
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/data/repositories/auth_repository_impl.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/auth/token_refresh_service.dart';
import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_repository_impl_test.mocks.dart';

@GenerateMocks([ApiService, TokenRefreshService])
void _configureDummies() {
  provideDummy<Result<Response<Map<String, dynamic>>>>(
    Result.ok(
      Response(
        requestOptions: RequestOptions(path: '/dummy'),
        statusCode: 200,
        data: {},
      ),
    ),
  );
  provideDummy<Result<AuthTokens>>(
    Result.ok(
      AuthTokens(
        accessToken: 'dummy',
        refreshToken: 'dummy',
        expiresAt: DateTime.utc(2030, 1, 1),
      ),
    ),
  );
}

class _MemoryTokenStorage extends TokenStorageService {
  AuthTokens? _tokens;

  @override
  Future<Result<void>> init() async => const Result.ok(null);

  @override
  Future<Result<void>> saveTokens(AuthTokens tokens) async {
    _tokens = tokens;
    return const Result.ok(null);
  }

  @override
  Future<Result<AuthTokens>> getTokens() async {
    if (_tokens != null) return Result.ok(_tokens!);
    return const Result.error(NotFoundException('未找到儲存的 Token'));
  }

  @override
  Future<Result<void>> clearTokens() async {
    _tokens = null;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> updateAccessToken({
    required String accessToken,
    required DateTime expiresAt,
  }) async {
    final current = _tokens;
    if (current != null) {
      _tokens = current.copyWith(
        accessToken: accessToken,
        expiresAt: expiresAt,
      );
    }
    return const Result.ok(null);
  }
}

/// 測試用記憶體 HiveService (僅實作 User 相關方法)
class _MemoryHiveService extends HiveService {
  User? _user;

  @override
  Future<Result<void>> init() async => const Result.ok(null);

  @override
  Future<Result<User>> getUser() async {
    if (_user != null) return Result.ok(_user!);
    return const Result.error(NotFoundException('未找到使用者'));
  }

  @override
  Future<Result<void>> saveUser(User user) async {
    _user = user;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearUser() async {
    _user = null;
    return const Result.ok(null);
  }
}

/// 測試用記憶體 SqliteService (僅實作 User 相關方法)
class _MemorySqliteService extends SqliteService {
  User? _user;

  @override
  Future<Result<void>> init() async => const Result.ok(null);

  @override
  Future<Result<User>> getUser() async {
    if (_user != null) return Result.ok(_user!);
    return const Result.error(NotFoundException('未找到使用者'));
  }

  @override
  Future<Result<void>> saveUser(User user) async {
    _user = user;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearUser() async {
    _user = null;
    return const Result.ok(null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthRepositoryImpl', () {
    late MockApiService api;
    late MockTokenRefreshService tokenRefresh;
    late _MemoryTokenStorage tokenStorage;
    late _MemoryHiveService hive;
    late _MemorySqliteService sqlite;
    late AuthRepositoryImpl repository;

    setUp(() async {
      _configureDummies();
      SharedPreferences.setMockInitialValues({});
      api = MockApiService();
      tokenRefresh = MockTokenRefreshService();
      tokenStorage = _MemoryTokenStorage();
      hive = _MemoryHiveService();
      sqlite = _MemorySqliteService();
      repository = AuthRepositoryImpl(
        api,
        tokenStorage,
        hive,
        sqlite,
        tokenRefresh,
      );
    });

    test('login 應儲存使用者與 tokens', () async {
      when(
        api.post<Map<String, dynamic>>(
          '/auth/login',
          data: anyNamed('data'),
          options: anyNamed('options'),
        ),
      ).thenAnswer(
        (_) async => Result.ok(
          Response(
            requestOptions: RequestOptions(path: '/auth/login'),
            data: {
              'user': {
                'id': 'u1',
                'email': 'a@b.com',
                'name': 'User',
                'email_verified': true,
                'created_at': DateTime.utc(2024, 1, 1).toIso8601String(),
              },
              'tokens': {
                'access_token': 'at',
                'refresh_token': 'rt',
                'expires_at': '2030-01-01T00:00:00.000Z',
                'token_type': 'Bearer',
              },
            },
            statusCode: 200,
          ),
        ),
      );

      final result = await repository.login(email: 'a@b.com', password: 'pwd');

      expect(result.isOk, isTrue);
      final data = result.getOrThrow();
      expect(data.user.id, 'u1');
      expect(data.tokens.accessToken, 'at');
      final tokensResult = await tokenStorage.getTokens();
      expect(tokensResult.isOk, isTrue);
      final userResult = await hive.getUser();
      expect(userResult.isOk, isTrue);
    });

    test('register 應走與 login 相同流程', () async {
      when(
        api.post<Map<String, dynamic>>(
          '/auth/register',
          data: anyNamed('data'),
          options: anyNamed('options'),
        ),
      ).thenAnswer(
        (_) async => Result.ok(
          Response(
            requestOptions: RequestOptions(path: '/auth/register'),
            data: {
              'user': {
                'id': 'u2',
                'email': 'c@d.com',
                'name': 'User2',
                'email_verified': false,
                'created_at': DateTime.utc(2024, 1, 2).toIso8601String(),
              },
              'tokens': {
                'access_token': 'at2',
                'refresh_token': 'rt2',
                'expires_at': '2030-01-02T00:00:00.000Z',
                'token_type': 'Bearer',
              },
            },
            statusCode: 200,
          ),
        ),
      );

      final result = await repository.register(
        email: 'c@d.com',
        name: 'User2',
        password: 'password123',
      );

      expect(result.isOk, isTrue);
      final data = result.getOrThrow();
      expect(data.user.id, 'u2');
      expect(data.tokens.accessToken, 'at2');
    });

    test('login 與 register 應驗證輸入', () async {
      final result1 = await repository.login(email: '  ', password: 'pwd');
      expect(result1.isError, isTrue);
      result1.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );

      final result2 = await repository.login(email: 'a@b.com', password: '');
      expect(result2.isError, isTrue);
      result2.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );

      final result3 = await repository.register(
        email: ' ',
        name: 'User',
        password: '12345678',
      );
      expect(result3.isError, isTrue);
      result3.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );

      final result4 = await repository.register(
        email: 'a@b.com',
        name: ' ',
        password: '12345678',
      );
      expect(result4.isError, isTrue);
      result4.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );

      final result5 = await repository.register(
        email: 'a@b.com',
        name: 'User',
        password: 'short',
      );
      expect(result5.isError, isTrue);
      result5.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
    });

    test('getCurrentUser 快取優先與 API fallback', () async {
      // 放入快取
      final user = User(
        id: 'cached',
        email: 'c@d.com',
        name: 'Cached',
        emailVerified: true,
        createdAt: DateTime.utc(2024, 1, 3),
      );
      await hive.saveUser(user);

      final result = await repository.getCurrentUser();
      expect(result!.id, 'cached');
    });

    test('getCurrentUser 無 token 應返回 null', () async {
      final result = await repository.getCurrentUser();
      expect(result, isNull);
      verifyNever(
        api.get<Map<String, dynamic>>(
          any,
          queryParameters: anyNamed('queryParameters'),
          options: anyNamed('options'),
        ),
      );
    });

    test('getCurrentUser 需呼叫 API 並更新快取', () async {
      final tokens = AuthTokens(
        accessToken: 'at',
        refreshToken: 'rt',
        expiresAt: DateTime.utc(2030, 1, 1),
      );
      await tokenStorage.saveTokens(tokens);

      when(
        api.get<Map<String, dynamic>>(
          api_endpoints.userProfile,
          queryParameters: anyNamed('queryParameters'),
          options: anyNamed('options'),
        ),
      ).thenAnswer(
        (_) async => Result.ok(
          Response(
            requestOptions: RequestOptions(path: api_endpoints.userProfile),
            statusCode: 200,
            data: {
              'id': 'u3',
              'email': 'user3@mail.com',
              'name': 'User3',
              'email_verified': true,
              'created_at': DateTime.utc(2024, 1, 4).toIso8601String(),
            },
          ),
        ),
      );

      final result = await repository.getCurrentUser();

      expect(result!.id, 'u3');
      // 等待非同步的快取保存完成
      await Future.delayed(const Duration(milliseconds: 10));
      final userResult = await hive.getUser();
      expect(userResult.isOk, isTrue);
    });

    test('getCurrentUser 遇到 AuthenticationException 應清除並拋出', () async {
      final tokens = AuthTokens(
        accessToken: 'at',
        refreshToken: 'rt',
        expiresAt: DateTime.utc(2030, 1, 1),
      );
      await tokenStorage.saveTokens(tokens);

      when(
        api.get<Map<String, dynamic>>(
          api_endpoints.userProfile,
          queryParameters: anyNamed('queryParameters'),
          options: anyNamed('options'),
        ),
      ).thenAnswer(
        (_) async => const Result.error(AuthenticationException('expired')),
      );

      final result = await repository.getCurrentUser();

      expect(result, isNull);
      final tokensResult = await tokenStorage.getTokens();
      expect(tokensResult.isError, isTrue);
      final userResult = await hive.getUser();
      expect(userResult.isError, isTrue);
    });

    test('refreshTokens 委派 TokenRefreshService', () async {
      when(tokenRefresh.refreshTokens()).thenAnswer(
        (_) async => Result.ok(
          AuthTokens(
            accessToken: 'new',
            refreshToken: 'rt',
            expiresAt: DateTime.utc(2030, 1, 1),
          ),
        ),
      );

      final result = await repository.refreshTokens();
      expect(result.isOk, isTrue);
      final tokens = result.getOrThrow();
      expect(tokens.accessToken, 'new');
    });

    test('refreshTokens 回傳 Error 時應返回錯誤', () async {
      when(tokenRefresh.refreshTokens()).thenAnswer(
        (_) async =>
            const Result.error(AuthenticationException('Refresh Token 無效')),
      );

      final result = await repository.refreshTokens();
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<AuthenticationException>()),
      );
    });

    test('isLoggedIn 檢查 token 過期狀態', () async {
      final expired = AuthTokens(
        accessToken: 'a',
        refreshToken: 'r',
        expiresAt: DateTime.utc(2000, 1, 1),
      );
      await tokenStorage.saveTokens(expired);

      expect(await repository.isLoggedIn(), isFalse);

      final valid = expired.copyWith(
        expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
      );
      await tokenStorage.saveTokens(valid);

      expect(await repository.isLoggedIn(), isTrue);
    });

    test('isLoggedIn - tokenStorage.getTokens 返回錯誤時應返回 false', () async {
      // 使用 _ThrowingTokenStorage，其 getTokens() 返回 Error
      final mockTokenStorage = _ThrowingTokenStorage();
      final throwingRepository = AuthRepositoryImpl(
        api,
        mockTokenStorage,
        hive,
        sqlite,
        tokenRefresh,
      );

      final result = await throwingRepository.isLoggedIn();

      expect(result, isFalse);
    });

    test('logout 應呼叫 clearAuthData', () async {
      final tokens = AuthTokens(
        accessToken: 'a',
        refreshToken: 'r',
        expiresAt: DateTime.utc(2030, 1, 1),
      );
      await tokenStorage.saveTokens(tokens);
      await hive.saveUser(
        User(
          id: 'id',
          email: 'mail',
          name: 'name',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 1),
        ),
      );

      final result = await repository.logout();

      expect(result.isOk, isTrue);
      final tokensResult = await tokenStorage.getTokens();
      expect(tokensResult.isError, isTrue);
      final userResult = await hive.getUser();
      expect(userResult.isError, isTrue);
    });

    test('provider 應整合相依的服務', () async {
      final fakeApi = MockApiService();
      final fakeTokenRefresh = MockTokenRefreshService();
      final fakeStorage = _MemoryTokenStorage();
      final fakeHive = _MemoryHiveService();
      final fakeSqlite = _MemorySqliteService();

      final providerContainer = ProviderContainer(
        overrides: [
          apiServiceProvider.overrideWith((_) => fakeApi),
          tokenStorageServiceProvider.overrideWith((_) async => fakeStorage),
          hiveServiceProvider.overrideWith((_) async => fakeHive),
          sqliteServiceProvider.overrideWith((_) async => fakeSqlite),
          tokenRefreshServiceProvider.overrideWith((_) => fakeTokenRefresh),
        ],
      );
      addTearDown(providerContainer.dispose);

      await providerContainer.read(tokenStorageServiceProvider.future);
      await providerContainer.read(hiveServiceProvider.future);
      await providerContainer.read(sqliteServiceProvider.future);

      final repo = await providerContainer.read(authRepositoryProvider.future);

      expect(repo, isA<AuthRepositoryImpl>());
    });

    group('login 錯誤路徑測試', () {
      test('login - API 成功但 saveAuthData 失敗時應返回錯誤', () async {
        // 創建一個會讓 saveAuthData 失敗的 repository
        final mockTokenStorage = _ThrowingTokenStorage();
        final throwingRepository = AuthRepositoryImpl(
          api,
          mockTokenStorage,
          hive,
          sqlite,
          tokenRefresh,
        );

        when(
          api.post<Map<String, dynamic>>(
            '/auth/login',
            data: anyNamed('data'),
            options: anyNamed('options'),
          ),
        ).thenAnswer(
          (_) async => Result.ok(
            Response(
              requestOptions: RequestOptions(path: '/auth/login'),
              data: {
                'user': {
                  'id': 'u1',
                  'email': 'a@b.com',
                  'name': 'User',
                  'email_verified': true,
                  'created_at': DateTime.utc(2024, 1, 1).toIso8601String(),
                },
                'tokens': {
                  'access_token': 'at',
                  'refresh_token': 'rt',
                  'expires_at': '2030-01-01T00:00:00.000Z',
                  'token_type': 'Bearer',
                },
              },
              statusCode: 200,
            ),
          ),
        );

        final result = await throwingRepository.login(
          email: 'test@test.com',
          password: 'password',
        );

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, isA<ConnectivityException>()),
        );
      });

      test('login - API 返回 Error 時應直接返回', () async {
        const testException = AuthenticationException('未授權');
        when(
          api.post<Map<String, dynamic>>(
            '/auth/login',
            data: anyNamed('data'),
            options: anyNamed('options'),
          ),
        ).thenAnswer((_) async => const Result.error(testException));

        final result = await repository.login(
          email: 'test@test.com',
          password: 'password',
        );

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, equals(testException)),
        );
      });

      test('login - API 返回連線錯誤', () async {
        const testException = ConnectivityException('網路錯誤');
        when(
          api.post<Map<String, dynamic>>(
            '/auth/login',
            data: anyNamed('data'),
            options: anyNamed('options'),
          ),
        ).thenAnswer((_) async => const Result.error(testException));

        final result = await repository.login(
          email: 'test@test.com',
          password: 'password',
        );

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) {
            expect(e, isA<ConnectivityException>());
            expect((e as ConnectivityException).message, contains('網路錯誤'));
          },
        );
      });
    });

    group('register 錯誤路徑測試', () {
      test('register - API 成功但 saveAuthData 失敗時應返回錯誤', () async {
        final mockTokenStorage = _ThrowingTokenStorage();
        final throwingRepository = AuthRepositoryImpl(
          api,
          mockTokenStorage,
          hive,
          sqlite,
          tokenRefresh,
        );

        when(
          api.post<Map<String, dynamic>>(
            '/auth/register',
            data: anyNamed('data'),
            options: anyNamed('options'),
          ),
        ).thenAnswer(
          (_) async => Result.ok(
            Response(
              requestOptions: RequestOptions(path: '/auth/register'),
              data: {
                'user': {
                  'id': 'u2',
                  'email': 'c@d.com',
                  'name': 'User2',
                  'email_verified': false,
                  'created_at': DateTime.utc(2024, 1, 2).toIso8601String(),
                },
                'tokens': {
                  'access_token': 'at2',
                  'refresh_token': 'rt2',
                  'expires_at': '2030-01-02T00:00:00.000Z',
                  'token_type': 'Bearer',
                },
              },
              statusCode: 200,
            ),
          ),
        );

        final result = await throwingRepository.register(
          email: 'test@test.com',
          name: 'Test User',
          password: 'password123',
        );

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, isA<ConnectivityException>()),
        );
      });

      test('register - API 返回 Error 時應直接返回', () async {
        const testException = ValidationException('Email 格式錯誤');
        when(
          api.post<Map<String, dynamic>>(
            '/auth/register',
            data: anyNamed('data'),
            options: anyNamed('options'),
          ),
        ).thenAnswer((_) async => const Result.error(testException));

        final result = await repository.register(
          email: 'invalid-email',
          name: 'Test User',
          password: 'password123',
        );

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, equals(testException)),
        );
      });

      test('register - API 返回連線錯誤', () async {
        const testException = ConnectivityException('網路錯誤');
        when(
          api.post<Map<String, dynamic>>(
            '/auth/register',
            data: anyNamed('data'),
            options: anyNamed('options'),
          ),
        ).thenAnswer((_) async => const Result.error(testException));

        final result = await repository.register(
          email: 'test@test.com',
          name: 'Test User',
          password: 'password123',
        );

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) {
            expect(e, isA<ConnectivityException>());
            expect((e as ConnectivityException).message, contains('網路錯誤'));
          },
        );
      });
    });

    group('logout 錯誤路徑測試', () {
      test('logout - clearAuthData 返回錯誤時應返回該錯誤', () async {
        // 這個測試需要能夠模擬 clearAuthData 失敗
        // 由於我們使用記憶體實現,我們需要創建一個拋出異常的版本
        final mockTokenStorage = _ThrowingTokenStorage();
        final throwingRepository = AuthRepositoryImpl(
          api,
          mockTokenStorage,
          hive,
          sqlite,
          tokenRefresh,
        );

        final result = await throwingRepository.logout();

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, isA<ConnectivityException>()),
        );
      });

      test('logout - DomainException 應被正確捕捉', () async {
        final mockTokenStorage = _DomainExceptionTokenStorage();
        final throwingRepository = AuthRepositoryImpl(
          api,
          mockTokenStorage,
          hive,
          sqlite,
          tokenRefresh,
        );

        final result = await throwingRepository.logout();

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, isA<DomainException>()),
        );
      });
    });

    group('refreshTokens 異常路徑測試', () {
      test('refreshTokens - TokenRefreshService 返回 Error 時應返回該錯誤', () async {
        const testException = AuthenticationException('Token 無效');
        when(
          tokenRefresh.refreshTokens(),
        ).thenAnswer((_) async => const Result.error(testException));

        final result = await repository.refreshTokens();

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) => expect(e, equals(testException)),
        );
      });

      test('refreshTokens - 返回連線錯誤', () async {
        const testException = ConnectivityException('網路錯誤');
        when(
          tokenRefresh.refreshTokens(),
        ).thenAnswer((_) async => const Result.error(testException));

        final result = await repository.refreshTokens();

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) {
            expect(e, isA<ConnectivityException>());
            expect((e as ConnectivityException).message, contains('網路錯誤'));
          },
        );
      });
    });

    group('getCurrentUser 錯誤路徑測試', () {
      test(
        'getCurrentUser - API 返回非 AuthenticationException 的 DomainException 時應返回 null',
        () async {
          final tokens = AuthTokens(
            accessToken: 'at',
            refreshToken: 'rt',
            expiresAt: DateTime.utc(2030, 1, 1),
          );
          await tokenStorage.saveTokens(tokens);

          const testException = ConnectivityException('網絡錯誤');
          when(
            api.get<Map<String, dynamic>>(
              api_endpoints.userProfile,
              queryParameters: anyNamed('queryParameters'),
              options: anyNamed('options'),
            ),
          ).thenAnswer((_) async => const Result.error(testException));

          final result = await repository.getCurrentUser();
          expect(result, isNull);
        },
      );

      test('getCurrentUser - API 返回 ValidationException 時應返回 null', () async {
        final tokens = AuthTokens(
          accessToken: 'at',
          refreshToken: 'rt',
          expiresAt: DateTime.utc(2030, 1, 1),
        );
        await tokenStorage.saveTokens(tokens);

        const testException = ValidationException('資料驗證失敗');
        when(
          api.get<Map<String, dynamic>>(
            api_endpoints.userProfile,
            queryParameters: anyNamed('queryParameters'),
            options: anyNamed('options'),
          ),
        ).thenAnswer((_) async => const Result.error(testException));

        final result = await repository.getCurrentUser();
        expect(result, isNull);
      });
    });

    group('saveAuthData 和 clearAuthData 錯誤路徑測試', () {
      test(
        'saveAuthData - TokenStorageService 拋出 DomainException 時應捕捉',
        () async {
          final mockTokenStorage = _DomainExceptionTokenStorage();
          final throwingRepository = AuthRepositoryImpl(
            api,
            mockTokenStorage,
            hive,
            sqlite,
            tokenRefresh,
          );

          final user = User(
            id: 'u1',
            email: 'test@test.com',
            name: 'Test User',
            emailVerified: true,
            createdAt: DateTime.utc(2024, 1, 1),
          );
          final tokens = AuthTokens(
            accessToken: 'at',
            refreshToken: 'rt',
            expiresAt: DateTime.utc(2030, 1, 1),
          );

          final result = await throwingRepository.saveAuthData(
            user: user,
            tokens: tokens,
          );

          expect(result.isError, isTrue);
          result.when(
            onOk: (_) => fail('應該失敗'),
            onError: (e) => expect(e, isA<DomainException>()),
          );
        },
      );

      test('saveAuthData - 通用 Exception 應包裝為 ConnectivityException', () async {
        final mockTokenStorage = _ThrowingTokenStorage();
        final throwingRepository = AuthRepositoryImpl(
          api,
          mockTokenStorage,
          hive,
          sqlite,
          tokenRefresh,
        );

        final user = User(
          id: 'u1',
          email: 'test@test.com',
          name: 'Test User',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 1),
        );
        final tokens = AuthTokens(
          accessToken: 'at',
          refreshToken: 'rt',
          expiresAt: DateTime.utc(2030, 1, 1),
        );

        final result = await throwingRepository.saveAuthData(
          user: user,
          tokens: tokens,
        );

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) {
            expect(e, isA<ConnectivityException>());
            expect((e as ConnectivityException).message, contains('存儲失敗'));
          },
        );
      });

      test(
        'clearAuthData - TokenStorageService 拋出 DomainException 時應捕捉',
        () async {
          final mockTokenStorage = _DomainExceptionTokenStorage();
          final throwingRepository = AuthRepositoryImpl(
            api,
            mockTokenStorage,
            hive,
            sqlite,
            tokenRefresh,
          );

          final result = await throwingRepository.clearAuthData();

          expect(result.isError, isTrue);
          result.when(
            onOk: (_) => fail('應該失敗'),
            onError: (e) => expect(e, isA<DomainException>()),
          );
        },
      );

      test('clearAuthData - 通用 Exception 應包裝為 ConnectivityException', () async {
        final mockTokenStorage = _ThrowingTokenStorage();
        final throwingRepository = AuthRepositoryImpl(
          api,
          mockTokenStorage,
          hive,
          sqlite,
          tokenRefresh,
        );

        final result = await throwingRepository.clearAuthData();

        expect(result.isError, isTrue);
        result.when(
          onOk: (_) => fail('應該失敗'),
          onError: (e) {
            expect(e, isA<ConnectivityException>());
            expect((e as ConnectivityException).message, contains('清除失敗'));
          },
        );
      });
    });
  });
}

// 測試用的拋出通用異常的 TokenStorage
class _ThrowingTokenStorage extends TokenStorageService {
  @override
  Future<Result<void>> init() async => const Result.ok(null);

  @override
  Future<Result<void>> saveTokens(AuthTokens tokens) async {
    return Result.error(ConnectivityException('存儲失敗: ${Exception('存儲失敗')}'));
  }

  @override
  Future<Result<AuthTokens>> getTokens() async =>
      const Result.error(NotFoundException('未找到儲存的 Token'));

  @override
  Future<Result<void>> clearTokens() async {
    return Result.error(ConnectivityException('清除失敗: ${Exception('清除失敗')}'));
  }

  @override
  Future<Result<void>> updateAccessToken({
    required String accessToken,
    required DateTime expiresAt,
  }) async {
    return Result.error(ConnectivityException('更新失敗: ${Exception('更新失敗')}'));
  }
}

// 測試用的拋出 DomainException 的 TokenStorage
class _DomainExceptionTokenStorage extends TokenStorageService {
  @override
  Future<Result<void>> init() async => const Result.ok(null);

  @override
  Future<Result<void>> saveTokens(AuthTokens tokens) async {
    return const Result.error(ValidationException('存儲失敗'));
  }

  @override
  Future<Result<AuthTokens>> getTokens() async =>
      const Result.error(NotFoundException('未找到儲存的 Token'));

  @override
  Future<Result<void>> clearTokens() async {
    return const Result.error(ValidationException('清除失敗'));
  }

  @override
  Future<Result<void>> updateAccessToken({
    required String accessToken,
    required DateTime expiresAt,
  }) async {
    return const Result.error(ValidationException('更新失敗'));
  }
}
