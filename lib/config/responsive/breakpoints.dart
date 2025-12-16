/// 響應式斷點配置
///
/// 本文件定義應用程式的響應式斷點常數,所有斷點值基於
/// `screen_sizes.dart` 中的真實設備尺寸,確保斷點符合實際硬體規格
library;

export 'package:home_flow/config/constants/layout_config.dart';

// ============================================
// 標準斷點 (基於寬度)
// ============================================

/// 小型手機斷點 (360px)
///
/// 基於 Samsung Galaxy S21 的寬度
///
/// 適用於 < 360px 的小螢幕手機
const double smallPhone = 360;

/// 手機斷點 (600px)
///
/// 基於 Lenovo Tab P11 的寬度 (最小平板設備)
///
/// 適用於 < 600px 的一般手機
///
/// 符合 Material Design 的手機/平板分界點
const double mobile = 600;

/// 大型手機/小型平板斷點 (800px)
///
/// 基於 Samsung Galaxy Tab S7/S8 的寬度
///
/// 適用於 < 800px 的大螢幕手機或小型平板
const double largeMobile = 800;

/// 平板斷點 (1024px)
///
/// 基於 iPad Pro 12.9" 的寬度
///
/// 適用於 < 1024px 的平板設備
const double tablet = 1024;

/// 桌面斷點 (1440px)
///
/// 基於 15" 筆記型電腦的寬度
///
/// 適用於 >= 1440px 的桌面設備
const double desktop = 1440;

/// 大型桌面斷點 (1920px)
///
/// 基於 Full HD (1920x1080) 桌面的寬度
///
/// 適用於 >= 1920px 的大螢幕桌面
const double largeDesktop = 1920;

// ============================================
// 特殊裝置斷點
// ============================================

/// 10.1 吋平板斷點 (810px)
///
/// 基於常見 10.1" 平板直向邏輯寬度 (約 800px, 1920x1200@1.5x) 並預留少量裕度
///
/// 適用於 10.1 吋平板裝置
const double tablet10inch = 810;

/// 12 吋平板高度判斷值 (1366px)
///
/// 此值為 iPad Pro 12.9" 的**高度**（縱向尺寸）
///
/// 用於 device_utils.dart 中判斷設備是否為 iPad Pro 12.9"（橫向模式）
///
/// 注意：這不是寬度斷點，而是用於高度判斷
///
/// iPad Pro 12.9" 尺寸為 1024 x 1366，橫向時寬度為 1366
const double tablet12inch = 1366;

/// iPad Mini 斷點 (744px)
///
/// 基於 iPad Mini 8.3" 的寬度
///
/// 適用於 iPad Mini 系列設備 (744px x 1133px)
const double iPadMini = 744;

// ============================================
// 最小觸控目標尺寸
// ============================================

/// 手機最小觸控目標 (48pt)
///
/// 符合 Material Design 規範的最小觸控目標尺寸
const double minTouchTargetMobile = 48.0;

/// 平板最小觸控目標 (56pt)
///
/// 平板設備推薦的觸控目標尺寸,提供更好的操作體驗
const double minTouchTargetTablet = 56.0;
