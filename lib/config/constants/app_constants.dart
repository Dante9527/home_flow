/// 應用程式通用常數配置
///
/// 定義所有應用中使用的常數,包含時間、快取、UI 等配置。
///
library;

// 注意: temperature_constants.dart 的導出已移至 constants.dart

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

/// 問候語更新間隔
///
/// 預設 1 分鐘,用於首頁問候語的定時更新。
const Duration greetingUpdateInterval = Duration(minutes: 1);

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
// 注意: 溫度相關常數已移至 temperature_constants.dart
// 注意: 光源常數（亮度、色溫）已移至 lighting_constants.dart
// 注意: 環境感測器閾值（CO2）已移至 sensor_thresholds.dart

// ============================================
// 電池電量閾值
// ============================================

/// 電池滿電狀態 (%)
///
/// 100% 表示電池完全充滿。
const int batteryLevelFull = 100;

/// 電池高電量閾值 (%)
///
/// 高於此值顯示綠色。
const int batteryLevelHigh = 50;

/// 電池低電量閾值 (%)
///
/// 低於此值顯示紅色警告。
const int batteryLevelLow = 20;

// 注意: 快速溫度預設已移至 temperature_constants.dart

// ============================================
// 場景相關常數
// ============================================

/// 場景動作預設延遲 (毫秒)
///
/// 預設為 0，表示動作之間無延遲。
const int defaultSceneActionDelayMs = 0;

// ============================================
// 相機相關常數
// ============================================

/// 相機預設儲存空間 (GB)
///
/// 用於顯示假資料時的預設儲存空間大小。
const int defaultCameraStorageGB = 64;

// ============================================
// 感測器相關常數
// ============================================

/// 歷史資料點數
///
/// 預設 24 點，用於 24 小時趨勢圖表。
const int historicalDataPointCount = 24;

/// 感測器隨機波動係數
///
/// 用於生成假資料時的隨機波動範圍。
const double sensorRandomFactor = 0.5;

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

// ============================================
// 自動化 UI 相關常數
// ============================================

/// 自動化詳情頁 Header 漸層透明度
///
/// 預設 0.7,控制背景漸層的透明度層級。
const double automationHeaderGradientOpacity = 0.7;

// ============================================
// 自動化業務邏輯常數
// ============================================

/// 星期名稱數組
///
/// 索引 1-7 對應週一到週日,索引 0 為空字串。
/// 符合 [DateTime.weekday] 的標準定義。
const List<String> weekdayNames = ['', '一', '二', '三', '四', '五', '六', '日'];

/// 工作日索引列表
///
/// 週一到週五,用於判斷是否為工作日。
const List<int> workdayIndexes = [1, 2, 3, 4, 5];

/// 週末索引列表
///
/// 週六和週日,用於判斷是否為週末。
const List<int> weekendIndexes = [6, 7];

/// 全週索引列表
///
/// 週一到週日的完整週期。
const List<int> fullWeekIndexes = [1, 2, 3, 4, 5, 6, 7];

/// 預設觸發器運算子
///
/// 預設 '>',用於感測器閾值比較。
const String defaultTriggerOperator = '>';

/// 預設感測器閾值
///
/// 預設 '0',用於感測器觸發器的初始值。
const String defaultSensorThreshold = '0';

// 注意: 亮度預設值已移至 lighting_constants.dart

// ============================================
// 場景動作延遲常數
// ============================================

/// 場景動作最大延遲時間（毫秒）
///
/// 預設 60000ms (60 秒)，限制單一動作的最大延遲。
const int maxSceneActionDelayMs = 60000;

// ============================================
// 時間相關常數 (擴充)
// ============================================

/// 快取清理天數
///
/// 預設 90 天，超過此時間的資料將被清理。
const int cacheCleanupDays = 90;

/// 每日小時數
///
/// 用於時間計算的常數。
const int hoursPerDay = 24;
