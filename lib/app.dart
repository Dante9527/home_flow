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

  /// 快取的淺色主題（避免每次 build 重新建構）
  static final _lightTheme = getLightTheme();

  /// 快取的深色主題（避免每次 build 重新建構）
  static final _darkTheme = getDarkTheme();

  /// 快取的本地化代理列表
  static const _localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final localeAsync = ref.watch(localeProvider);

    // 使用 value 避免三分支重複建構 MaterialApp
    // loading/error 時使用 null（跟隨系統語言）
    final locale = localeAsync.value;

    return MaterialApp.router(
      // ============================================
      // 基礎配置
      // ============================================
      title: 'HomeFlow',
      debugShowCheckedModeBanner: false,

      // ============================================
      // 主題配置（使用快取的主題實例）
      // ============================================
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: themeMode,

      // ============================================
      // 國際化配置
      // ============================================
      localizationsDelegates: _localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,

      // ============================================
      // 路由配置
      // ============================================
      routerConfig: router,
    );
  }
}
