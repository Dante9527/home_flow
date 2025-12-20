/// 認證 ViewModel
///
/// 管理登入、登出狀態和認證流程。
/// 整合 [AuthStateNotifier] 實現路由守衛的響應式更新
library;

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/auth_repository_impl.dart';
import '../../../data/services/auth/auth_state_notifier.dart';
import '../../../domain/exceptions/auth_exception.dart';
import '../../../domain/models/user.dart';

part 'auth_view_model.g.dart';

/// 認證狀態
///
/// 封裝認證相關的狀態資訊。
class AuthState {
  /// 當前使用者
  final User? user;

  /// 是否正在提交表單
  final bool isSubmitting;

  /// 錯誤訊息
  final String? errorMessage;

  const AuthState({this.user, this.isSubmitting = false, this.errorMessage});

  /// 是否已登入
  bool get isLoggedIn => user != null;

  /// 複製並修改
  AuthState copyWith({
    User? user,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// 認證 ViewModel
///
/// 管理使用者認證狀態,提供登入、登出功能
///
/// 範例:
/// ```dart
/// final authState = ref.watch(authViewModelProvider);
/// final authNotifier = ref.read(authViewModelProvider.notifier);
///
/// // 登入
/// await authNotifier.login(email, password);
///
/// // 登出
/// await authNotifier.logout();
/// ```
@riverpod
class AuthViewModel extends _$AuthViewModel {
  @override
  FutureOr<AuthState> build() async {
    final authRepository = await ref.watch(authRepositoryProvider.future);

    // 嘗試取得當前使用者
    final user = await authRepository.getCurrentUser();

    return AuthState(user: user);
  }

  /// 登入
  ///
  /// 參數:
  /// - [email] 使用者信箱
  /// - [password] 使用者密碼
  ///
  /// 成功時更新狀態為已登入,失敗時拋出 [AuthException]
  ///
  /// 拋出:
  /// - [AuthException] 登入失敗時拋出
  Future<bool> login(String email, String password) async {
    // 設定提交中狀態
    final currentState = state.value;
    state = AsyncData(
      currentState?.copyWith(isSubmitting: true, clearError: true) ??
          const AuthState(isSubmitting: true),
    );

    final authRepository = await ref.read(authRepositoryProvider.future);

    // 檢查 Provider 是否仍然有效
    if (!ref.mounted) return false;

    final result = await authRepository.login(email: email, password: password);

    // 再次檢查
    if (!ref.mounted) return false;

    return result.fold(
      onOk: (data) {
        state = AsyncData(AuthState(user: data.user, isSubmitting: false));

        // 更新 AuthStateNotifier（觸發路由守衛重新評估）
        ref.read(authStateProvider).updateStatus(true);

        return true;
      },
      onError: (error) {
        final errorState = state.value;
        final authException = _convertToAuthException(error);

        state = AsyncData(
          errorState?.copyWith(
                isSubmitting: false,
                errorMessage: authException.type.message,
              ) ??
              AuthState(
                isSubmitting: false,
                errorMessage: authException.type.message,
              ),
        );

        return false;
      },
    );
  }

  /// 登出
  ///
  /// 清除使用者資料和認證 Token。
  /// 同時更新 [AuthStateNotifier] 觸發路由守衛重新評估
  Future<void> logout() async {
    final authRepository = await ref.read(authRepositoryProvider.future);

    // 檢查 Provider 是否仍然有效
    if (!ref.mounted) return;

    await authRepository.logout();

    // 再次檢查
    if (!ref.mounted) return;

    // 更新 AuthStateNotifier（觸發路由守衛重新評估）
    ref.read(authStateProvider).updateStatus(false);

    state = const AsyncData(AuthState());
  }

  /// 清除錯誤訊息
  void clearError() {
    final currentState = state.value;
    if (currentState?.errorMessage != null) {
      state = AsyncData(currentState!.copyWith(clearError: true));
    }
  }

  /// 將異常轉換為 AuthException
  AuthException _convertToAuthException(Exception error) {
    final message = error.toString();

    // 處理常見錯誤
    if (message.contains('ValidationException')) {
      if (message.contains('Email')) {
        return const AuthException(AuthExceptionType.invalidEmail);
      }
      if (message.contains('密碼')) {
        return const AuthException(AuthExceptionType.passwordRequired);
      }
    }

    if (message.contains('AuthenticationException')) {
      return const AuthException(AuthExceptionType.invalidCredentials);
    }

    if (message.contains('ConnectivityException')) {
      return const AuthException(AuthExceptionType.networkError);
    }

    return const AuthException(AuthExceptionType.unknown);
  }
}
