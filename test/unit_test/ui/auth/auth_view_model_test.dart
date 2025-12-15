/// AuthViewModel 測試
///
/// 測試認證頁面的狀態管理邏輯,包含登入、登出、錯誤處理
///
/// ## 測試涵蓋範圍
/// - 初始化: 已登入/未登入狀態
/// - login: 成功登入、失敗錯誤訊息、網路錯誤、驗證錯誤
/// - logout: 清除狀態與 AuthStateNotifier 通知
/// - clearError: 清除錯誤訊息
/// - AuthState: isLoggedIn、copyWith、clearError、clearUser
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/auth_repository_impl.dart';
import 'package:home_flow/data/services/auth/auth_state_notifier.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/domain/repositories/auth_repository.dart';
import 'package:home_flow/ui/auth/view_models/auth_view_model.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'auth_view_model_test.mocks.dart';

@GenerateMocks([AuthRepository])
void main() {
  group('AuthViewModel', () {
    late MockAuthRepository mockAuthRepository;
    late AuthStateNotifier authStateNotifier;
    late ProviderContainer container;

    /// 測試用使用者
    final testUser = User(
      id: 'user-1',
      email: 'test@example.com',
      name: '測試使用者',
      emailVerified: true,
      createdAt: DateTime(2024, 1, 1),
    );

    /// 測試用 Token
    final testTokens = AuthTokens(
      accessToken: 'test-access-token',
      refreshToken: 'test-refresh-token',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
    );

    setUpAll(() {
      // 提供 Mockito 需要的預設值
      provideDummy<Result<({User user, AuthTokens tokens})>>(
        Result.ok((user: testUser, tokens: testTokens)),
      );
      provideDummy<Result<void>>(const Result.ok(null));
    });

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      authStateNotifier = AuthStateNotifier();
    });

    tearDown(() {
      container.dispose();
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWith((_) async => mockAuthRepository),
          authStateProvider.overrideWithValue(authStateNotifier),
        ],
      );
    }

    group('初始化', () {
      test('有已登入使用者時應返回使用者資料', () async {
        when(
          mockAuthRepository.getCurrentUser(),
        ).thenAnswer((_) async => testUser);

        container = createContainer();

        final state = await container.read(authViewModelProvider.future);

        expect(state.user, isNotNull);
        expect(state.user!.email, 'test@example.com');
        expect(state.isLoggedIn, isTrue);
        verify(mockAuthRepository.getCurrentUser()).called(1);
      });

      test('無登入使用者時應返回空狀態', () async {
        when(mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);

        container = createContainer();

        final state = await container.read(authViewModelProvider.future);

        expect(state.user, isNull);
        expect(state.isLoggedIn, isFalse);
      });
    });

    group('login', () {
      test('成功登入應更新狀態並通知 AuthStateNotifier', () async {
        when(mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
        when(
          mockAuthRepository.login(
            email: anyNamed('email'),
            password: anyNamed('password'),
          ),
        ).thenAnswer(
          (_) async => Result.ok((user: testUser, tokens: testTokens)),
        );

        container = createContainer();
        await container.read(authViewModelProvider.future);

        final result = await container
            .read(authViewModelProvider.notifier)
            .login('test@example.com', 'password123');

        expect(result, isTrue);
        verify(
          mockAuthRepository.login(
            email: 'test@example.com',
            password: 'password123',
          ),
        ).called(1);

        final state = await container.read(authViewModelProvider.future);
        expect(state.user, isNotNull);
        expect(state.user!.email, 'test@example.com');
        expect(state.isSubmitting, isFalse);
        expect(state.errorMessage, isNull);

        // 驗證 AuthStateNotifier 已更新
        expect(authStateNotifier.isAuthenticated, isTrue);
      });

      test('登入失敗應設定錯誤訊息', () async {
        when(mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
        when(
          mockAuthRepository.login(
            email: anyNamed('email'),
            password: anyNamed('password'),
          ),
        ).thenAnswer(
          (_) async => Result.error(const AuthenticationException('帳號或密碼錯誤')),
        );

        container = createContainer();
        await container.read(authViewModelProvider.future);

        final result = await container
            .read(authViewModelProvider.notifier)
            .login('wrong@example.com', 'wrongpassword');

        expect(result, isFalse);

        final state = await container.read(authViewModelProvider.future);
        expect(state.user, isNull);
        expect(state.isSubmitting, isFalse);
        expect(state.errorMessage, isNotNull);
        expect(state.errorMessage, contains('Email 或密碼錯誤'));
      });

      test('登入完成後 isSubmitting 應為 false', () async {
        when(mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
        when(
          mockAuthRepository.login(
            email: anyNamed('email'),
            password: anyNamed('password'),
          ),
        ).thenAnswer(
          (_) async => Result.ok((user: testUser, tokens: testTokens)),
        );

        container = createContainer();
        await container.read(authViewModelProvider.future);

        await container
            .read(authViewModelProvider.notifier)
            .login('test@example.com', 'password123');

        // 登入完成後 isSubmitting 應為 false
        final finalState = await container.read(authViewModelProvider.future);
        expect(finalState.isSubmitting, isFalse);
      });

      test('網路錯誤應顯示適當的錯誤訊息', () async {
        when(mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
        when(
          mockAuthRepository.login(
            email: anyNamed('email'),
            password: anyNamed('password'),
          ),
        ).thenAnswer(
          (_) async => Result.error(const ConnectivityException('網路連線失敗')),
        );

        container = createContainer();
        await container.read(authViewModelProvider.future);

        await container
            .read(authViewModelProvider.notifier)
            .login('test@example.com', 'password123');

        final state = await container.read(authViewModelProvider.future);
        expect(state.errorMessage, contains('網路連線失敗'));
      });

      test('驗證錯誤應顯示適當的錯誤訊息', () async {
        when(mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
        when(
          mockAuthRepository.login(
            email: anyNamed('email'),
            password: anyNamed('password'),
          ),
        ).thenAnswer(
          (_) async => Result.error(const ValidationException('Email 格式無效')),
        );

        container = createContainer();
        await container.read(authViewModelProvider.future);

        await container
            .read(authViewModelProvider.notifier)
            .login('invalid-email', 'password123');

        final state = await container.read(authViewModelProvider.future);
        expect(state.errorMessage, contains('Email'));
      });
    });

    group('logout', () {
      test('成功登出應清除使用者狀態並通知 AuthStateNotifier', () async {
        when(
          mockAuthRepository.getCurrentUser(),
        ).thenAnswer((_) async => testUser);
        when(
          mockAuthRepository.logout(),
        ).thenAnswer((_) async => const Result.ok(null));

        container = createContainer();
        await container.read(authViewModelProvider.future);

        // 先確認已登入
        var state = await container.read(authViewModelProvider.future);
        expect(state.isLoggedIn, isTrue);

        // 更新 AuthStateNotifier 為已認證狀態
        authStateNotifier.updateStatus(true);
        expect(authStateNotifier.isAuthenticated, isTrue);

        await container.read(authViewModelProvider.notifier).logout();

        verify(mockAuthRepository.logout()).called(1);

        state = await container.read(authViewModelProvider.future);
        expect(state.user, isNull);
        expect(state.isLoggedIn, isFalse);

        // 驗證 AuthStateNotifier 已更新為未認證
        expect(authStateNotifier.isAuthenticated, isFalse);
      });
    });

    group('clearError', () {
      test('應該清除錯誤訊息', () async {
        when(mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
        when(
          mockAuthRepository.login(
            email: anyNamed('email'),
            password: anyNamed('password'),
          ),
        ).thenAnswer((_) async => Result.error(Exception('測試錯誤')));

        container = createContainer();
        await container.read(authViewModelProvider.future);

        // 觸發錯誤
        await container
            .read(authViewModelProvider.notifier)
            .login('test@example.com', 'password');

        var state = await container.read(authViewModelProvider.future);
        expect(state.errorMessage, isNotNull);

        container.read(authViewModelProvider.notifier).clearError();

        state = await container.read(authViewModelProvider.future);
        expect(state.errorMessage, isNull);
      });

      test('如果沒有錯誤訊息則不應改變狀態', () async {
        when(mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);

        container = createContainer();
        await container.read(authViewModelProvider.future);

        container.read(authViewModelProvider.notifier).clearError();

        final state = await container.read(authViewModelProvider.future);
        expect(state.errorMessage, isNull);
      });
    });

    group('AuthState', () {
      test('isLoggedIn 應該基於 user 是否存在', () {
        final stateWithUser = AuthState(
          user: User(
            id: '1',
            email: 'test@test.com',
            name: 'Test',
            emailVerified: true,
            createdAt: DateTime(2024, 1, 1),
          ),
        );
        expect(stateWithUser.isLoggedIn, isTrue);

        const stateWithoutUser = AuthState();
        expect(stateWithoutUser.isLoggedIn, isFalse);
      });

      test('copyWith 應正確複製並修改指定欄位', () {
        final initialState = AuthState(
          user: User(
            id: '1',
            email: 'test@test.com',
            name: 'Test',
            emailVerified: true,
            createdAt: DateTime(2024, 1, 1),
          ),
          isSubmitting: true,
          errorMessage: '初始錯誤',
        );

        final newState = initialState.copyWith(
          isSubmitting: false,
          errorMessage: '新錯誤',
        );

        expect(newState.user, initialState.user);
        expect(newState.isSubmitting, isFalse);
        expect(newState.errorMessage, '新錯誤');
      });

      test('copyWith clearError 應清除錯誤訊息', () {
        const state = AuthState(errorMessage: '有錯誤');

        final clearedState = state.copyWith(clearError: true);

        expect(clearedState.errorMessage, isNull);
      });

      test('copyWith clearUser 應清除使用者', () {
        final state = AuthState(
          user: User(
            id: '1',
            email: 'test@test.com',
            name: 'Test',
            emailVerified: true,
            createdAt: DateTime(2024, 1, 1),
          ),
        );

        final clearedState = state.copyWith(clearUser: true);

        expect(clearedState.user, isNull);
      });
    });
  });
}
