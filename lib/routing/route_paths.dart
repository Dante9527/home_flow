/// 路由路徑常數
///
/// 定義應用程式所有路由的路徑常數,集中管理路由配置
library;

/// 路由路徑常數類別
///
/// 使用 `abstract final class` 防止實例化和繼承,
/// 所有路徑皆為編譯時期常數。
///
/// 範例:
/// ```dart
/// context.go(RoutePaths.home);
/// context.push(RoutePaths.deviceControl.withId('device-001'));
/// ```
abstract final class RoutePaths {
  // ============================================
  // 啟動相關路由
  // ============================================

  /// 啟動畫面
  ///
  /// 應用程式啟動時顯示,負責初始化 async 服務並導航到適當頁面。
  static const String splash = '/splash';

  // ============================================
  // 認證相關路由
  // ============================================

  /// 登入頁面
  static const String login = '/login';

  // ============================================
  // 主要功能路由
  // ============================================

  /// 首頁
  static const String home = '/';

  /// 設備控制頁面
  ///
  /// 需要設備 ID 參數,使用 [deviceControlWithId] 取得完整路徑。
  static const String deviceControl = '/device/:id';

  /// 設備設定頁面
  ///
  /// 需要設備 ID 參數,使用 [deviceSettingsWithId] 取得完整路徑。
  static const String deviceSettings = '/device/:id/settings';

  /// 房間詳情頁面
  ///
  /// 需要房間 ID 參數,使用 [roomDetailWithId] 取得完整路徑。
  static const String roomDetail = '/room/:id';

  /// 設定頁面
  static const String settings = '/settings';

  // ============================================
  // 場景相關路由
  // ============================================

  /// 場景列表頁面
  static const String scenes = '/scenes';

  /// 場景詳情頁面
  ///
  /// 需要場景 ID 參數,使用 [sceneDetailWithId] 取得完整路徑。
  static const String sceneDetail = '/scene/:id';

  /// 場景建立頁面
  static const String sceneCreate = '/scene/create';

  /// 場景編輯頁面
  ///
  /// 需要場景 ID 參數,使用 [sceneEditWithId] 取得完整路徑。
  static const String sceneEdit = '/scene/edit/:id';

  // ============================================
  // 自動化相關路由
  // ============================================

  /// 自動化列表頁面
  static const String automations = '/automations';

  /// 自動化詳情頁面
  ///
  /// 需要自動化 ID 參數,使用 [automationDetailWithId] 取得完整路徑。
  static const String automationDetail = '/automation/:id';

  /// 自動化建立頁面
  static const String automationCreate = '/automation/create';

  /// 自動化編輯頁面
  ///
  /// 需要自動化 ID 參數,使用 [automationEditWithId] 取得完整路徑。
  static const String automationEdit = '/automation/edit/:id';

  // ============================================
  // 資料分析路由
  // ============================================

  /// 資料分析頁面
  static const String analytics = '/analytics';

  // ============================================
  // 路由參數名稱
  // ============================================

  /// 設備 ID 參數名稱
  static const String deviceIdParam = 'id';

  /// 房間 ID 參數名稱
  static const String roomIdParam = 'id';

  /// 場景 ID 參數名稱
  static const String sceneIdParam = 'id';

  /// 自動化 ID 參數名稱
  static const String automationIdParam = 'id';

  // ============================================
  // 路徑建構輔助方法
  // ============================================

  /// 取得設備控制頁面的完整路徑
  ///
  /// 參數:
  /// - [deviceId] 設備 ID
  ///
  /// 返回包含設備 ID 的完整路徑。
  ///
  /// 範例:
  /// ```dart
  /// final path = RoutePaths.deviceControlWithId('light-001');
  /// // '/device/light-001'
  /// ```
  static String deviceControlWithId(String deviceId) => '/device/$deviceId';

  /// 取得設備設定頁面的完整路徑
  ///
  /// 參數:
  /// - [deviceId] 設備 ID
  ///
  /// 返回包含設備 ID 的完整路徑。
  ///
  /// 範例:
  /// ```dart
  /// final path = RoutePaths.deviceSettingsWithId('light-001');
  /// // '/device/light-001/settings'
  /// ```
  static String deviceSettingsWithId(String deviceId) =>
      '/device/$deviceId/settings';

  /// 取得房間詳情頁面的完整路徑
  ///
  /// 參數:
  /// - [roomId] 房間 ID
  ///
  /// 返回包含房間 ID 的完整路徑。
  ///
  /// 範例:
  /// ```dart
  /// final path = RoutePaths.roomDetailWithId('living-room');
  /// // '/room/living-room'
  /// ```
  static String roomDetailWithId(String roomId) => '/room/$roomId';

  /// 取得場景詳情頁面的完整路徑
  ///
  /// 參數:
  /// - [sceneId] 場景 ID
  ///
  /// 返回包含場景 ID 的完整路徑。
  ///
  /// 範例:
  /// ```dart
  /// final path = RoutePaths.sceneDetailWithId('morning-mode');
  /// // '/scene/morning-mode'
  /// ```
  static String sceneDetailWithId(String sceneId) => '/scene/$sceneId';

  /// 取得場景編輯頁面的完整路徑
  ///
  /// 參數:
  /// - [sceneId] 場景 ID
  ///
  /// 返回包含場景 ID 的完整路徑。
  ///
  /// 範例:
  /// ```dart
  /// final path = RoutePaths.sceneEditWithId('morning-mode');
  /// // '/scene/edit/morning-mode'
  /// ```
  static String sceneEditWithId(String sceneId) => '/scene/edit/$sceneId';

  /// 取得自動化詳情頁面的完整路徑
  ///
  /// 參數:
  /// - [automationId] 自動化 ID
  ///
  /// 返回包含自動化 ID 的完整路徑。
  ///
  /// 範例:
  /// ```dart
  /// final path = RoutePaths.automationDetailWithId('auto-001');
  /// // '/automation/auto-001'
  /// ```
  static String automationDetailWithId(String automationId) =>
      '/automation/$automationId';

  /// 取得自動化編輯頁面的完整路徑
  ///
  /// 參數:
  /// - [automationId] 自動化 ID
  ///
  /// 返回包含自動化 ID 的完整路徑。
  ///
  /// 範例:
  /// ```dart
  /// final path = RoutePaths.automationEditWithId('auto-001');
  /// // '/automation/edit/auto-001'
  /// ```
  static String automationEditWithId(String automationId) =>
      '/automation/edit/$automationId';
}
