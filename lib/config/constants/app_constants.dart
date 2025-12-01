/// 應用程式通用常數配置
///
/// 定義所有應用中使用的常數,包含時間、快取、UI 等配置。
///
library;

// ============================================
// 應用資訊
// ============================================

/// 應用名稱
const String appName = 'HomeFlow';

/// 應用版本號
const String appVersion = '1.0.0';

/// 應用構建版本號
const int buildNumber = 1;

/// 開發者資訊
const String developer = 'Dante';

// ============================================
// 時間相關常數
// ============================================

/// API 請求超時時間
///
/// 預設 30 秒,適用於所有 HTTP 請求。
const Duration apiTimeout = Duration(seconds: 30);

/// MQTT 連線超時時間
///
/// 預設 10 秒,用於建立 MQTT 連線。
const Duration mqttConnectTimeout = Duration(seconds: 10);

/// MQTT 保持連線時間
///
/// 預設 60 秒,用於維持 MQTT 心跳。
const Duration mqttKeepAlive = Duration(seconds: 60);

/// 自動重連間隔時間
///
/// 預設 5 秒,連線失敗後的重試間隔。
const Duration reconnectInterval = Duration(seconds: 5);

/// 資料刷新間隔時間
///
/// 預設 5 秒,定期更新資料的間隔。
const Duration refreshInterval = Duration(seconds: 5);

/// 自動重試最大嘗試次數
///
/// 預設 3 次,超過後將停止重試。
const int maxRetryAttempts = 3;

/// 防抖延遲時間
///
/// 預設 500 毫秒,用於防止短時間內重複觸發。
const Duration debounceDelay = Duration(milliseconds: 500);

/// 節流延遲時間
///
/// 預設 300 毫秒,用於限制觸發頻率。
const Duration throttleDelay = Duration(milliseconds: 300);

// ============================================
// 快取相關常數
// ============================================

/// 快取過期時間
///
/// 預設 1 小時,超過此時間的快取將被視為過期。
const Duration cacheExpiration = Duration(hours: 1);

/// 最大快取大小 (位元組)
///
/// 預設 50 MB (52,428,800 bytes),超過此大小將清理舊快取。
const int maxCacheSize = 50 * 1024 * 1024;

/// 圖片快取最大數量
///
/// 預設 100 張,超過後將移除最舊的圖片。
const int maxImageCacheCount = 100;

/// 圖片快取最大大小 (位元組)
///
/// 預設 20 MB (20,971,520 bytes),圖片快取的最大儲存空間。
const int maxImageCacheSize = 20 * 1024 * 1024;

// ============================================
// UI 相關常數
// ============================================

/// 卡片圓角半徑
///
/// 預設 12.0,適用於所有卡片元件。
const double cardRadius = 12.0;

/// 按鈕圓角半徑
///
/// 預設 8.0,適用於所有按鈕元件。
const double buttonRadius = 8.0;

/// Dialog 圓角半徑
///
/// 預設 16.0,適用於對話框。
const double dialogRadius = 16.0;

/// BottomSheet 圓角半徑
///
/// 預設 16.0,適用於底部彈出面板。
const double bottomSheetRadius = 16.0;

/// 標準間距
///
/// 預設 16.0,最常用的元件間距。
const double standardPadding = 16.0;

/// 小間距
///
/// 預設 8.0,用於較緊湊的佈局。
const double smallPadding = 8.0;

/// 大間距
///
/// 預設 24.0,用於需要更多空白的佈局。
const double largePadding = 24.0;

/// 列表項目高度
///
/// 預設 72.0,標準列表項目的高度。
const double listItemHeight = 72.0;

/// 小列表項目高度
///
/// 預設 56.0,較小的列表項目高度。
const double smallListItemHeight = 56.0;

/// AppBar 高度
///
/// 預設 56.0,符合 Material Design 規範。
const double appBarHeight = 56.0;

/// BottomNavigationBar 高度
///
/// 預設 80.0,包含圖示和文字的底部導航列。
const double bottomNavBarHeight = 80.0;

// ============================================
// 動畫相關常數
// ============================================

/// 標準動畫時長
///
/// 預設 300 毫秒,適用於大多數動畫效果。
const Duration animationDuration = Duration(milliseconds: 300);

/// 快速動畫時長
///
/// 預設 150 毫秒,適用於快速回饋動畫。
const Duration fastAnimationDuration = Duration(milliseconds: 150);

/// 慢速動畫時長
///
/// 預設 500 毫秒,適用於需要強調的動畫。
const Duration slowAnimationDuration = Duration(milliseconds: 500);

/// 頁面轉場動畫時長
///
/// 預設 350 毫秒,適用於頁面切換動畫。
const Duration pageTransitionDuration = Duration(milliseconds: 350);

// ============================================
// 分頁相關常數
// ============================================

/// 每頁資料數量
///
/// 預設 20 筆,適合大多數列表顯示。
const int pageSize = 20;

/// 初始頁碼
///
/// 預設從第 1 頁開始。
const int initialPage = 1;

/// 最大頁碼
///
/// 預設 100 頁,防止無限載入。
const int maxPages = 100;

// ============================================
// 驗證相關常數
// ============================================

/// 最小密碼長度
///
/// 預設 8 個字元,符合安全性建議。
const int minPasswordLength = 8;

/// 最大密碼長度
///
/// 預設 32 個字元。
const int maxPasswordLength = 32;

/// 最小使用者名長度
///
/// 預設 3 個字元。
const int minUsernameLength = 3;

/// 最大使用者名長度
///
/// 預設 20 個字元。
const int maxUsernameLength = 20;

/// Email 正則表達式
///
/// 驗證標準的 Email 格式。
const String emailRegex = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';

/// 密碼正則表達式
///
/// 至少包含一個大寫字母、一個小寫字母、一個數字,長度至少 8 個字元。
const String passwordRegex =
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d@$!%*?&]{8,}$';

// ============================================
// 設備控制相關常數
// ============================================

/// 預設溫度
///
/// 預設 24.0°C,舒適的室溫。
const double defaultTemperature = 24.0;

/// 最低溫度
///
/// 預設 16.0°C,空調最低溫度。
const double minTemperature = 16.0;

/// 最高溫度
///
/// 預設 30.0°C,空調最高溫度。
const double maxTemperature = 30.0;

/// 溫度調整間隔
///
/// 預設 0.5°C,每次調整的溫度增量。
const double temperatureStep = 0.5;

/// 預設亮度百分比
///
/// 預設 100%,最亮狀態。
const int defaultBrightness = 100;

/// 最低亮度百分比
///
/// 預設 0%,完全關閉。
const int minBrightness = 0;

/// 最高亮度百分比
///
/// 預設 100%,最亮狀態。
const int maxBrightness = 100;

/// 亮度調整間隔
///
/// 預設 10%,每次調整的亮度增量。
const int brightnessStep = 10;

/// 色溫最低值
///
/// 預設 2700K,暖白光。
const int minColorTemperature = 2700;

/// 色溫最高值
///
/// 預設 6500K,冷白光。
const int maxColorTemperature = 6500;

/// 色溫調整間隔
///
/// 預設 100K,每次調整的色溫增量。
const int colorTemperatureStep = 100;

// ============================================
// 儲存 Key
// ============================================

/// 主題模式儲存 Key
///
/// 用於儲存使用者選擇的主題模式 (淺色/深色/系統)。
const String themeModeKey = 'theme_mode';

/// 語言設定儲存 Key
///
/// 用於儲存使用者選擇的語言。
const String languageKey = 'language';

/// 用戶 Token 儲存 Key
///
/// 用於儲存 JWT 或其他認證 Token。
const String tokenKey = 'user_token';

/// 使用者資料儲存 Key
///
/// 用於儲存使用者個人資料的 JSON。
const String userDataKey = 'user_data';

/// 首次啟動標記 Key
///
/// 用於判斷是否為首次啟動應用。
const String firstLaunchKey = 'first_launch';

/// 通知設定儲存 Key
///
/// 用於儲存是否啟用通知。
const String notificationKey = 'notification_enabled';

// ============================================
// 日期時間格式
// ============================================

/// 標準日期格式
///
/// 格式: yyyy-MM-dd (例: 2024-01-15)
const String dateFormat = 'yyyy-MM-dd';

/// 標準時間格式
///
/// 格式: HH:mm:ss (例: 14:30:45)
const String timeFormat = 'HH:mm:ss';

/// 標準日期時間格式
///
/// 格式: yyyy-MM-dd HH:mm:ss (例: 2024-01-15 14:30:45)
const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';

/// 短日期時間格式
///
/// 格式: MM/dd HH:mm (例: 01/15 14:30)
const String shortDateTimeFormat = 'MM/dd HH:mm';

/// 友善時間格式
///
/// 格式: a h:mm (例: 上午 9:30)
const String friendlyTimeFormat = 'a h:mm';

// ============================================
// 錯誤訊息
// ============================================

/// 網路錯誤訊息
///
/// 當網路連線失敗時顯示。
const String networkErrorMessage = '網路連線錯誤,請檢查網路設定';

/// 超時錯誤訊息
///
/// 當請求超過 [apiTimeout] 時顯示。
const String timeoutErrorMessage = '請求超時,請稍後再試';

/// 伺服器錯誤訊息
///
/// 當伺服器回傳 5xx 錯誤時顯示。
const String serverErrorMessage = '伺服器錯誤,請稍後再試';

/// 未知錯誤訊息
///
/// 當發生無法分類的錯誤時顯示。
const String unknownErrorMessage = '發生未知錯誤,請稍後再試';

/// 無資料訊息
///
/// 當查詢結果為空時顯示。
const String noDataMessage = '目前無資料';

/// 載入中訊息
///
/// 當資料載入中時顯示。
const String loadingMessage = '載入中...';

// ============================================
// 功能開關
// ============================================

/// 是否啟用日誌
///
/// 設為 `true` 時會記錄詳細的應用日誌。
const bool enableLogging = true;

/// 是否啟用除錯模式
///
/// 設為 `true` 時會顯示除錯資訊。
const bool enableDebugMode = false;

/// 是否啟用效能監控
///
/// 設為 `true` 時會收集效能指標。
const bool enablePerformanceMonitoring = true;

/// 是否啟用錯誤回報
///
/// 設為 `true` 時會自動回報錯誤到監控系統。
const bool enableErrorReporting = true;

/// 是否啟用快取
///
/// 設為 `true` 時會啟用本地快取功能。
const bool enableCache = true;

/// 是否啟用離線模式
///
/// 設為 `true` 時允許應用在離線狀態下運行。
const bool enableOfflineMode = true;
