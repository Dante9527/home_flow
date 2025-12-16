// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'HomeFlow';

  @override
  String get ok => '確定';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get edit => '編輯';

  @override
  String get add => '新增';

  @override
  String get close => '關閉';

  @override
  String get retry => '重試';

  @override
  String get loading => '載入中...';

  @override
  String get error => '錯誤';

  @override
  String get success => '成功';

  @override
  String get warning => '警告';

  @override
  String get info => '資訊';

  @override
  String get noData => '沒有資料';

  @override
  String get noInternet => '無網際網路連線';

  @override
  String get tryAgain => '重新嘗試';

  @override
  String get confirm => '確認';

  @override
  String get backToHome => '返回首頁';

  @override
  String get settingsMenu => '設定';

  @override
  String get navHome => '首頁';

  @override
  String get navScenes => '場景';

  @override
  String get navAutomations => '自動化';

  @override
  String get navAnalytics => '分析';

  @override
  String get navSettings => '設定';

  @override
  String get homeTitle => '首頁';

  @override
  String get homeWelcomeMorning => '早安';

  @override
  String get homeWelcomeAfternoon => '午安';

  @override
  String get homeWelcomeEvening => '晚安';

  @override
  String get homeWelcomeMessage => '歡迎使用智慧家居控制中心';

  @override
  String homeDeviceCount(int count) {
    return '$count 個設備';
  }

  @override
  String get homeActiveDevices => '啟用的設備';

  @override
  String get homeOfflineDevices => '離線設備';

  @override
  String get homeOnlineDevices => '線上設備';

  @override
  String get homeQuickControl => '快速控制';

  @override
  String get homeRoomSummary => '房間總覽';

  @override
  String get homeDeviceSummary => '設備摘要';

  @override
  String get homeRecentActivity => '最近活動';

  @override
  String get homeNoActivity => '沒有最近的活動';

  @override
  String get homeLoadingError => '載入首頁失敗';

  @override
  String get homeFetching => '正在獲取資料...';

  @override
  String get homeRefresh => '重新整理';

  @override
  String homeLastUpdated(String time) {
    return '最後更新於 $time';
  }

  @override
  String get deviceTitle => '設備';

  @override
  String get deviceBrightness => '亮度';

  @override
  String get deviceTemperature => '溫度';

  @override
  String get deviceMode => '模式';

  @override
  String get devicePower => '電源';

  @override
  String get deviceStatus => '狀態';

  @override
  String get deviceOnline => '在線';

  @override
  String get deviceOffline => '離線';

  @override
  String get deviceError => '錯誤';

  @override
  String get deviceOn => '開啟';

  @override
  String get deviceOff => '關閉';

  @override
  String get deviceControl => '設備控制';

  @override
  String get deviceSettings => '設定';

  @override
  String get deviceInfo => '資訊';

  @override
  String get deviceType => '設備類型';

  @override
  String get deviceName => '設備名稱';

  @override
  String get deviceRoom => '房間';

  @override
  String deviceLastSeen(String time) {
    return '最後見到於 $time';
  }

  @override
  String get deviceBattery => '電池';

  @override
  String get deviceSignal => '信號強度';

  @override
  String get deviceToggle => '切換';

  @override
  String get deviceToggleFailed => '切換設備失敗';

  @override
  String get deviceToggleSuccess => '設備已切換';

  @override
  String get deviceUpdateFailed => '更新失敗';

  @override
  String get deviceUpdateSuccess => '更新成功';

  @override
  String get deviceConnecting => '正在連接...';

  @override
  String get deviceDisconnecting => '正在斷開...';

  @override
  String get deviceWarning => '警告';

  @override
  String get deviceDelete => '刪除設備';

  @override
  String get deviceDeleteConfirm => '確定要刪除此設備嗎？';

  @override
  String get deviceRetryConnection => '重新連接';

  @override
  String get deviceNotFound => '找不到設備';

  @override
  String get deviceBatteryLow => '電池電量低';

  @override
  String get deviceTypeLightBulb => '燈泡';

  @override
  String get deviceTypeThermostat => '溫控器';

  @override
  String get deviceTypeSensor => '感測器';

  @override
  String get deviceTypeCamera => '攝影機';

  @override
  String get deviceTypePlug => '智慧插座';

  @override
  String get lightBrightness => '亮度';

  @override
  String get lightColor => '顏色';

  @override
  String get lightColorTemperature => '色溫';

  @override
  String get lightWarm => '溫暖';

  @override
  String get lightCold => '冷色';

  @override
  String get lightScene => '場景';

  @override
  String get lightOn => '開啟';

  @override
  String get lightOff => '關閉';

  @override
  String get lightToggle => '切換';

  @override
  String get lightRgbMode => 'RGB 模式';

  @override
  String get thermostatTemperature => '溫度';

  @override
  String get thermostatTargetTemperature => '目標溫度';

  @override
  String get thermostatMode => '模式';

  @override
  String get thermostatModeHeat => '加熱';

  @override
  String get thermostatModeCool => '冷卻';

  @override
  String get thermostatModeAuto => '自動';

  @override
  String get thermostatModeOff => '關閉';

  @override
  String get thermostatFanMode => '風扇模式';

  @override
  String get thermostatFanAuto => '自動';

  @override
  String get thermostatFanLow => '低速';

  @override
  String get thermostatFanMedium => '中速';

  @override
  String get thermostatFanHigh => '高速';

  @override
  String get thermostatSchedule => '排程';

  @override
  String get roomTitle => '房間';

  @override
  String get roomDetail => '房間詳情';

  @override
  String get roomDevices => '設備';

  @override
  String get roomAdd => '新增房間';

  @override
  String get roomEdit => '編輯房間';

  @override
  String get roomDelete => '刪除房間';

  @override
  String get roomDeleteConfirm => '確定要刪除此房間嗎？';

  @override
  String get roomName => '房間名稱';

  @override
  String get roomDescription => '描述';

  @override
  String get roomEmpty => '沒有設備';

  @override
  String get roomLoadingError => '載入房間失敗';

  @override
  String get roomSaveError => '儲存房間失敗';

  @override
  String get roomDeleteError => '刪除房間失敗';

  @override
  String get roomNameRequired => '房間名稱為必填項';

  @override
  String get roomCreated => '房間已建立';

  @override
  String get sceneTitle => '場景';

  @override
  String get sceneDetail => '場景詳情';

  @override
  String get sceneCreate => '建立場景';

  @override
  String get sceneEdit => '編輯場景';

  @override
  String get sceneDelete => '刪除場景';

  @override
  String get sceneDeleteConfirm => '確定要刪除此場景嗎？';

  @override
  String get sceneName => '場景名稱';

  @override
  String get sceneDescription => '描述';

  @override
  String get sceneActions => '動作';

  @override
  String sceneActionsCount(int count) {
    return '$count 個動作';
  }

  @override
  String get sceneExecute => '執行場景';

  @override
  String get sceneExecuting => '正在執行...';

  @override
  String get sceneExecuted => '場景已執行';

  @override
  String get sceneExecuteFailed => '執行失敗';

  @override
  String get sceneAddAction => '新增動作';

  @override
  String get sceneEditAction => '編輯動作';

  @override
  String get sceneRemoveAction => '移除動作';

  @override
  String get sceneActionDevice => '設備';

  @override
  String get sceneActionCommand => '指令';

  @override
  String get sceneActionDelay => '延遲 (毫秒)';

  @override
  String get sceneEmpty => '沒有場景';

  @override
  String get sceneLoadingError => '載入場景失敗';

  @override
  String get sceneSaveError => '儲存場景失敗';

  @override
  String get sceneNameRequired => '場景名稱為必填項';

  @override
  String get sceneCreated => '場景已建立';

  @override
  String get automationTitle => '自動化';

  @override
  String get automationDetail => '自動化詳情';

  @override
  String get automationCreate => '建立自動化';

  @override
  String get automationEdit => '編輯自動化';

  @override
  String get automationDelete => '刪除自動化';

  @override
  String get automationDeleteConfirm => '確定要刪除此自動化嗎？';

  @override
  String get automationName => '名稱';

  @override
  String get automationDescription => '描述';

  @override
  String get automationEnabled => '啟用';

  @override
  String get automationDisabled => '停用';

  @override
  String get automationEnable => '啟用';

  @override
  String get automationDisable => '停用';

  @override
  String get automationTrigger => '觸發條件';

  @override
  String get automationCondition => '條件';

  @override
  String get automationAction => '動作';

  @override
  String get automationTime => '時間';

  @override
  String get automationSchedule => '排程';

  @override
  String get automationWeekday => '工作日';

  @override
  String get automationSensor => '感測器';

  @override
  String get automationSensorThreshold => '閾值';

  @override
  String get automationAddTrigger => '新增觸發';

  @override
  String get automationAddCondition => '新增條件';

  @override
  String get automationAddAction => '新增動作';

  @override
  String get automationEmpty => '沒有自動化';

  @override
  String get automationLoadingError => '載入自動化失敗';

  @override
  String get automationSaveError => '儲存自動化失敗';

  @override
  String get automationNameRequired => '自動化名稱為必填項';

  @override
  String get automationCreated => '自動化已建立';

  @override
  String automationNextRun(String time) {
    return '下次執行於 $time';
  }

  @override
  String get analyticsTitle => '分析';

  @override
  String get analyticsOverview => '概覽';

  @override
  String get analyticsEnergy => '能源使用';

  @override
  String get analyticsEnergyUsage => '用電量';

  @override
  String get analyticsEnergyTrend => '趨勢';

  @override
  String get analyticsDeviceUsage => '設備使用';

  @override
  String get analyticsDeviceUsageHours => '使用時長';

  @override
  String get analyticsTodayUsage => '今日用電';

  @override
  String get analyticsWeeklyUsage => '本週用電';

  @override
  String get analyticsMonthlyUsage => '本月用電';

  @override
  String get analyticsTimeRange => '時間範圍';

  @override
  String get analyticsSelectDate => '選擇日期';

  @override
  String get analyticsSelectRange => '選擇範圍';

  @override
  String get analyticsNoData => '沒有資料';

  @override
  String get analyticsLoadingError => '載入分析資料失敗';

  @override
  String get analyticsExport => '匯出';

  @override
  String get analyticsChart => '圖表';

  @override
  String get analyticsList => '清單';

  @override
  String get analyticsCost => '成本';

  @override
  String get analyticsSavings => '節省';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAccount => '帳號';

  @override
  String get settingsAppearance => '外觀';

  @override
  String get settingsProfile => '帳號信息';

  @override
  String get settingsProfileDescription => '查看您的帳號詳情';

  @override
  String get settingsEmail => 'Email';

  @override
  String get settingsPassword => '密碼';

  @override
  String get settingsChangePassword => '修改密碼';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsNotificationEnabled => '啟用通知';

  @override
  String get settingsNotificationDescription => '接收來自 HomeFlow 的通知';

  @override
  String get settingsNotificationDeviceStatus => '設備狀態變化';

  @override
  String get settingsNotificationDeviceAlerts => '設備警報';

  @override
  String get settingsNotificationAutomationTriggered => '自動化已觸發';

  @override
  String get settingsNotificationAutomationAlerts => '自動化警報';

  @override
  String get settingsNotificationSceneExecuted => '場景已執行';

  @override
  String get settingsNotificationEnergyAlerts => '能源警報';

  @override
  String get settingsTheme => '主題';

  @override
  String get settingsThemeLight => '淺色模式';

  @override
  String get settingsDark => '深色模式';

  @override
  String get settingsAutoTheme => '跟隨系統';

  @override
  String get settingsAutoThemeDescription => '根據系統設定自動切換';

  @override
  String get settingsThemeLightDescription => '始終使用淺色主題';

  @override
  String get settingsThemeDarkDescription => '始終使用深色主題';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLanguageSystemDefault => '系統預設';

  @override
  String get settingsLanguageZhTW => '繁體中文';

  @override
  String get settingsLanguageEnUS => 'English';

  @override
  String get settingsAbout => '關於 HomeFlow';

  @override
  String get settingsAboutFeatures => '功能特色:';

  @override
  String get settingsAppVersion => '應用程式版本';

  @override
  String get settingsLogout => '登出';

  @override
  String get settingsLogoutConfirm => '確定要登出嗎？';

  @override
  String get settingsFeedback => '意見反饋';

  @override
  String get settingsPrivacy => '隱私政策';

  @override
  String get settingsTerms => '使用條款';

  @override
  String get settingsClearCache => '清除快取';

  @override
  String get settingsClearCacheConfirm => '確定要清除所有快取嗎？';

  @override
  String get settingsCacheCleared => '快取已清除';

  @override
  String get errorNetwork => '網路錯誤，請檢查您的網際網路連線';

  @override
  String get errorTimeout => '要求逾時，請重新嘗試';

  @override
  String get errorUnauthorized => '未經授權，請重新登入';

  @override
  String get errorForbidden => '沒有存取權限';

  @override
  String get errorNotFound => '找不到要求的資源';

  @override
  String get errorServerError => '伺服器錯誤，請稍後再試';

  @override
  String get errorUnknown => '發生未知錯誤';

  @override
  String get errorValidation => '驗證失敗';

  @override
  String get errorEmailInvalid => '電子郵件格式無效';

  @override
  String get errorPasswordTooShort => '密碼太短 (至少 8 個字元)';

  @override
  String get errorPasswordMismatch => '密碼不匹配';

  @override
  String get errorFieldRequired => '此欄位為必填項';

  @override
  String get errorDeviceNotFound => '找不到設備';

  @override
  String get errorRoomNotFound => '找不到房間';

  @override
  String get errorSceneNotFound => '找不到場景';

  @override
  String get errorAutomationNotFound => '找不到自動化';

  @override
  String get errorDuplicateName => '名稱已存在';

  @override
  String get errorOffline => '設備離線';

  @override
  String get errorConnectionLost => '連線已中斷';

  @override
  String get errorRetrying => '正在重新連接...';

  @override
  String get errorDataNotFound => '找不到資料';

  @override
  String get errorPermissionDenied => '權限被拒絕';

  @override
  String get errorSomethingWentWrong => '出現問題，請稍後再試';

  @override
  String get errorTryAgain => '請重新嘗試';

  @override
  String get authLogin => '登入';

  @override
  String get authRegister => '註冊';

  @override
  String get authLogout => '登出';

  @override
  String get authUsername => '使用者名稱';

  @override
  String get authEmail => '電子郵件';

  @override
  String get authPassword => '密碼';

  @override
  String get authPasswordConfirm => '確認密碼';

  @override
  String get authForgotPassword => '忘記密碼？';

  @override
  String get authRememberMe => '記住我';

  @override
  String get authLoginFailed => '登入失敗';

  @override
  String get authRegisterFailed => '註冊失敗';

  @override
  String get authLoggingIn => '正在登入...';

  @override
  String get authAlreadyHaveAccount => '已有帳號';

  @override
  String get authNoAccount => '沒有帳號';

  @override
  String get authCreateOne => '建立帳號';

  @override
  String get dateToday => '今天';

  @override
  String get dateYesterday => '昨天';

  @override
  String get dateTomorrow => '明天';

  @override
  String get dateJustNow => '剛剛';

  @override
  String dateMinutesAgo(int minutes) {
    return '$minutes 分鐘前';
  }

  @override
  String dateHoursAgo(int hours) {
    return '$hours 小時前';
  }

  @override
  String dateDaysAgo(int days) {
    return '$days 天前';
  }

  @override
  String dateMonthsAgo(int months) {
    return '$months 個月前';
  }

  @override
  String dateYearsAgo(int years) {
    return '$years 年前';
  }

  @override
  String get settingsAboutTitle => '关于';

  @override
  String get settingsAboutDescription => 'HomeFlow 是智能家居控制应用程序，用于管理智能设备。';

  @override
  String get settingsAboutFeatureDeviceControl => '设备控制与监控';

  @override
  String get settingsAboutFeatureSceneAutomation => '场景自动化';

  @override
  String get settingsAboutFeatureEnergyAnalytics => '能源使用分析';

  @override
  String get settingsAboutFeatureRealTimeNotifications => '实时通知';

  @override
  String get settingsTermsTitle => '服务条款';

  @override
  String get settingsTermsServiceDescription => '服务说明';

  @override
  String get settingsTermsServiceDescriptionContent =>
      'HomeFlow 提供智能家居设备控制与管理服务。';

  @override
  String get settingsTermsUsageTerms => '使用条款';

  @override
  String get settingsTermsUsageTermsContent => '用户必须遵守相关法律，不得将本服务用于非法目的。';

  @override
  String get settingsTermsDisclaimer => '免责声明';

  @override
  String get settingsTermsDisclaimerContent => '本服务按「现状」提供，不提供任何明示或暗示的保证。';

  @override
  String get settingsTermsModifications => '条款修改';

  @override
  String get settingsTermsModificationsContent => '我们保留随时修改这些条款的权利。';

  @override
  String get settingsPrivacyTitle => '隐私政策';

  @override
  String get settingsPrivacyDataCollection => '数据收集';

  @override
  String get settingsPrivacyDataCollectionContent => '我们仅收集提供服务所需的数据。';

  @override
  String get settingsPrivacyDataUsage => '数据使用';

  @override
  String get settingsPrivacyDataUsageContent => '您的数据不会被出售或分享给第三方。';

  @override
  String get settingsPrivacyDataSecurity => '数据安全';

  @override
  String get settingsPrivacyDataSecurityContent => '我们使用业界标准的安全措施保护您的数据。';

  @override
  String get settingsPrivacyUserRights => '用户权利';

  @override
  String get settingsPrivacyUserRightsContent => '您有权要求访问、更正或删除您的个人数据。';

  @override
  String get settingsAccountType => '账号类型';

  @override
  String get settingsAccountTypeStandard => '标准用户';

  @override
  String get settingsRegistrationDate => '注册日期';

  @override
  String settingsLanguageErrorLoading(String error) {
    return '加载语言设置失败: $error';
  }

  @override
  String get sceneListTitle => '场景列表';

  @override
  String get sceneEmptyTitle => '没有场景';

  @override
  String get sceneEmptyDescription => '创建场景来自动执行一系列动作';

  @override
  String get sceneBasicInfo => '基本信息';

  @override
  String get sceneNameHint => '例如: 早安模式';

  @override
  String get sceneDescriptionHint => '场景的简短描述';

  @override
  String get sceneAtLeastOneActionRequired => '请至少添加一个动作';

  @override
  String get sceneUpdated => '场景已更新';

  @override
  String sceneSaveFailed(String error) {
    return '保存失败: $error';
  }

  @override
  String get sceneCommandToggle => '切换开关';

  @override
  String sceneCommandSetLevel(int level) {
    return '设置亮度: $level%';
  }

  @override
  String sceneCommandSetMode(String mode) {
    return '设置模式: $mode';
  }

  @override
  String get sceneExecuteSuccess => '场景执行成功';

  @override
  String get sceneDeleteSuccess => '场景已删除';

  @override
  String get sceneDeleteFailed => '删除失败';

  @override
  String get sceneNotFound => '场景不存在';

  @override
  String get automationEnableAfterSave => '保存后立即启用此自动化';

  @override
  String get automationAtLeastOneTrigger => '请至少添加一个触发器';

  @override
  String get automationAtLeastOneAction => '请至少添加一个动作';

  @override
  String get automationUpdated => '自动化已更新';

  @override
  String automationSaveFailed(String error) {
    return '自动化保存失败: $error';
  }

  @override
  String get automationListTitle => '自动化列表';

  @override
  String get automationEmptyTitle => '没有自动化';

  @override
  String get automationEmptyDescription => '设置自动化规则让设备自动运作';

  @override
  String get automationToggleSuccess => '自动化状态已更新';

  @override
  String get deviceSettingsTitle => '设备设置';

  @override
  String get deviceNameUpdateFailed => '更新设备名称失败';

  @override
  String get deviceRoomUpdateFailed => '更新房间归属失败';

  @override
  String get deviceSettingsName => '设备名称';

  @override
  String get deviceSettingsNameHint => '输入设备名称';

  @override
  String get deviceSettingsRoom => '房间归属';

  @override
  String get deviceSettingsRoomUnassigned => '未分配';

  @override
  String get deviceSettingsInfo => '设备信息';

  @override
  String get deviceSettingsId => '设备 ID';

  @override
  String get deviceSettingsType => '设备类型';

  @override
  String get deviceSettingsStatus => '连接状态';

  @override
  String get deviceSettingsBattery => '电池电量';

  @override
  String get deviceSettingsLastSeen => '最后更新';

  @override
  String get deviceCameraRecording => '录像中';

  @override
  String get deviceCameraNotRecording => '未录像';

  @override
  String get deviceCameraSnapshot => '截图';

  @override
  String get deviceCameraFullscreen => '全屏';

  @override
  String get deviceSensorTemperature => '温度';

  @override
  String get deviceSensorHumidity => '湿度';

  @override
  String get deviceSensorMotion => '动作侦测';

  @override
  String get sensorDataTitle => '实时数据';

  @override
  String get sensorTemperature => '温度';

  @override
  String get sensorHumidity => '湿度';

  @override
  String get sensorPressure => '气压';

  @override
  String get sensorMotion => '动态';

  @override
  String get sensorDetected => '侦测到';

  @override
  String get sensorNone => '无';

  @override
  String get sensorLight => '光照';

  @override
  String get sensorCO2 => 'CO2';

  @override
  String get sensorNoData => '无传感器数据';

  @override
  String get sensorChartTitle => '24 小时趋势';

  @override
  String get thermostatCurrent => '当前';

  @override
  String get thermostatTarget => '目标温度';

  @override
  String get thermostatEco => '节能';

  @override
  String get thermostatComfort => '舒适';

  @override
  String get thermostatWarm => '温暖';

  @override
  String get plugOn => '开';

  @override
  String get plugOff => '关';

  @override
  String get plugCurrentPower => '当前功率';

  @override
  String get plugTotalEnergy => '累计用电';

  @override
  String get plugNoSchedule => '尚未设置排程';

  @override
  String get plugScheduleSet => '设置';

  @override
  String get plugNextSchedule => '下次排程';

  @override
  String get cameraLivePreview => '实时预览';

  @override
  String get cameraOffline => '摄像机离线';

  @override
  String get cameraPreviewDeveloping => '(预览功能开发中)';

  @override
  String get cameraCheckConnection => '请检查摄像机连接状态';

  @override
  String get cameraStartRecording => '开始录像';

  @override
  String get cameraStopRecording => '停止录像';

  @override
  String get cameraSnapshot => '截图';

  @override
  String get cameraFullscreen => '全屏';

  @override
  String get cameraInfo => '摄像机信息';

  @override
  String get cameraResolution => '分辨率';

  @override
  String get cameraNightVision => '夜视模式';

  @override
  String get cameraOn => '开启';

  @override
  String get cameraOff => '关闭';

  @override
  String get cameraMotionDetection => '移动侦测';

  @override
  String get cameraStorage => '存储空间';

  @override
  String get homeRoomsTitle => '房间';

  @override
  String get homeDeviceTotal => '总设备';

  @override
  String get homeDeviceOnline => '在线';

  @override
  String get homeDeviceActive => '启用中';

  @override
  String get homeDeviceShort => '设备';

  @override
  String get homeDeviceOnlineShort => '在线';

  @override
  String get homeDeviceActiveShort => '启用';

  @override
  String get greetingMorning => '早安';

  @override
  String get greetingNoon => '午安';

  @override
  String get greetingEvening => '晚安';

  @override
  String get analyticsRefresh => '刷新';

  @override
  String get dateRangeLast7Days => '过去 7 天';

  @override
  String get dateRangeLast30Days => '过去 30 天';

  @override
  String get dateRangeLast90Days => '过去 90 天';

  @override
  String get analyticsEnergyTrendTitle => '能源使用趋势';

  @override
  String get analyticsEnergyUnit => 'kWh';

  @override
  String get analyticsDeviceUsageTitle => '设备使用统计';

  @override
  String get analyticsDeviceUsageSubtitle => '使用次数';

  @override
  String get analyticsRoomActivityTitle => '房间活动统计';

  @override
  String get analyticsTotalEnergyUsage => '总耗电量';

  @override
  String get analyticsDailyAverageUsage => '日均用电';

  @override
  String get analyticsMostActiveDevice => '最活跃设备';

  @override
  String get analyticsMostActiveRoom => '最活跃房间';

  @override
  String get analyticsComparedToPreviousPeriod => ' 较上期';

  @override
  String get chartNoData => '无数据';

  @override
  String get roomDetailTitle => '房间详情';

  @override
  String roomDeviceCountPlural(int count) {
    return '$count 个设备';
  }

  @override
  String get roomActiveDevices => '启用中';

  @override
  String get roomOfflineDevices => '离线';

  @override
  String get roomTotalDevices => '总计';

  @override
  String get roomDeviceStatusOnline => '在线';

  @override
  String get roomDeviceStatusOffline => '离线';

  @override
  String get roomDeviceStatusError => '错误';

  @override
  String roomDeviceStatusBrightnessOn(int brightness) {
    return '开启 · $brightness%';
  }

  @override
  String get roomDeviceStatusOff => '关闭';

  @override
  String roomDeviceStatusTemperature(int temperature) {
    return '$temperature°C';
  }

  @override
  String get roomDeviceStatusRecording => '录像中';

  @override
  String get roomDeviceStatusStandby => '待机';

  @override
  String get roomDeviceStatusReading => '读取中...';

  @override
  String get roomEmptyTitle => '此房间尚无设备';

  @override
  String get roomEmptyDescription => '您可以从设置中将设备添加到此房间';

  @override
  String get appSubtitle => '智能家居控制中心';

  @override
  String get loginWelcomeBack => '欢迎回来';

  @override
  String get loginSubtitle => '请登录您的账号';

  @override
  String get loginEmailHint => '请输入您的 Email';

  @override
  String get loginPasswordHint => '请输入您的密码';

  @override
  String get loginPasswordLabel => '密码';

  @override
  String get loginEmailValidationRequired => '请输入 Email';

  @override
  String get loginEmailValidationInvalid => '请输入有效的 Email 格式';

  @override
  String get loginButton => '登录';

  @override
  String get loginPasswordValidationRequired => '请输入密码';

  @override
  String get loginPasswordValidationTooShort => '密码长度至少 8 个字符';

  @override
  String get authErrorInvalidEmail => '请输入有效的 Email';

  @override
  String get authErrorPasswordRequired => '请输入密码';

  @override
  String get authErrorInvalidCredentials => 'Email 或密码错误';

  @override
  String get authErrorLoginFailed => '登录失败,请稍后再试';

  @override
  String get splashInitializationFailed => '初始化失败';

  @override
  String get automationTriggerTypeTime => '時間觸發';

  @override
  String get automationTriggerTypeCron => 'Cron 觸發';

  @override
  String get automationTriggerTypeSensor => '感測器觸發';

  @override
  String get automationWeekdayEveryDay => '每天';

  @override
  String get automationWeekdayWorkdays => '工作日';

  @override
  String get automationWeekdayWeekend => '週末';

  @override
  String get automationWeekdayMonday => '週一';

  @override
  String get automationWeekdayTuesday => '週二';

  @override
  String get automationWeekdayWednesday => '週三';

  @override
  String get automationWeekdayThursday => '週四';

  @override
  String get automationWeekdayFriday => '週五';

  @override
  String get automationWeekdaySaturday => '週六';

  @override
  String get automationWeekdaySunday => '週日';

  @override
  String automationActionsCount(int count) {
    return '$count 個動作';
  }

  @override
  String automationConditionsCount(int count) {
    return '$count 個條件';
  }

  @override
  String automationTriggersCount(int count) {
    return '$count 個觸發器';
  }

  @override
  String get automationNoTrigger => '無觸發器';

  @override
  String automationDeleteConfirmMessage(String name) {
    return '確定要刪除「$name」嗎？此操作無法復原。';
  }

  @override
  String get automationCommandToggle => '切換開關';

  @override
  String automationCommandSetLevel(int level) {
    return '設定亮度: $level%';
  }

  @override
  String automationCommandSetMode(String mode) {
    return '設定模式: $mode';
  }

  @override
  String automationConditionExpectedValue(String value) {
    return '預期值: $value';
  }

  @override
  String get automationSensorTemperature => '溫度';

  @override
  String get automationSensorHumidity => '濕度';

  @override
  String get automationSensorLightLevel => '光線強度';

  @override
  String get automationSensorMotion => '動作偵測';

  @override
  String automationDelayMs(int ms) {
    return '${ms}ms';
  }

  @override
  String get triggerEditorTitle => '添加触发器';

  @override
  String get triggerEditorTitleEdit => '编辑触发器';

  @override
  String get triggerEditorTypeLabel => '触发器类型';

  @override
  String get triggerTypeTime => '时间触发';

  @override
  String get triggerTypeCron => 'Cron 表达式';

  @override
  String get triggerTypeSensor => '传感器阈值';

  @override
  String get triggerTimeLabel => '触发时间';

  @override
  String get triggerTimeSelectButton => '选择';

  @override
  String get triggerWeekdayLabel => '重复日期';

  @override
  String get triggerWeekdayHint => '若不选择则为每日触发';

  @override
  String get triggerWeekdayMon => '一';

  @override
  String get triggerWeekdayTue => '二';

  @override
  String get triggerWeekdayWed => '三';

  @override
  String get triggerWeekdayThu => '四';

  @override
  String get triggerWeekdayFri => '五';

  @override
  String get triggerWeekdaySat => '六';

  @override
  String get triggerWeekdaySun => '日';

  @override
  String get triggerQuickSelectWorkdays => '工作日';

  @override
  String get triggerQuickSelectWeekend => '周末';

  @override
  String get triggerQuickSelectEveryDay => '每日';

  @override
  String get triggerCronLabel => 'Cron 表达式';

  @override
  String get triggerCronHint => '*/30 * * * *';

  @override
  String get triggerCronHelp =>
      'Cron 格式: 分 时 日 月 星期\n示例:\n• */30 * * * * - 每 30 分钟\n• 0 9 * * 1-5 - 工作日 09:00\n• 0 0 * * * - 每天午夜';

  @override
  String get triggerSensorSelectLabel => '选择传感器';

  @override
  String get triggerSensorKeyLabel => '传感器属性';

  @override
  String get triggerSensorKeyHint => 'temperature, humidity';

  @override
  String get triggerSensorOperatorLabel => '比较运算符';

  @override
  String get triggerSensorOperatorGt => '大于 (>)';

  @override
  String get triggerSensorOperatorLt => '小于 (<)';

  @override
  String get triggerSensorOperatorGte => '大于等于 (>=)';

  @override
  String get triggerSensorOperatorLte => '小于等于 (<=)';

  @override
  String get triggerSensorOperatorEq => '等于 (==)';

  @override
  String get triggerSensorThresholdLabel => '阈值';

  @override
  String get triggerErrorCronRequired => '请输入 Cron 表达式';

  @override
  String get triggerErrorSensorKeyRequired => '请输入传感器属性';

  @override
  String get triggerErrorThresholdInvalid => '请输入有效的阈值';

  @override
  String get commonCancel => '取消';

  @override
  String get commonSave => '保存';

  @override
  String get commonAdd => '添加';

  @override
  String get automationBasicInfoSection => '基本信息';

  @override
  String get automationNameLabel => '自动化名称';

  @override
  String get automationNameHint => '例如: 早安模式';

  @override
  String get automationEnabledLabel => '启用';

  @override
  String get automationEnabledSubtitle => '保存后立即启用此自动化';

  @override
  String get automationTriggersSection => '触发器';

  @override
  String get automationAddTriggerButton => '添加触发器';

  @override
  String get automationNoTriggersTitle => '尚无触发器';

  @override
  String get automationEditTooltip => '编辑';

  @override
  String get automationDeleteTooltip => '删除';

  @override
  String get automationActionsSection => '动作';

  @override
  String get automationNoActionsTitle => '尚无动作';

  @override
  String get automationAddActionButton => '添加动作';

  @override
  String get automationDetailTitle => '自动化详情';

  @override
  String get automationDetailEditTooltip => '编辑自动化';

  @override
  String get automationDetailDeleteTooltip => '删除自动化';

  @override
  String get automationDetailTriggersHeader => '触发器';

  @override
  String get automationDetailConditionsHeader => '条件';

  @override
  String get automationDetailActionsHeader => '动作';

  @override
  String get automationDetailStatusEnabled => '已启用';

  @override
  String get automationDetailStatusDisabled => '已停用';

  @override
  String automationDetailConditionExpected(String value) {
    return '预期值: $value';
  }

  @override
  String automationCommandSetBrightness(int level) {
    return '设置亮度: $level%';
  }

  @override
  String get automationCommandDefaultValue => 'N/A';

  @override
  String get sensorLightLevel => '光线强度';

  @override
  String analytics_tooltip_deviceUsage(
    String deviceType,
    int count,
    double percentage,
  ) {
    return '$deviceType\n$count 次 ($percentage%)';
  }

  @override
  String analytics_tooltip_energyUsage(int month, int day, double usage) {
    return '$month/$day\n$usage kWh';
  }

  @override
  String analytics_energyFormat(double value) {
    return '$value kWh';
  }

  @override
  String analytics_percentageChange(String sign, double value) {
    return '$sign$value%';
  }

  @override
  String get analytics_deviceType_light => '灯光';

  @override
  String get analytics_deviceType_ac => '空调';

  @override
  String get analytics_deviceType_curtain => '窗帘';

  @override
  String get analytics_deviceType_socket => '插座';

  @override
  String get analytics_deviceType_sensor => '传感器';

  @override
  String get analytics_room_livingRoom => '客厅';

  @override
  String get analytics_room_bedroom => '卧室';

  @override
  String get analytics_room_kitchen => '厨房';

  @override
  String get analytics_room_bathroom => '浴室';

  @override
  String get analytics_room_study => '书房';

  @override
  String get analytics_dateFormat_monthDay => 'M/d';

  @override
  String get sceneBrightnessHint => '亮度值 (0-100)';

  @override
  String get unitMilliseconds => '毫秒';

  @override
  String get sceneActionDelayHint => '执行此动作后等待的时间';

  @override
  String get cameraRecIndicator => '录像';

  @override
  String get sceneSelectDevice => '选择设备';

  @override
  String get sceneCommandType => '指令类型';

  @override
  String get sceneCommandToggleShort => '切换';

  @override
  String get sceneModeHint => '例如: heat, cool, auto';

  @override
  String get sceneDeviceIdHint => '输入设备 ID';

  @override
  String get sceneDeviceIdRequired => '请输入设备 ID';

  @override
  String get unitMs => 'ms';

  @override
  String sceneDeleteConfirmMessage(String name) {
    return '确定要删除「$name」吗？此操作无法撤销。';
  }
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appName => 'HomeFlow';

  @override
  String get ok => '確定';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get edit => '編輯';

  @override
  String get add => '新增';

  @override
  String get close => '關閉';

  @override
  String get retry => '重試';

  @override
  String get loading => '載入中...';

  @override
  String get error => '錯誤';

  @override
  String get success => '成功';

  @override
  String get warning => '警告';

  @override
  String get info => '資訊';

  @override
  String get noData => '沒有資料';

  @override
  String get noInternet => '無網際網路連線';

  @override
  String get tryAgain => '重新嘗試';

  @override
  String get confirm => '確認';

  @override
  String get backToHome => '返回首頁';

  @override
  String get settingsMenu => '設定';

  @override
  String get navHome => '首頁';

  @override
  String get navScenes => '場景';

  @override
  String get navAutomations => '自動化';

  @override
  String get navAnalytics => '分析';

  @override
  String get navSettings => '設定';

  @override
  String get homeTitle => '首頁';

  @override
  String get homeWelcomeMorning => '早安';

  @override
  String get homeWelcomeAfternoon => '午安';

  @override
  String get homeWelcomeEvening => '晚安';

  @override
  String get homeWelcomeMessage => '歡迎使用智慧家居控制中心';

  @override
  String homeDeviceCount(int count) {
    return '$count 個設備';
  }

  @override
  String get homeActiveDevices => '啟用的設備';

  @override
  String get homeOfflineDevices => '離線設備';

  @override
  String get homeOnlineDevices => '線上設備';

  @override
  String get homeQuickControl => '快速控制';

  @override
  String get homeRoomSummary => '房間總覽';

  @override
  String get homeDeviceSummary => '設備摘要';

  @override
  String get homeRecentActivity => '最近活動';

  @override
  String get homeNoActivity => '沒有最近的活動';

  @override
  String get homeLoadingError => '載入首頁失敗';

  @override
  String get homeFetching => '正在獲取資料...';

  @override
  String get homeRefresh => '重新整理';

  @override
  String homeLastUpdated(String time) {
    return '最後更新於 $time';
  }

  @override
  String get deviceTitle => '設備';

  @override
  String get deviceBrightness => '亮度';

  @override
  String get deviceTemperature => '溫度';

  @override
  String get deviceMode => '模式';

  @override
  String get devicePower => '電源';

  @override
  String get deviceStatus => '狀態';

  @override
  String get deviceOnline => '在線';

  @override
  String get deviceOffline => '離線';

  @override
  String get deviceError => '錯誤';

  @override
  String get deviceOn => '開啟';

  @override
  String get deviceOff => '關閉';

  @override
  String get deviceControl => '設備控制';

  @override
  String get deviceSettings => '設定';

  @override
  String get deviceInfo => '資訊';

  @override
  String get deviceType => '設備類型';

  @override
  String get deviceName => '設備名稱';

  @override
  String get deviceRoom => '房間';

  @override
  String deviceLastSeen(String time) {
    return '最後見到於 $time';
  }

  @override
  String get deviceBattery => '電池';

  @override
  String get deviceSignal => '信號強度';

  @override
  String get deviceToggle => '切換';

  @override
  String get deviceToggleFailed => '切換設備失敗';

  @override
  String get deviceToggleSuccess => '設備已切換';

  @override
  String get deviceUpdateFailed => '更新失敗';

  @override
  String get deviceUpdateSuccess => '更新成功';

  @override
  String get deviceConnecting => '正在連接...';

  @override
  String get deviceDisconnecting => '正在斷開...';

  @override
  String get deviceWarning => '警告';

  @override
  String get deviceDelete => '刪除設備';

  @override
  String get deviceDeleteConfirm => '確定要刪除此設備嗎？';

  @override
  String get deviceRetryConnection => '重新連接';

  @override
  String get deviceNotFound => '找不到設備';

  @override
  String get deviceBatteryLow => '電池電量低';

  @override
  String get deviceTypeLightBulb => '燈泡';

  @override
  String get deviceTypeThermostat => '溫控器';

  @override
  String get deviceTypeSensor => '感測器';

  @override
  String get deviceTypeCamera => '攝影機';

  @override
  String get deviceTypePlug => '智慧插座';

  @override
  String get lightBrightness => '亮度';

  @override
  String get lightColor => '顏色';

  @override
  String get lightColorTemperature => '色溫';

  @override
  String get lightWarm => '溫暖';

  @override
  String get lightCold => '冷色';

  @override
  String get lightScene => '場景';

  @override
  String get lightOn => '開啟';

  @override
  String get lightOff => '關閉';

  @override
  String get lightToggle => '切換';

  @override
  String get lightRgbMode => 'RGB 模式';

  @override
  String get thermostatTemperature => '溫度';

  @override
  String get thermostatTargetTemperature => '目標溫度';

  @override
  String get thermostatMode => '模式';

  @override
  String get thermostatModeHeat => '加熱';

  @override
  String get thermostatModeCool => '冷卻';

  @override
  String get thermostatModeAuto => '自動';

  @override
  String get thermostatModeOff => '關閉';

  @override
  String get thermostatFanMode => '風扇模式';

  @override
  String get thermostatFanAuto => '自動';

  @override
  String get thermostatFanLow => '低速';

  @override
  String get thermostatFanMedium => '中速';

  @override
  String get thermostatFanHigh => '高速';

  @override
  String get thermostatSchedule => '排程';

  @override
  String get roomTitle => '房間';

  @override
  String get roomDetail => '房間詳情';

  @override
  String get roomDevices => '設備';

  @override
  String get roomAdd => '新增房間';

  @override
  String get roomEdit => '編輯房間';

  @override
  String get roomDelete => '刪除房間';

  @override
  String get roomDeleteConfirm => '確定要刪除此房間嗎？';

  @override
  String get roomName => '房間名稱';

  @override
  String get roomDescription => '描述';

  @override
  String get roomEmpty => '沒有設備';

  @override
  String get roomLoadingError => '載入房間失敗';

  @override
  String get roomSaveError => '儲存房間失敗';

  @override
  String get roomDeleteError => '刪除房間失敗';

  @override
  String get roomNameRequired => '房間名稱為必填項';

  @override
  String get roomCreated => '房間已建立';

  @override
  String get sceneTitle => '場景';

  @override
  String get sceneDetail => '場景詳情';

  @override
  String get sceneCreate => '建立場景';

  @override
  String get sceneEdit => '編輯場景';

  @override
  String get sceneDelete => '刪除場景';

  @override
  String get sceneDeleteConfirm => '確定要刪除此場景嗎？';

  @override
  String get sceneName => '場景名稱';

  @override
  String get sceneDescription => '描述';

  @override
  String get sceneActions => '動作';

  @override
  String sceneActionsCount(int count) {
    return '$count 個動作';
  }

  @override
  String get sceneExecute => '執行場景';

  @override
  String get sceneExecuting => '正在執行...';

  @override
  String get sceneExecuted => '場景已執行';

  @override
  String get sceneExecuteFailed => '執行失敗';

  @override
  String get sceneAddAction => '新增動作';

  @override
  String get sceneEditAction => '編輯動作';

  @override
  String get sceneRemoveAction => '移除動作';

  @override
  String get sceneActionDevice => '設備';

  @override
  String get sceneActionCommand => '指令';

  @override
  String get sceneActionDelay => '延遲 (毫秒)';

  @override
  String get sceneEmpty => '沒有場景';

  @override
  String get sceneLoadingError => '載入場景失敗';

  @override
  String get sceneSaveError => '儲存場景失敗';

  @override
  String get sceneNameRequired => '場景名稱為必填項';

  @override
  String get sceneCreated => '場景已建立';

  @override
  String get automationTitle => '自動化';

  @override
  String get automationDetail => '自動化詳情';

  @override
  String get automationCreate => '建立自動化';

  @override
  String get automationEdit => '編輯自動化';

  @override
  String get automationDelete => '刪除自動化';

  @override
  String get automationDeleteConfirm => '確定要刪除此自動化嗎？';

  @override
  String get automationName => '名稱';

  @override
  String get automationDescription => '描述';

  @override
  String get automationEnabled => '啟用';

  @override
  String get automationDisabled => '停用';

  @override
  String get automationEnable => '啟用';

  @override
  String get automationDisable => '停用';

  @override
  String get automationTrigger => '觸發條件';

  @override
  String get automationCondition => '條件';

  @override
  String get automationAction => '動作';

  @override
  String get automationTime => '時間';

  @override
  String get automationSchedule => '排程';

  @override
  String get automationWeekday => '工作日';

  @override
  String get automationSensor => '感測器';

  @override
  String get automationSensorThreshold => '閾值';

  @override
  String get automationAddTrigger => '新增觸發';

  @override
  String get automationAddCondition => '新增條件';

  @override
  String get automationAddAction => '新增動作';

  @override
  String get automationEmpty => '沒有自動化';

  @override
  String get automationLoadingError => '載入自動化失敗';

  @override
  String get automationSaveError => '儲存自動化失敗';

  @override
  String get automationNameRequired => '請輸入自動化名稱';

  @override
  String get automationCreated => '自動化已建立';

  @override
  String automationNextRun(String time) {
    return '下次執行於 $time';
  }

  @override
  String get analyticsTitle => '分析';

  @override
  String get analyticsOverview => '概覽';

  @override
  String get analyticsEnergy => '能源使用';

  @override
  String get analyticsEnergyUsage => '用電量';

  @override
  String get analyticsEnergyTrend => '趨勢';

  @override
  String get analyticsDeviceUsage => '設備使用';

  @override
  String get analyticsDeviceUsageHours => '使用時長';

  @override
  String get analyticsTodayUsage => '今日用電';

  @override
  String get analyticsWeeklyUsage => '本週用電';

  @override
  String get analyticsMonthlyUsage => '本月用電';

  @override
  String get analyticsTimeRange => '時間範圍';

  @override
  String get analyticsSelectDate => '選擇日期';

  @override
  String get analyticsSelectRange => '選擇範圍';

  @override
  String get analyticsNoData => '沒有資料';

  @override
  String get analyticsLoadingError => '載入分析資料失敗';

  @override
  String get analyticsExport => '匯出';

  @override
  String get analyticsChart => '圖表';

  @override
  String get analyticsList => '清單';

  @override
  String get analyticsCost => '成本';

  @override
  String get analyticsSavings => '節省';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAccount => '帳號';

  @override
  String get settingsAppearance => '外觀';

  @override
  String get settingsProfile => '帳號資訊';

  @override
  String get settingsProfileDescription => '查看您的帳號詳情';

  @override
  String get settingsEmail => 'Email';

  @override
  String get settingsPassword => '密碼';

  @override
  String get settingsChangePassword => '修改密碼';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsNotificationEnabled => '啟用通知';

  @override
  String get settingsNotificationDescription => '接收來自 HomeFlow 的通知';

  @override
  String get settingsNotificationDeviceStatus => '設備狀態變化';

  @override
  String get settingsNotificationDeviceAlerts => '設備警報';

  @override
  String get settingsNotificationAutomationTriggered => '自動化已觸發';

  @override
  String get settingsNotificationAutomationAlerts => '自動化警報';

  @override
  String get settingsNotificationSceneExecuted => '場景已執行';

  @override
  String get settingsNotificationEnergyAlerts => '能源警報';

  @override
  String get settingsTheme => '主題';

  @override
  String get settingsThemeLight => '淺色模式';

  @override
  String get settingsDark => '深色模式';

  @override
  String get settingsAutoTheme => '跟隨系統';

  @override
  String get settingsAutoThemeDescription => '自動根據系統設定切換';

  @override
  String get settingsThemeLightDescription => '始終使用淺色主題';

  @override
  String get settingsThemeDarkDescription => '始終使用深色主題';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLanguageSystemDefault => '系統預設';

  @override
  String get settingsLanguageZhTW => '繁體中文';

  @override
  String get settingsLanguageEnUS => 'English';

  @override
  String get settingsAbout => '關於 HomeFlow';

  @override
  String get settingsAboutFeatures => '功能特色:';

  @override
  String get settingsAppVersion => '應用程式版本';

  @override
  String get settingsLogout => '登出';

  @override
  String get settingsLogoutConfirm => '確定要登出嗎？';

  @override
  String get settingsFeedback => '意見反饋';

  @override
  String get settingsPrivacy => '隱私權政策';

  @override
  String get settingsTerms => '使用條款';

  @override
  String get settingsClearCache => '清除快取';

  @override
  String get settingsClearCacheConfirm => '確定要清除所有快取嗎？';

  @override
  String get settingsCacheCleared => '快取已清除';

  @override
  String get errorNetwork => '網路錯誤，請檢查您的網際網路連線';

  @override
  String get errorTimeout => '要求逾時，請重新嘗試';

  @override
  String get errorUnauthorized => '未經授權，請重新登入';

  @override
  String get errorForbidden => '沒有存取權限';

  @override
  String get errorNotFound => '找不到要求的資源';

  @override
  String get errorServerError => '伺服器錯誤，請稍後再試';

  @override
  String get errorUnknown => '發生未知錯誤';

  @override
  String get errorValidation => '驗證失敗';

  @override
  String get errorEmailInvalid => '電子郵件格式無效';

  @override
  String get errorPasswordTooShort => '密碼太短 (至少 8 個字元)';

  @override
  String get errorPasswordMismatch => '密碼不匹配';

  @override
  String get errorFieldRequired => '此欄位為必填項';

  @override
  String get errorDeviceNotFound => '找不到設備';

  @override
  String get errorRoomNotFound => '找不到房間';

  @override
  String get errorSceneNotFound => '找不到場景';

  @override
  String get errorAutomationNotFound => '找不到自動化';

  @override
  String get errorDuplicateName => '名稱已存在';

  @override
  String get errorOffline => '設備離線';

  @override
  String get errorConnectionLost => '連線已中斷';

  @override
  String get errorRetrying => '正在重新連接...';

  @override
  String get errorDataNotFound => '找不到資料';

  @override
  String get errorPermissionDenied => '權限被拒絕';

  @override
  String get errorSomethingWentWrong => '出現問題，請稍後再試';

  @override
  String get errorTryAgain => '請重新嘗試';

  @override
  String get authLogin => '登入';

  @override
  String get authRegister => '註冊';

  @override
  String get authLogout => '登出';

  @override
  String get authUsername => '使用者名稱';

  @override
  String get authEmail => '電子郵件';

  @override
  String get authPassword => '密碼';

  @override
  String get authPasswordConfirm => '確認密碼';

  @override
  String get authForgotPassword => '忘記密碼？';

  @override
  String get authRememberMe => '記住我';

  @override
  String get authLoginFailed => '登入失敗';

  @override
  String get authRegisterFailed => '註冊失敗';

  @override
  String get authLoggingIn => '正在登入...';

  @override
  String get authAlreadyHaveAccount => '已有帳號';

  @override
  String get authNoAccount => '沒有帳號';

  @override
  String get authCreateOne => '建立帳號';

  @override
  String get dateToday => '今天';

  @override
  String get dateYesterday => '昨天';

  @override
  String get dateTomorrow => '明天';

  @override
  String get dateJustNow => '剛剛';

  @override
  String dateMinutesAgo(int minutes) {
    return '$minutes 分鐘前';
  }

  @override
  String dateHoursAgo(int hours) {
    return '$hours 小時前';
  }

  @override
  String dateDaysAgo(int days) {
    return '$days 天前';
  }

  @override
  String dateMonthsAgo(int months) {
    return '$months 個月前';
  }

  @override
  String dateYearsAgo(int years) {
    return '$years 年前';
  }

  @override
  String get settingsAboutTitle => '關於';

  @override
  String get settingsAboutDescription => 'HomeFlow 是智慧家居控制應用程式，用於管理智慧設備。';

  @override
  String get settingsAboutFeatureDeviceControl => '設備控制與監控';

  @override
  String get settingsAboutFeatureSceneAutomation => '場景自動化';

  @override
  String get settingsAboutFeatureEnergyAnalytics => '能源使用分析';

  @override
  String get settingsAboutFeatureRealTimeNotifications => '即時通知';

  @override
  String get settingsTermsTitle => '服務條款';

  @override
  String get settingsTermsServiceDescription => '服務說明';

  @override
  String get settingsTermsServiceDescriptionContent =>
      'HomeFlow 提供智慧家居設備控制與管理服務。';

  @override
  String get settingsTermsUsageTerms => '使用條款';

  @override
  String get settingsTermsUsageTermsContent => '使用者必須遵守相關法律，不得將本服務用於非法目的。';

  @override
  String get settingsTermsDisclaimer => '免責聲明';

  @override
  String get settingsTermsDisclaimerContent => '本服務依「現況」提供，不提供任何明示或暗示的保證。';

  @override
  String get settingsTermsModifications => '條款修改';

  @override
  String get settingsTermsModificationsContent => '我們保留隨時修改這些條款的權利。';

  @override
  String get settingsPrivacyTitle => '隱私權政策';

  @override
  String get settingsPrivacyDataCollection => '資料收集';

  @override
  String get settingsPrivacyDataCollectionContent => '我們僅收集提供服務所需的資料。';

  @override
  String get settingsPrivacyDataUsage => '資料使用';

  @override
  String get settingsPrivacyDataUsageContent => '您的資料不會被出售或分享給第三方。';

  @override
  String get settingsPrivacyDataSecurity => '資料安全';

  @override
  String get settingsPrivacyDataSecurityContent => '我們使用業界標準的安全措施保護您的資料。';

  @override
  String get settingsPrivacyUserRights => '用戶權利';

  @override
  String get settingsPrivacyUserRightsContent => '您有權要求存取、更正或刪除您的個人資料。';

  @override
  String get settingsAccountType => '帳號類型';

  @override
  String get settingsAccountTypeStandard => '標準用戶';

  @override
  String get settingsRegistrationDate => '註冊日期';

  @override
  String settingsLanguageErrorLoading(String error) {
    return '載入語言設定失敗: $error';
  }

  @override
  String get sceneListTitle => '場景列表';

  @override
  String get sceneEmptyTitle => '沒有場景';

  @override
  String get sceneEmptyDescription => '建立場景來自動執行一系列動作';

  @override
  String get sceneBasicInfo => '基本資訊';

  @override
  String get sceneNameHint => '例如: 早安模式';

  @override
  String get sceneDescriptionHint => '場景的簡短描述';

  @override
  String get sceneAtLeastOneActionRequired => '請至少新增一個動作';

  @override
  String get sceneUpdated => '場景已更新';

  @override
  String sceneSaveFailed(String error) {
    return '儲存失敗: $error';
  }

  @override
  String get sceneCommandToggle => '切換開關';

  @override
  String sceneCommandSetLevel(int level) {
    return '設定亮度: $level%';
  }

  @override
  String sceneCommandSetMode(String mode) {
    return '設定模式: $mode';
  }

  @override
  String get sceneExecuteSuccess => '場景執行成功';

  @override
  String get sceneDeleteSuccess => '場景已刪除';

  @override
  String get sceneDeleteFailed => '刪除失敗';

  @override
  String get sceneNotFound => '場景不存在';

  @override
  String get automationEnableAfterSave => '儲存後立即啟用此自動化';

  @override
  String get automationAtLeastOneTrigger => '請至少新增一個觸發器';

  @override
  String get automationAtLeastOneAction => '請至少新增一個動作';

  @override
  String get automationUpdated => '自動化已更新';

  @override
  String automationSaveFailed(String error) {
    return '自動化儲存失敗: $error';
  }

  @override
  String get automationListTitle => '自動化列表';

  @override
  String get automationEmptyTitle => '沒有自動化';

  @override
  String get automationEmptyDescription => '設定自動化規則讓設備自動運作';

  @override
  String get automationToggleSuccess => '自動化狀態已更新';

  @override
  String get deviceSettingsTitle => '設備設定';

  @override
  String get deviceNameUpdateFailed => '更新設備名稱失敗';

  @override
  String get deviceRoomUpdateFailed => '更新房間歸屬失敗';

  @override
  String get deviceSettingsName => '設備名稱';

  @override
  String get deviceSettingsNameHint => '輸入設備名稱';

  @override
  String get deviceSettingsRoom => '房間歸屬';

  @override
  String get deviceSettingsRoomUnassigned => '未分配';

  @override
  String get deviceSettingsInfo => '設備資訊';

  @override
  String get deviceSettingsId => '設備 ID';

  @override
  String get deviceSettingsType => '設備類型';

  @override
  String get deviceSettingsStatus => '連線狀態';

  @override
  String get deviceSettingsBattery => '電池電量';

  @override
  String get deviceSettingsLastSeen => '最後更新';

  @override
  String get deviceCameraRecording => '錄影中';

  @override
  String get deviceCameraNotRecording => '未錄影';

  @override
  String get deviceCameraSnapshot => '截圖';

  @override
  String get deviceCameraFullscreen => '全螢幕';

  @override
  String get deviceSensorTemperature => '溫度';

  @override
  String get deviceSensorHumidity => '濕度';

  @override
  String get deviceSensorMotion => '動作偵測';

  @override
  String get sensorDataTitle => '即時資料';

  @override
  String get sensorTemperature => '溫度';

  @override
  String get sensorHumidity => '濕度';

  @override
  String get sensorPressure => '氣壓';

  @override
  String get sensorMotion => '動作偵測';

  @override
  String get sensorDetected => '偵測到';

  @override
  String get sensorNone => '無';

  @override
  String get sensorLight => '光照';

  @override
  String get sensorCO2 => 'CO2';

  @override
  String get sensorNoData => '無感測器資料';

  @override
  String get sensorChartTitle => '24 小時趨勢';

  @override
  String get thermostatCurrent => '目前';

  @override
  String get thermostatTarget => '目標溫度';

  @override
  String get thermostatEco => '節能';

  @override
  String get thermostatComfort => '舒適';

  @override
  String get thermostatWarm => '溫暖';

  @override
  String get plugOn => '開';

  @override
  String get plugOff => '關';

  @override
  String get plugCurrentPower => '目前功率';

  @override
  String get plugTotalEnergy => '累計用電';

  @override
  String get plugNoSchedule => '尚未設定排程';

  @override
  String get plugScheduleSet => '設定';

  @override
  String get plugNextSchedule => '下次排程';

  @override
  String get cameraLivePreview => '即時預覽';

  @override
  String get cameraOffline => '攝影機離線';

  @override
  String get cameraPreviewDeveloping => '(預覽功能開發中)';

  @override
  String get cameraCheckConnection => '請檢查攝影機連線狀態';

  @override
  String get cameraStartRecording => '開始錄影';

  @override
  String get cameraStopRecording => '停止錄影';

  @override
  String get cameraSnapshot => '截圖';

  @override
  String get cameraFullscreen => '全螢幕';

  @override
  String get cameraInfo => '攝影機資訊';

  @override
  String get cameraResolution => '解析度';

  @override
  String get cameraNightVision => '夜視模式';

  @override
  String get cameraOn => '開啟';

  @override
  String get cameraOff => '關閉';

  @override
  String get cameraMotionDetection => '移動偵測';

  @override
  String get cameraStorage => '儲存空間';

  @override
  String get homeRoomsTitle => '房間';

  @override
  String get homeDeviceTotal => '總設備';

  @override
  String get homeDeviceOnline => '線上';

  @override
  String get homeDeviceActive => '啟用中';

  @override
  String get homeDeviceShort => '設備';

  @override
  String get homeDeviceOnlineShort => '線上';

  @override
  String get homeDeviceActiveShort => '啟用';

  @override
  String get greetingMorning => '早安';

  @override
  String get greetingNoon => '午安';

  @override
  String get greetingEvening => '晚安';

  @override
  String get analyticsRefresh => '重新整理';

  @override
  String get dateRangeLast7Days => '過去 7 天';

  @override
  String get dateRangeLast30Days => '過去 30 天';

  @override
  String get dateRangeLast90Days => '過去 90 天';

  @override
  String get analyticsEnergyTrendTitle => '能源使用趨勢';

  @override
  String get analyticsEnergyUnit => 'kWh';

  @override
  String get analyticsDeviceUsageTitle => '設備使用統計';

  @override
  String get analyticsDeviceUsageSubtitle => '使用次數';

  @override
  String get analyticsRoomActivityTitle => '房間活動統計';

  @override
  String get analyticsTotalEnergyUsage => '總耗電量';

  @override
  String get analyticsDailyAverageUsage => '日均用電';

  @override
  String get analyticsMostActiveDevice => '最活躍設備';

  @override
  String get analyticsMostActiveRoom => '最活躍房間';

  @override
  String get analyticsComparedToPreviousPeriod => ' 較上期';

  @override
  String get chartNoData => '無資料';

  @override
  String get roomDetailTitle => '房間詳情';

  @override
  String roomDeviceCountPlural(int count) {
    return '$count 個設備';
  }

  @override
  String get roomActiveDevices => '啟用中';

  @override
  String get roomOfflineDevices => '離線';

  @override
  String get roomTotalDevices => '總計';

  @override
  String get roomDeviceStatusOnline => '線上';

  @override
  String get roomDeviceStatusOffline => '離線';

  @override
  String get roomDeviceStatusError => '錯誤';

  @override
  String roomDeviceStatusBrightnessOn(int brightness) {
    return '開啟 · $brightness%';
  }

  @override
  String get roomDeviceStatusOff => '關閉';

  @override
  String roomDeviceStatusTemperature(int temperature) {
    return '$temperature°C';
  }

  @override
  String get roomDeviceStatusRecording => '錄影中';

  @override
  String get roomDeviceStatusStandby => '待機';

  @override
  String get roomDeviceStatusReading => '讀取中...';

  @override
  String get roomEmptyTitle => '此房間尚無設備';

  @override
  String get roomEmptyDescription => '您可以從設定中將設備新增到此房間';

  @override
  String get appSubtitle => '智慧家居控制中心';

  @override
  String get loginWelcomeBack => '歡迎回來';

  @override
  String get loginSubtitle => '請登入您的帳號';

  @override
  String get loginEmailHint => '請輸入您的 Email';

  @override
  String get loginPasswordHint => '請輸入您的密碼';

  @override
  String get loginPasswordLabel => '密碼';

  @override
  String get loginEmailValidationRequired => '請輸入 Email';

  @override
  String get loginEmailValidationInvalid => '請輸入有效的 Email 格式';

  @override
  String get loginButton => '登入';

  @override
  String get loginPasswordValidationRequired => '請輸入密碼';

  @override
  String get loginPasswordValidationTooShort => '密碼長度至少 8 個字元';

  @override
  String get authErrorInvalidEmail => '請輸入有效的 Email';

  @override
  String get authErrorPasswordRequired => '請輸入密碼';

  @override
  String get authErrorInvalidCredentials => 'Email 或密碼錯誤';

  @override
  String get authErrorLoginFailed => '登入失敗,請稍後再試';

  @override
  String get splashInitializationFailed => '初始化失敗';

  @override
  String get automationTriggerTypeTime => '時間觸發';

  @override
  String get automationTriggerTypeCron => 'Cron 觸發';

  @override
  String get automationTriggerTypeSensor => '感測器觸發';

  @override
  String get automationWeekdayEveryDay => '每天';

  @override
  String get automationWeekdayWorkdays => '工作日';

  @override
  String get automationWeekdayWeekend => '週末';

  @override
  String get automationWeekdayMonday => '週一';

  @override
  String get automationWeekdayTuesday => '週二';

  @override
  String get automationWeekdayWednesday => '週三';

  @override
  String get automationWeekdayThursday => '週四';

  @override
  String get automationWeekdayFriday => '週五';

  @override
  String get automationWeekdaySaturday => '週六';

  @override
  String get automationWeekdaySunday => '週日';

  @override
  String automationActionsCount(int count) {
    return '$count 個動作';
  }

  @override
  String automationConditionsCount(int count) {
    return '$count 個條件';
  }

  @override
  String automationTriggersCount(int count) {
    return '$count 個觸發器';
  }

  @override
  String get automationNoTrigger => '無觸發器';

  @override
  String automationDeleteConfirmMessage(String name) {
    return '確定要刪除「$name」嗎？此操作無法復原。';
  }

  @override
  String get automationCommandToggle => '切換開關';

  @override
  String automationCommandSetLevel(int level) {
    return '設定亮度: $level%';
  }

  @override
  String automationCommandSetMode(String mode) {
    return '設定模式: $mode';
  }

  @override
  String automationConditionExpectedValue(String value) {
    return '預期值: $value';
  }

  @override
  String get automationSensorTemperature => '溫度';

  @override
  String get automationSensorHumidity => '濕度';

  @override
  String get automationSensorLightLevel => '光線強度';

  @override
  String get automationSensorMotion => '動作偵測';

  @override
  String automationDelayMs(int ms) {
    return '${ms}ms';
  }

  @override
  String get triggerEditorTitle => '新增觸發器';

  @override
  String get triggerEditorTitleEdit => '編輯觸發器';

  @override
  String get triggerEditorTypeLabel => '觸發器類型';

  @override
  String get triggerTypeTime => '時間觸發';

  @override
  String get triggerTypeCron => 'Cron 表達式';

  @override
  String get triggerTypeSensor => '感測器閾值';

  @override
  String get triggerTimeLabel => '觸發時間';

  @override
  String get triggerTimeSelectButton => '選擇';

  @override
  String get triggerWeekdayLabel => '重複日期';

  @override
  String get triggerWeekdayHint => '若不選擇則為每日觸發';

  @override
  String get triggerWeekdayMon => '一';

  @override
  String get triggerWeekdayTue => '二';

  @override
  String get triggerWeekdayWed => '三';

  @override
  String get triggerWeekdayThu => '四';

  @override
  String get triggerWeekdayFri => '五';

  @override
  String get triggerWeekdaySat => '六';

  @override
  String get triggerWeekdaySun => '日';

  @override
  String get triggerQuickSelectWorkdays => '工作日';

  @override
  String get triggerQuickSelectWeekend => '週末';

  @override
  String get triggerQuickSelectEveryDay => '每日';

  @override
  String get triggerCronLabel => 'Cron 表達式';

  @override
  String get triggerCronHint => '*/30 * * * *';

  @override
  String get triggerCronHelp =>
      'Cron 格式: 分 時 日 月 星期\n範例:\n• */30 * * * * - 每 30 分鐘\n• 0 9 * * 1-5 - 工作日 09:00\n• 0 0 * * * - 每天午夜';

  @override
  String get triggerSensorSelectLabel => '選擇感測器';

  @override
  String get triggerSensorKeyLabel => '感測器屬性';

  @override
  String get triggerSensorKeyHint => 'temperature, humidity';

  @override
  String get triggerSensorOperatorLabel => '比較運算子';

  @override
  String get triggerSensorOperatorGt => '大於 (>)';

  @override
  String get triggerSensorOperatorLt => '小於 (<)';

  @override
  String get triggerSensorOperatorGte => '大於等於 (>=)';

  @override
  String get triggerSensorOperatorLte => '小於等於 (<=)';

  @override
  String get triggerSensorOperatorEq => '等於 (==)';

  @override
  String get triggerSensorThresholdLabel => '閾值';

  @override
  String get triggerErrorCronRequired => '請輸入 Cron 表達式';

  @override
  String get triggerErrorSensorKeyRequired => '請輸入感測器屬性';

  @override
  String get triggerErrorThresholdInvalid => '請輸入有效的閾值';

  @override
  String get commonCancel => '取消';

  @override
  String get commonSave => '儲存';

  @override
  String get commonAdd => '新增';

  @override
  String get automationBasicInfoSection => '基本資訊';

  @override
  String get automationNameLabel => '自動化名稱';

  @override
  String get automationNameHint => '例如: 早安模式';

  @override
  String get automationEnabledLabel => '啟用';

  @override
  String get automationEnabledSubtitle => '儲存後立即啟用此自動化';

  @override
  String get automationTriggersSection => '觸發器';

  @override
  String get automationAddTriggerButton => '新增觸發器';

  @override
  String get automationNoTriggersTitle => '尚無觸發器';

  @override
  String get automationEditTooltip => '編輯';

  @override
  String get automationDeleteTooltip => '刪除';

  @override
  String get automationActionsSection => '動作';

  @override
  String get automationNoActionsTitle => '尚無動作';

  @override
  String get automationAddActionButton => '新增動作';

  @override
  String get automationDetailTitle => '自動化詳情';

  @override
  String get automationDetailEditTooltip => '編輯自動化';

  @override
  String get automationDetailDeleteTooltip => '刪除自動化';

  @override
  String get automationDetailTriggersHeader => '觸發器';

  @override
  String get automationDetailConditionsHeader => '條件';

  @override
  String get automationDetailActionsHeader => '動作';

  @override
  String get automationDetailStatusEnabled => '已啟用';

  @override
  String get automationDetailStatusDisabled => '已停用';

  @override
  String automationDetailConditionExpected(String value) {
    return '預期值: $value';
  }

  @override
  String automationCommandSetBrightness(int level) {
    return '設定亮度: $level%';
  }

  @override
  String get automationCommandDefaultValue => 'N/A';

  @override
  String get sensorLightLevel => '光線強度';

  @override
  String analytics_tooltip_deviceUsage(
    String deviceType,
    int count,
    double percentage,
  ) {
    return '$deviceType\n$count 次 ($percentage%)';
  }

  @override
  String analytics_tooltip_energyUsage(int month, int day, double usage) {
    return '$month/$day\n$usage kWh';
  }

  @override
  String analytics_energyFormat(double value) {
    return '$value kWh';
  }

  @override
  String analytics_percentageChange(String sign, double value) {
    return '$sign$value%';
  }

  @override
  String get analytics_deviceType_light => '燈光';

  @override
  String get analytics_deviceType_ac => '空調';

  @override
  String get analytics_deviceType_curtain => '窗簾';

  @override
  String get analytics_deviceType_socket => '插座';

  @override
  String get analytics_deviceType_sensor => '感測器';

  @override
  String get analytics_room_livingRoom => '客廳';

  @override
  String get analytics_room_bedroom => '臥室';

  @override
  String get analytics_room_kitchen => '廚房';

  @override
  String get analytics_room_bathroom => '浴室';

  @override
  String get analytics_room_study => '書房';

  @override
  String get analytics_dateFormat_monthDay => 'M/d';

  @override
  String get sceneBrightnessHint => '亮度值 (0-100)';

  @override
  String get unitMilliseconds => '毫秒';

  @override
  String get sceneActionDelayHint => '執行此動作後等待的時間';

  @override
  String get cameraRecIndicator => '錄影';

  @override
  String get sceneSelectDevice => '選擇設備';

  @override
  String get sceneCommandType => '指令類型';

  @override
  String get sceneCommandToggleShort => '切換';

  @override
  String get sceneModeHint => '例如: heat, cool, auto';

  @override
  String get sceneDeviceIdHint => '輸入設備 ID';

  @override
  String get sceneDeviceIdRequired => '請輸入設備 ID';

  @override
  String get unitMs => 'ms';

  @override
  String sceneDeleteConfirmMessage(String name) {
    return '確定要刪除「$name」嗎？此操作無法復原。';
  }
}
