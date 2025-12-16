/// HomeFlow 根 Widget
///
/// 定義應用程式的 MaterialApp 配置,整合主題、路由與國際化設定
library;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/themes/dark_theme.dart';
import 'config/themes/light_theme.dart';
import 'l10n/app_localizations.dart';
import 'routing/app_router.dart';
import 'ui/settings/providers/locale_provider.dart';
import 'ui/settings/providers/theme_mode_provider.dart';

/// HomeFlow 應用程式根 Widget
///
/// 使用 [ConsumerWidget] 監聽 Riverpod Provider,
/// 配置 [MaterialApp.router] 作為路由型應用程式
///
/// 範例:
/// ```dart
/// runApp(
///   const ProviderScope(
///     child: HomeFlowApp(),
///   ),
/// );
/// ```
class HomeFlowApp extends ConsumerWidget {
  const HomeFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final localeAsync = ref.watch(localeProvider);

    return localeAsync.when(
      data: (locale) {
        return MaterialApp.router(
          // ============================================
          // 基礎配置
          // ============================================
          title: 'HomeFlow',
          debugShowCheckedModeBanner: false,

          // ============================================
          // 主題配置
          // ============================================
          theme: getLightTheme(),
          darkTheme: getDarkTheme(),
          themeMode: themeMode,

          // ============================================
          // 國際化配置
          // ============================================
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,

          // ============================================
          // 路由配置
          // ============================================
          routerConfig: router,
        );
      },
      loading: () {
        return MaterialApp.router(
          title: 'HomeFlow',
          debugShowCheckedModeBanner: false,
          theme: getLightTheme(),
          darkTheme: getDarkTheme(),
          themeMode: themeMode,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        );
      },
      error: (error, stackTrace) {
        return MaterialApp.router(
          title: 'HomeFlow',
          debugShowCheckedModeBanner: false,
          theme: getLightTheme(),
          darkTheme: getDarkTheme(),
          themeMode: themeMode,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        );
      },
    );
  }
}
