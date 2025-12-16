/// 設備判斷工具函數
///
/// 提供設備類型判斷、響應式佈局工具函數
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:home_flow/config/responsive/breakpoints.dart';

// ============================================
// 裝置類型判斷函數
// ============================================

/// 判斷是否為手機設備。
///
/// 根據螢幕寬度判斷是否為手機:
/// - 寬度 < 600px: 手機設備
///
/// 參數:
/// - [context] BuildContext,用於獲取螢幕寬度
///
/// 返回 `true` 如果是手機設備,否則 `false`。
///
/// 範例:
/// ```dart
/// if (isMobile(context)) {
///   return MobileLayout();
/// }
/// ```
bool isMobile(BuildContext context) {
  final width = MediaQuery.of(context).size.width;

  return width < mobile;
}

/// 判斷是否為大型手機設備。
///
/// 根據螢幕寬度判斷是否為大型手機:
/// - 600px ≤ 寬度 < 1024px: 大型手機
///
/// 參數:
/// - [context] BuildContext,用於獲取螢幕寬度
///
/// 返回 `true` 如果是大型手機設備,否則 `false`。
bool isLargeMobile(BuildContext context) {
  final width = MediaQuery.of(context).size.width;

  return width >= mobile && width < tablet;
}

/// 判斷是否為平板設備。
///
/// 根據螢幕寬度判斷是否為平板:
/// - 1024px ≤ 寬度 < 1440px: 平板設備
///
/// 參數:
/// - [context] BuildContext,用於獲取螢幕寬度
///
/// 返回 `true` 如果是平板設備,否則 `false`。
///
/// 範例:
/// ```dart
/// if (isTablet(context)) {
///   return TabletLayout();
/// }
/// ```
bool isTablet(BuildContext context) {
  final width = MediaQuery.of(context).size.width;

  return width >= tablet && width < desktop;
}

/// 判斷是否為桌面設備。
///
/// 根據螢幕寬度判斷是否為桌面:
/// - 寬度 ≥ 1440px: 桌面設備
///
/// 參數:
/// - [context] BuildContext,用於獲取螢幕寬度
///
/// 返回 `true` 如果是桌面設備,否則 `false`。
///
/// 範例:
/// ```dart
/// if (isDesktop(context)) {
///   return DesktopLayout();
/// }
/// ```
bool isDesktop(BuildContext context) {
  final width = MediaQuery.of(context).size.width;

  return width >= desktop;
}

/// 判斷是否為 10.1 吋平板。
///
/// 使用對角線長度和寬度綜合判斷:
/// - 對角線: 13.5-14.5 英吋
/// - 寬度: 1880-1960px
///
/// 參數:
/// - [context] BuildContext,用於獲取螢幕資訊
///
/// 返回 `true` 如果是 10.1 吋平板,否則 `false`。
///
/// 範例:
/// ```dart
/// if (is10InchTablet(context)) {
///   return Tablet10InchLayout();
/// }
/// ```
bool is10InchTablet(BuildContext context) {
  final mediaQuery = MediaQuery.of(context);
  final size = mediaQuery.size;
  final diagonal = calculateDiagonalInches(size, mediaQuery.devicePixelRatio);

  // 對角線在 13.5-14.5 英吋之間
  // 且寬度在 1880-1960px 之間
  return diagonal >= 13.5 &&
      diagonal <= 14.5 &&
      size.width >= 1880 &&
      size.width <= 1960;
}

/// 判斷是否為 iPad Mini。
///
/// 根據寬度判斷是否為 iPad Mini:
/// - 寬度: 724-764px (744px ± 20px)
///
/// 參數:
/// - [context] BuildContext,用於獲取螢幕寬度
///
/// 返回 `true` 如果是 iPad Mini,否則 `false`。
bool isiPadMini(BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  // iPad Mini 通常為 744px 寬
  return (width >= iPadMini - 20 && width <= iPadMini + 20);
}

/// 判斷是否為 iPad Pro。
///
/// 根據寬度和高度判斷是否為 iPad Pro 12.9":
/// - 寬度: 1004-1044px (1024px ± 20px)
/// - 高度: 1346-1386px (1366px ± 20px)
///
/// 參數:
/// - [context] BuildContext,用於獲取螢幕尺寸
///
/// 返回 `true` 如果是 iPad Pro,否則 `false`。
bool isiPadPro(BuildContext context) {
  final size = MediaQuery.of(context).size;
  // iPad Pro 12.9" 通常為 1024px x 1366px (使用 tablet 常數，值相同)
  return (size.width >= tablet - 20 && size.width <= tablet + 20) &&
      (size.height >= tablet12inch - 20 && size.height <= tablet12inch + 20);
}

// ============================================
// 設備類型獲取
// ============================================

/// 獲取當前設備類型。
///
/// 根據螢幕寬度和特殊條件判斷設備類型:
/// - < 360px: [DeviceType.smallPhone]
/// - < 600px: [DeviceType.mobile]
/// - < 1024px: [DeviceType.largeMobile]
/// - < 1440px: [DeviceType.tablet] 或 [DeviceType.tablet10inch]
/// - < 1920px: [DeviceType.desktop]
/// - ≥ 1920px: [DeviceType.largeDesktop]
///
/// 參數:
/// - [context] BuildContext,用於獲取螢幕資訊
///
/// 返回 [DeviceType] 枚舉值。
///
/// 範例:
/// ```dart
/// final deviceType = getDeviceType(context);
/// switch (deviceType) {
///   case DeviceType.mobile:
///     return MobileLayout();
///   case DeviceType.tablet:
///     return TabletLayout();
///   case DeviceType.desktop:
///     return DesktopLayout();
/// }
/// ```
DeviceType getDeviceType(BuildContext context) {
  final width = MediaQuery.of(context).size.width;

  // 早期返回模式,從小到大檢查
  if (width < smallPhone) return DeviceType.smallPhone;
  if (width < mobile) return DeviceType.mobile;
  if (width < tablet) return DeviceType.largeMobile;

  // 平板範圍需要特殊處理 (10.1 吋平板檢測)
  if (width < desktop) {
    return is10InchTablet(context)
        ? DeviceType.tablet10inch
        : DeviceType.tablet;
  }

  if (width < largeDesktop) return DeviceType.desktop;

  return DeviceType.largeDesktop;
}

// ============================================
// 響應式佈局工具函數
// ============================================

/// 計算螢幕對角線長度 (英吋)。
///
/// 使用物理像素和假設的 DPI 計算對角線長度:
/// - 物理像素 = 邏輯像素 × devicePixelRatio
/// - 對角線英吋 = √(寬² + 高²) / 160 DPI
///
/// 參數:
/// - [size] 螢幕邏輯尺寸
/// - [devicePixelRatio] 設備像素比,必須為正數
///
/// 返回對角線長度 (英吋)。
///
/// 拋出:
/// - [ArgumentError] 如果 devicePixelRatio 不是正數
///
/// 範例:
/// ```dart
/// final size = MediaQuery.of(context).size;
/// final ratio = MediaQuery.of(context).devicePixelRatio;
/// final diagonal = calculateDiagonalInches(size, ratio);
/// // 約 10.1 英吋
/// ```
double calculateDiagonalInches(Size size, double devicePixelRatio) {
  if (devicePixelRatio <= 0) {
    throw ArgumentError(
      'devicePixelRatio must be positive, got: $devicePixelRatio',
    );
  }

  // 計算物理像素
  final physicalWidth = size.width * devicePixelRatio;
  final physicalHeight = size.height * devicePixelRatio;

  // 計算對角線像素
  final diagonalPixels = sqrt(pow(physicalWidth, 2) + pow(physicalHeight, 2));

  // 假設 160 dpi (標準 Android mdpi)
  // 實際 dpi 可能不同,這只是一個估算
  const assumedDpi = 160.0;

  return diagonalPixels / assumedDpi;
}

/// 根據設備類型獲取最小觸控目標尺寸。
///
/// 返回適合當前設備的最小觸控目標尺寸:
/// - 平板/桌面: [minTouchTargetTablet] (56pt)
/// - 手機: [minTouchTargetMobile] (48pt)
///
/// 參數:
/// - [context] BuildContext,用於判斷設備類型
///
/// 返回最小觸控目標尺寸 (pt)。
///
/// 範例:
/// ```dart
/// final minSize = getMinTouchTargetSize(context);
/// return Container(
///   constraints: BoxConstraints(minHeight: minSize, minWidth: minSize),
///   child: button,
/// );
/// ```
double getMinTouchTargetSize(BuildContext context) {
  if (isTablet(context) || isDesktop(context)) {
    return minTouchTargetTablet;
  }

  return minTouchTargetMobile;
}

/// 獲取適合當前設備的內容寬度。
///
/// 根據設備類型返回適當的內容寬度:
/// - 桌面 (≥ 1440px): min(寬度 × 0.8, 1200px)
/// - 平板 (≥ 1024px): 寬度 × 0.9
/// - 手機: 寬度 × 1.0
///
/// 參數:
/// - [context] BuildContext,用於獲取螢幕寬度
///
/// 返回內容寬度 (px)。
///
/// 範例:
/// ```dart
/// final contentWidth = getContentWidth(context);
/// return Center(
///   child: ConstrainedBox(
///     constraints: BoxConstraints(maxWidth: contentWidth),
///     child: content,
///   ),
/// );
/// ```
double getContentWidth(BuildContext context) {
  final width = MediaQuery.of(context).size.width;

  if (width >= desktop) return min(width * 0.8, maxContentWidth);
  if (width >= tablet) return width * 0.9;

  return width;
}

/// 獲取網格列數。
///
/// 根據設備類型返回適當的網格列數:
/// - 小型手機/手機: 2 列
/// - 大型手機/平板: 3 列
/// - 10.1 吋平板: 4 列
/// - 桌面: 5 列
/// - 大型桌面: 6 列
///
/// 參數:
/// - [context] BuildContext,用於判斷設備類型
///
/// 返回網格列數。
///
/// 範例:
/// ```dart
/// final columns = getGridColumnCount(context);
/// return GridView.count(
///   crossAxisCount: columns,
///   children: items,
/// );
/// ```
int getGridColumnCount(BuildContext context) {
  final deviceType = getDeviceType(context);

  switch (deviceType) {
    case DeviceType.smallPhone:
    case DeviceType.mobile:
      return 2;
    case DeviceType.largeMobile:
    case DeviceType.tablet:
      return 3;
    case DeviceType.tablet10inch:
      return 4;
    case DeviceType.desktop:
      return 5;
    case DeviceType.largeDesktop:
      return 6;
  }
}

/// 獲取側邊導航欄寬度。
///
/// 根據設備類型返回適當的導航欄寬度:
/// - 桌面: 256px (展開狀態)
/// - 平板: 72px (收合狀態,僅圖示)
/// - 手機: 0px (不顯示側邊導航)
///
/// 參數:
/// - [context] BuildContext,用於判斷設備類型
///
/// 返回導航欄寬度 (px)。
///
/// 範例:
/// ```dart
/// final navWidth = getNavRailWidth(context);
/// if (navWidth > 0) {
///   return NavigationRail(width: navWidth);
/// }
/// ```
double getNavRailWidth(BuildContext context) {
  if (isDesktop(context)) return 256; // 展開狀態
  if (isTablet(context)) return 72; // 收合狀態

  return 0; // 手機不顯示
}

// ============================================
// 設備類型枚舉
// ============================================

/// 設備類型枚舉。
///
/// 定義所有支援的設備類型,用於響應式佈局判斷。
enum DeviceType {
  /// 小型手機 (< 360px)
  smallPhone,

  /// 手機 (< 600px)
  mobile,

  /// 大型手機 (< 1024px)
  largeMobile,

  /// 平板 (< 1440px)
  tablet,

  /// 10.1 吋平板
  tablet10inch,

  /// 桌面 (< 1920px)
  desktop,

  /// 大型桌面 (≥ 1920px)
  largeDesktop,
}

// ============================================
// DeviceType Extension
// ============================================

/// DeviceType 擴展方法,提供設備類型的便捷判斷。
///
/// 允許快速判斷設備是否屬於某一大類:
/// ```dart
/// if (deviceType.isMobile) {
///   // 手機佈局
/// } else if (deviceType.isTablet) {
///   // 平板佈局
/// }
/// ```
extension DeviceTypeExtension on DeviceType {
  /// 是否為手機類型 (包含小型手機、手機、大型手機)。
  ///
  /// 返回 `true` 如果設備類型為任何手機類型。
  bool get isMobile =>
      this == DeviceType.smallPhone ||
      this == DeviceType.mobile ||
      this == DeviceType.largeMobile;

  /// 是否為平板類型 (包含平板、10.1 吋平板)。
  ///
  /// 返回 `true` 如果設備類型為任何平板類型。
  bool get isTablet =>
      this == DeviceType.tablet || this == DeviceType.tablet10inch;

  /// 是否為桌面類型 (包含桌面、大型桌面)。
  ///
  /// 返回 `true` 如果設備類型為任何桌面類型。
  bool get isDesktop =>
      this == DeviceType.desktop || this == DeviceType.largeDesktop;

  /// 獲取設備類型的中文顯示名稱。
  ///
  /// 返回設備類型的本地化名稱。
  ///
  /// 範例:
  /// ```dart
  /// final name = deviceType.displayName;
  /// // '10.1吋平板'
  /// ```
  String get displayName {
    switch (this) {
      case DeviceType.smallPhone:
        return '小型手機';
      case DeviceType.mobile:
        return '手機';
      case DeviceType.largeMobile:
        return '大型手機';
      case DeviceType.tablet:
        return '平板';
      case DeviceType.tablet10inch:
        return '10.1 吋平板';
      case DeviceType.desktop:
        return '桌面';
      case DeviceType.largeDesktop:
        return '大型桌面';
    }
  }
}
