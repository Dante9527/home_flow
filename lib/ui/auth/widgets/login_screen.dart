/// 登入畫面
///
/// 提供使用者登入介面,支援響應式佈局
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/responsive/breakpoints.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';
import '../../shared/responsive_builder.dart';
import '../view_models/auth_view_model.dart';
import 'login_form.dart';

/// 登入畫面
///
/// 顯示登入表單,並根據設備類型調整佈局:
/// - 手機: 全螢幕表單
/// - 平板/桌面: 置中卡片式表單
///
/// 範例:
/// ```dart
/// GoRoute(
///   path: RoutePaths.login,
///   builder: (context, state) => const LoginScreen(),
/// )
/// ```
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authViewModelProvider);
    final authNotifier = ref.read(authViewModelProvider.notifier);

    // 監聽登入成功
    ref.listen(authViewModelProvider, (previous, next) {
      next.whenData((state) {
        if (state.isLoggedIn) {
          context.go(RoutePaths.home);
        }
      });
    });

    return Scaffold(
      body: SafeArea(
        child: ResponsiveBuilder(
          mobile: (context) => _MobileLoginLayout(
            authAsync: authAsync,
            authNotifier: authNotifier,
          ),
          tablet: (context) => _TabletLoginLayout(
            authAsync: authAsync,
            authNotifier: authNotifier,
          ),
          desktop: (context) => _DesktopLoginLayout(
            authAsync: authAsync,
            authNotifier: authNotifier,
          ),
        ),
      ),
    );
  }
}

/// 手機版登入佈局
class _MobileLoginLayout extends StatelessWidget {
  final AsyncValue<AuthState> authAsync;
  final AuthViewModel authNotifier;

  const _MobileLoginLayout({
    required this.authAsync,
    required this.authNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(loginPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: loginExtraLargePadding),
          _LoginHeader(),
          SizedBox(height: loginExtraLargePadding),
          _buildForm(),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return authAsync.when(
      data: (state) => LoginForm(
        onSubmit: (email, password) async {
          await authNotifier.login(email, password);
        },
        isSubmitting: state.isSubmitting,
        errorMessage: state.errorMessage,
      ),
      loading: () => LoginForm(onSubmit: (e, p) async {}, isSubmitting: true),
      error: (error, _) => LoginForm(
        onSubmit: (email, password) async {
          await authNotifier.login(email, password);
        },
        errorMessage: error.toString(),
      ),
    );
  }
}

/// 平板版登入佈局
class _TabletLoginLayout extends StatelessWidget {
  final AsyncValue<AuthState> authAsync;
  final AuthViewModel authNotifier;

  const _TabletLoginLayout({
    required this.authAsync,
    required this.authNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(loginLargePadding),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxFormWidth),
          child: Card(
            elevation: cardElevation,
            child: Padding(
              padding: EdgeInsets.all(loginLargePadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _LoginHeader(),
                  SizedBox(height: loginLargePadding),
                  _buildForm(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return authAsync.when(
      data: (state) => LoginForm(
        onSubmit: (email, password) async {
          await authNotifier.login(email, password);
        },
        isSubmitting: state.isSubmitting,
        errorMessage: state.errorMessage,
      ),
      loading: () => LoginForm(onSubmit: (e, p) async {}, isSubmitting: true),
      error: (error, _) => LoginForm(
        onSubmit: (email, password) async {
          await authNotifier.login(email, password);
        },
        errorMessage: error.toString(),
      ),
    );
  }
}

/// 桌面版登入佈局
class _DesktopLoginLayout extends StatelessWidget {
  final AsyncValue<AuthState> authAsync;
  final AuthViewModel authNotifier;

  const _DesktopLoginLayout({
    required this.authAsync,
    required this.authNotifier,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Row(
      children: [
        // 左側品牌區域
        Expanded(
          child: Container(
            color: theme.colorScheme.primaryContainer,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.home_rounded,
                    size: brandLogoLarge,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  SizedBox(height: spacingExtraLarge),
                  Text(
                    appName,
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: fontWeightBold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  SizedBox(height: spacingSmall),
                  Text(
                    s.appSubtitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer.withValues(
                        alpha: opacity80,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // 右側登入表單
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(loginExtraLargePadding),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxFormWidth),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.loginWelcomeBack,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: fontWeightBold,
                      ),
                    ),
                    SizedBox(height: spacingSmall),
                    Text(
                      s.loginSubtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: loginLargePadding),
                    _buildForm(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return authAsync.when(
      data: (state) => LoginForm(
        onSubmit: (email, password) async {
          await authNotifier.login(email, password);
        },
        isSubmitting: state.isSubmitting,
        errorMessage: state.errorMessage,
      ),
      loading: () => LoginForm(onSubmit: (e, p) async {}, isSubmitting: true),
      error: (error, _) => LoginForm(
        onSubmit: (email, password) async {
          await authNotifier.login(email, password);
        },
        errorMessage: error.toString(),
      ),
    );
  }
}

/// 登入頁面標題
class _LoginHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Column(
      children: [
        Icon(
          Icons.home_rounded,
          size: brandLogoMedium,
          color: theme.colorScheme.primary,
        ),
        SizedBox(height: spacingBase),
        Text(
          appName,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: fontWeightBold,
          ),
        ),
        SizedBox(height: spacingSmall),
        Text(
          s.appSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
