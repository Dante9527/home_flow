import 'package:flutter/material.dart';
import 'package:home_flow/l10n/app_localizations.dart';

/// 測試用的 MaterialApp 包裝器
///
/// 自動配置本地化設定,避免每個測試重複配置
///
/// 範例:
/// ```dart
/// await tester.pumpWidget(
///   TestApp(
///     screenSize: const Size(360, 800),
///     child: MyWidget(),
///   ),
/// );
/// ```
class TestApp extends StatelessWidget {
  /// 要包裝的子 Widget
  final Widget child;

  /// 可選的螢幕尺寸,用於模擬不同設備
  final Size? screenSize;

  /// 可選的語言環境,預設為繁體中文
  final Locale? locale;

  const TestApp({super.key, required this.child, this.screenSize, this.locale});

  @override
  Widget build(BuildContext context) {
    Widget app = MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale ?? const Locale('zh', 'TW'),
      home: child,
    );

    if (screenSize != null) {
      app = MediaQuery(
        data: MediaQueryData(size: screenSize!),
        child: app,
      );
    }

    return app;
  }
}
