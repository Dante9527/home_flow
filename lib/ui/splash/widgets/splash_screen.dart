/// 啟動畫面
///
/// 在應用程式初始化期間顯示品牌標誌和載入指示器，
/// 完成後自動導航到適當頁面（Home 或 Login）
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../data/services/app/app_initializer.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';

/// 啟動畫面
///
/// 顯示應用程式品牌和載入指示器，同時執行初始化邏輯。
/// 初始化完成後根據認證狀態導航到 Home 或 Login 頁面。
///
/// 初始化流程：
/// 1. 顯示 Logo 和 App 名稱
/// 2. 等待 [appInitializerProvider] 完成
/// 3. 根據 [InitializationResult.isLoggedIn] 導航
///
/// 範例:
/// ```dart
/// GoRoute(
///   path: RoutePaths.splash,
///   builder: (context, state) => const SplashScreen(),
/// )
/// ```
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initAsync = ref.watch(appInitializerProvider);

    // 監聽初始化完成，導航到適當頁面
    ref.listen(appInitializerProvider, (previous, next) {
      next.whenData((result) {
        if (context.mounted) {
          if (result.isLoggedIn) {
            context.go(RoutePaths.home);
          } else {
            context.go(RoutePaths.login);
          }
        }
      });
    });

    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Icon(
              Icons.home_rounded,
              size: icon5xl,
              color: theme.colorScheme.primary,
            ),
            SizedBox(height: spacingExtraLarge),

            // App 名稱
            Text(
              appName,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: fontWeightBold,
              ),
            ),
            SizedBox(height: spacingSmall),

            // 副標題
            Text(
              s.appSubtitle,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: loginExtraLargePadding),

            // Loading 或 Error 狀態
            initAsync.when(
              data: (_) => const SizedBox.shrink(),
              loading: () => const CircularProgressIndicator(),
              error: (error, _) => _ErrorContent(
                error: error,
                onRetry: () => ref.invalidate(appInitializerProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 錯誤內容元件
class _ErrorContent extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _ErrorContent({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.error_outline,
          size: iconCard,
          color: theme.colorScheme.error,
        ),
        SizedBox(height: spacingBase),
        Text(
          s.splashInitializationFailed,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
        SizedBox(height: spacingSmall),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: loginLargePadding),
          child: Text(
            error.toString(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(height: spacingBase),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(s.retry),
        ),
      ],
    );
  }
}
