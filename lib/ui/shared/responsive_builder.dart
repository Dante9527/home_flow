/// 響應式佈局建構器
///
/// 提供響應式佈局的建構工具,根據設備類型動態選擇佈局
library;

import 'package:flutter/material.dart';

import '../../utils/responsive/device_utils.dart';

/// 響應式建構器
///
/// 根據當前設備類型自動選擇對應的佈局建構函數。
/// 支援手機、平板、桌面三種佈局模式。
///
/// 參數:
/// - [mobile] 手機佈局建構函數 (必要)
/// - [tablet] 平板佈局建構函數 (可選,預設使用 mobile)
/// - [desktop] 桌面佈局建構函數 (可選,預設使用 tablet 或 mobile)
///
/// 範例:
/// ```dart
/// ResponsiveBuilder(
///   mobile: (context) => MobileLayout(),
///   tablet: (context) => TabletLayout(),
///   desktop: (context) => DesktopLayout(),
/// )
/// ```
class ResponsiveBuilder extends StatelessWidget {
  /// 手機佈局建構函數
  final Widget Function(BuildContext context) mobile;

  /// 平板佈局建構函數
  final Widget Function(BuildContext context)? tablet;

  /// 桌面佈局建構函數
  final Widget Function(BuildContext context)? desktop;

  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    final deviceType = getDeviceType(context);

    // 桌面優先,其次平板,最後手機
    if (deviceType.isDesktop && desktop != null) {
      return desktop!(context);
    }

    if (deviceType.isTablet && tablet != null) {
      return tablet!(context);
    }

    return mobile(context);
  }
}

/// 響應式值選擇器
///
/// 根據當前設備類型選擇對應的值。
/// 適用於需要根據設備類型調整參數的場景。
///
/// 參數:
/// - [context] BuildContext
/// - [mobile] 手機對應的值 (必要)
/// - [tablet] 平板對應的值 (可選)
/// - [desktop] 桌面對應的值 (可選)
///
/// 範例:
/// ```dart
/// final padding = responsiveValue(
///   context,
///   mobile: 16.0,
///   tablet: 24.0,
///   desktop: 32.0,
/// );
/// ```
T responsiveValue<T>(
  BuildContext context, {
  required T mobile,
  T? tablet,
  T? desktop,
}) {
  final deviceType = getDeviceType(context);

  if (deviceType.isDesktop && desktop != null) {
    return desktop;
  }

  if (deviceType.isTablet && tablet != null) {
    return tablet;
  }

  return mobile;
}
