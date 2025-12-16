/// UI 尺寸設計 Token
///
/// 定義應用中常用元件的標準尺寸，確保一致的視覺體驗
///
/// 包含列表項目、導航元件、控制元件等尺寸常數
///
/// 範例：
/// ```dart
/// SizedBox(
///   height: listItemHeight,
///   child: ListTile(...),
/// )
/// ```
library;

// ============================================
// 列表項目尺寸 (List Item Sizes)
// ============================================

/// 標準列表項目高度 - 72px
///
/// 使用場景：包含頭像、標題和副標題的標準列表項
const double listItemHeight = 72.0;

/// 小列表項目高度 - 56px
///
/// 使用場景：僅有標題或單行文字的列表項
const double listItemHeightSmall = 56.0;

/// 緊湊列表項目高度 - 48px
///
/// 使用場景：密集列表、選項列表
const double listItemHeightCompact = 48.0;

// ============================================
// 導航元件尺寸 (Navigation Sizes)
// ============================================

/// AppBar 高度 - 56px
///
/// 符合 Material Design 標準 AppBar 高度
const double appBarHeight = 56.0;

/// BottomNavigationBar 高度 - 80px
///
/// 包含圖示和標籤的底部導航列標準高度
const double bottomNavBarHeight = 80.0;

/// NavigationRail 寬度 - 72px
///
/// 平板/桌面版側邊導航標準寬度
const double navigationRailWidth = 72.0;

/// NavigationDrawer 寬度 - 256px
///
/// 展開的抽屜式導航標準寬度
const double navigationDrawerWidth = 256.0;

// ============================================
// 控制元件尺寸 (Control Sizes)
// ============================================

/// Switch 控制項寬度 - 48px
///
/// Material Design Switch 標準寬度
const double switchWidth = 48.0;

/// Switch 控制項高度 - 28px
///
/// Material Design Switch 標準高度
const double switchHeight = 28.0;

/// Checkbox/Radio 尺寸 - 24px
///
/// 標準選擇控制項尺寸
const double checkboxSize = 24.0;

/// Slider 軌道高度 - 4px
///
/// Slider 控制項軌道厚度
const double sliderTrackHeight = 4.0;

/// Slider 拇指尺寸 - 20px
///
/// Slider 控制項拖動指示器尺寸
const double sliderThumbSize = 20.0;

// ============================================
// 按鈕尺寸 (Button Sizes)
// ============================================

/// 標準按鈕高度 - 48px
///
/// ElevatedButton、FilledButton 標準高度
const double buttonHeight = 48.0;

/// 小按鈕高度 - 36px
///
/// 緊湊佈局使用的較小按鈕
const double buttonHeightSmall = 36.0;

/// FAB 尺寸 - 56px
///
/// FloatingActionButton 標準尺寸
const double fabSize = 56.0;

/// 小型 FAB 尺寸 - 40px
///
/// FloatingActionButton.small 尺寸
const double fabSizeSmall = 40.0;

/// 大型 FAB 尺寸 - 96px
///
/// FloatingActionButton.large 尺寸
const double fabSizeLarge = 96.0;

// ============================================
// 卡片尺寸 (Card Sizes)
// ============================================

/// 設備卡片最小寬度 - 160px
///
/// 響應式網格中設備卡片的最小寬度
const double deviceCardMinWidth = 160.0;

/// 設備卡片最大寬度 - 200px
///
/// 響應式網格中設備卡片的最大寬度
const double deviceCardMaxWidth = 200.0;

/// 場景卡片高度 - 120px
///
/// 場景快捷卡片的標準高度
const double sceneCardHeight = 120.0;

// ============================================
// 輸入欄位尺寸 (Input Sizes)
// ============================================

/// 文字輸入欄位高度 - 56px
///
/// TextField 標準高度（含邊框和標籤）
const double textFieldHeight = 56.0;

/// 搜尋欄高度 - 48px
///
/// SearchBar 標準高度
const double searchBarHeight = 48.0;

/// 下拉選單項目高度 - 48px
///
/// DropdownMenuItem 標準高度
const double dropdownItemHeight = 48.0;

// ============================================
// 表單元件寬度 (Form Component Widths)
// ============================================

/// 下拉選單寬度 - 150px
///
/// DropdownButton 標準寬度
const double dropdownWidth = 150.0;

/// 緊湊按鈕寬度 - 80px
///
/// 小型操作按鈕寬度
const double compactButtonWidth = 80.0;

/// 小型輸入欄位寬度 - 100px
///
/// 數字輸入等小型欄位
const double inputFieldWidthSmall = 100.0;

/// 中型輸入欄位寬度 - 120px
///
/// 一般輸入欄位寬度
const double inputFieldWidthMedium = 120.0;

/// 標籤寬度 - 80px
///
/// 表單標籤標準寬度
const double labelWidth = 80.0;

// ============================================
// 標題區域尺寸 (Header Sizes)
// ============================================

/// 標題區域高度 - 64px
///
/// 自訂標題區域高度
const double headerHeight = 64.0;

// ============================================
// 滑桿尺寸變體 (Slider Size Variants)
// ============================================

/// Slider 軌道高度（大型）- 8px
///
/// 設備控制頁面使用的加大滑桿軌道高度
const double sliderTrackHeightLarge = 8.0;

/// Slider 拇指半徑（大型）- 12px
///
/// 設備控制頁面使用的加大滑桿拇指半徑
const double sliderThumbRadiusLarge = 12.0;

// ============================================
// 網格佈局比例 (Grid Aspect Ratios)
// ============================================

/// 房間卡片寬高比
///
/// 預設 1.5，用於首頁房間網格
const double roomCardAspectRatio = 1.5;

/// 場景卡片寬高比
///
/// 預設 2.0，用於場景列表網格
const double sceneCardAspectRatio = 2.0;

/// 設備卡片寬高比
///
/// 預設 2.5，用於房間詳情頁的設備網格
const double deviceCardAspectRatio = 2.5;
