/// 圖示尺寸設計 Token
///
/// 定義應用程式中所有圖示尺寸的標準化尺度
///
/// 遵循 Material 3 的圖示尺寸規範
///
/// 使用範例：
/// ```dart
/// Icon(
///   Icons.home,
///   size: iconLarge,
/// )
/// ```
library;

// ============================================
// 基礎圖示尺度 (Base Icon Scale)
// ============================================

/// 極小圖示 - 12px
///
/// 使用場景：狀態指示器、徽章
const double iconExtraSmall = 12.0;

/// 超小圖示 - 14px
///
/// 使用場景：Chip 內小圖示
const double iconSmall = 14.0;

/// 小圖示 - 16px
///
/// 使用場景：緊湊型列表
const double iconMedium = 16.0;

/// 標準圖示 - 20px
///
/// 使用場景：列表項圖示
const double iconBase = 20.0;

/// 大圖示 - 24px（Material 預設）
///
/// 使用場景：AppBar、標準按鈕、導航
const double iconLarge = 24.0;

/// 超大圖示 - 32px
///
/// 使用場景：CircleAvatar 內圖示
const double iconExtraLarge = 32.0;

/// 巨大圖示 - 40px
///
/// 使用場景：小型 Avatar
const double icon2xl = 40.0;

/// 特大圖示 - 48px
///
/// 使用場景：卡片圖示、空狀態圖示
const double icon3xl = 48.0;

/// 極大圖示 - 64px
///
/// 使用場景：詳情頁標題圖示
const double icon4xl = 64.0;

/// 大特大圖示 - 56px
///
/// 使用場景：設備標題圖示
const double icon3_5xl = 56.0;

/// 超極大圖示 - 80px
///
/// 使用場景：Splash 畫面、空狀態
const double icon5xl = 80.0;

/// 巨型圖示 - 96px
///
/// 使用場景：全螢幕預覽佔位圖示
const double icon5_5xl = 96.0;

/// 最大圖示 - 120px
///
/// 使用場景：大型視覺元素
const double icon6xl = 120.0;

// ============================================
// 語意化圖示尺寸 (Semantic Icon Sizes)
// ============================================

/// AppBar 圖示
const double iconAppBar = iconLarge; // 24

/// 列表項圖示
const double iconListItem = iconBase; // 20

/// 卡片圖示（也用於空狀態、自動化卡片）
const double iconCard = icon3xl; // 48

/// 詳情頁標題圖示
const double iconHeader = icon4xl; // 64

/// 載入動畫圖示
const double iconLoading = icon2xl; // 40

/// CircleAvatar 小型
const double circleAvatarSmall = icon2xl; // 40

/// CircleAvatar 圖示
const double circleAvatarIcon = iconExtraLarge; // 32

/// Chip 內圖示
const double chipIcon = iconSmall; // 14

/// 自動化標題圖示
const double automationHeaderIcon = icon4xl; // 64

/// 設備標題圖示
const double deviceHeaderIcon = icon3_5xl; // 56

/// 全螢幕預覽佔位圖示
const double iconPreviewPlaceholder = icon5_5xl; // 96

/// 全螢幕關閉按鈕圖示
const double iconCloseButton = iconExtraLarge; // 32

/// 錄影指示器圓點
const double iconRecordingDot = 10.0;

/// 電源按鈕圖示容器
const double powerButtonSize = icon5xl; // 80

/// 插座電源按鈕圖示容器
const double plugPowerButtonSize = icon6xl; // 120

/// 感測器資料圖示
const double sensorDataIcon = icon2xl; // 40

/// 房間卡片圖示容器
const double roomIconContainer = icon3xl; // 48

/// 房間卡片小圖示容器
const double roomIconContainerSmall = icon2xl; // 40

/// 品牌 Logo 大型
const double brandLogoLarge = icon6xl; // 120

/// 品牌 Logo 中型
const double brandLogoMedium = icon4xl; // 64

/// 骨架屏圓形大
const double skeletonCircleLarge = icon6xl; // 120

/// 骨架屏圓形中
const double skeletonCircleMedium = icon5xl; // 80

/// 骨架屏圓形小
const double skeletonCircleSmall = icon3xl; // 48
