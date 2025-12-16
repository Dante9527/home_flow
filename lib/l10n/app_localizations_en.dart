// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'HomeFlow';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get warning => 'Warning';

  @override
  String get info => 'Info';

  @override
  String get noData => 'No data';

  @override
  String get noInternet => 'No internet connection';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get confirm => 'Confirm';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get settingsMenu => 'Settings';

  @override
  String get navHome => 'Home';

  @override
  String get navScenes => 'Scenes';

  @override
  String get navAutomations => 'Automations';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeWelcomeMorning => 'Good Morning';

  @override
  String get homeWelcomeAfternoon => 'Good Afternoon';

  @override
  String get homeWelcomeEvening => 'Good Evening';

  @override
  String get homeWelcomeMessage => 'Welcome to Smart Home Control Center';

  @override
  String homeDeviceCount(int count) {
    return '$count devices';
  }

  @override
  String get homeActiveDevices => 'Active Devices';

  @override
  String get homeOfflineDevices => 'Offline Devices';

  @override
  String get homeOnlineDevices => 'Online Devices';

  @override
  String get homeQuickControl => 'Quick Control';

  @override
  String get homeRoomSummary => 'Room Summary';

  @override
  String get homeDeviceSummary => 'Device Summary';

  @override
  String get homeRecentActivity => 'Recent Activity';

  @override
  String get homeNoActivity => 'No recent activity';

  @override
  String get homeLoadingError => 'Failed to load home';

  @override
  String get homeFetching => 'Fetching data...';

  @override
  String get homeRefresh => 'Refresh';

  @override
  String homeLastUpdated(String time) {
    return 'Last updated at $time';
  }

  @override
  String get deviceTitle => 'Device';

  @override
  String get deviceBrightness => 'Brightness';

  @override
  String get deviceTemperature => 'Temperature';

  @override
  String get deviceMode => 'Mode';

  @override
  String get devicePower => 'Power';

  @override
  String get deviceStatus => 'Status';

  @override
  String get deviceOnline => 'Online';

  @override
  String get deviceOffline => 'Offline';

  @override
  String get deviceError => 'Error';

  @override
  String get deviceOn => 'On';

  @override
  String get deviceOff => 'Off';

  @override
  String get deviceControl => 'Control';

  @override
  String get deviceSettings => 'Settings';

  @override
  String get deviceInfo => 'Info';

  @override
  String get deviceType => 'Device Type';

  @override
  String get deviceName => 'Name';

  @override
  String get deviceRoom => 'Room';

  @override
  String deviceLastSeen(String time) {
    return 'Last seen at $time';
  }

  @override
  String get deviceBattery => 'Battery';

  @override
  String get deviceSignal => 'Signal Strength';

  @override
  String get deviceToggle => 'Toggle';

  @override
  String get deviceToggleFailed => 'Failed to toggle device';

  @override
  String get deviceToggleSuccess => 'Device toggled';

  @override
  String get deviceUpdateFailed => 'Update failed';

  @override
  String get deviceUpdateSuccess => 'Update successful';

  @override
  String get deviceConnecting => 'Connecting...';

  @override
  String get deviceDisconnecting => 'Disconnecting...';

  @override
  String get deviceWarning => 'Warning';

  @override
  String get deviceDelete => 'Delete Device';

  @override
  String get deviceDeleteConfirm =>
      'Are you sure you want to delete this device?';

  @override
  String get deviceRetryConnection => 'Retry Connection';

  @override
  String get deviceNotFound => 'Device not found';

  @override
  String get deviceBatteryLow => 'Battery low';

  @override
  String get deviceTypeLightBulb => 'Light Bulb';

  @override
  String get deviceTypeThermostat => 'Thermostat';

  @override
  String get deviceTypeSensor => 'Sensor';

  @override
  String get deviceTypeCamera => 'Camera';

  @override
  String get deviceTypePlug => 'Smart Plug';

  @override
  String get lightBrightness => 'Brightness';

  @override
  String get lightColor => 'Color';

  @override
  String get lightColorTemperature => 'Color Temperature';

  @override
  String get lightWarm => 'Warm';

  @override
  String get lightCold => 'Cold';

  @override
  String get lightScene => 'Scene';

  @override
  String get lightOn => 'On';

  @override
  String get lightOff => 'Off';

  @override
  String get lightToggle => 'Toggle';

  @override
  String get lightRgbMode => 'RGB Mode';

  @override
  String get thermostatTemperature => 'Temperature';

  @override
  String get thermostatTargetTemperature => 'Target Temperature';

  @override
  String get thermostatMode => 'Mode';

  @override
  String get thermostatModeHeat => 'Heat';

  @override
  String get thermostatModeCool => 'Cool';

  @override
  String get thermostatModeAuto => 'Auto';

  @override
  String get thermostatModeOff => 'Off';

  @override
  String get thermostatFanMode => 'Fan Mode';

  @override
  String get thermostatFanAuto => 'Auto';

  @override
  String get thermostatFanLow => 'Low';

  @override
  String get thermostatFanMedium => 'Medium';

  @override
  String get thermostatFanHigh => 'High';

  @override
  String get thermostatSchedule => 'Schedule';

  @override
  String get roomTitle => 'Room';

  @override
  String get roomDetail => 'Room Details';

  @override
  String get roomDevices => 'Devices';

  @override
  String get roomAdd => 'Add Room';

  @override
  String get roomEdit => 'Edit Room';

  @override
  String get roomDelete => 'Delete Room';

  @override
  String get roomDeleteConfirm => 'Are you sure you want to delete this room?';

  @override
  String get roomName => 'Room Name';

  @override
  String get roomDescription => 'Description';

  @override
  String get roomEmpty => 'No devices';

  @override
  String get roomLoadingError => 'Failed to load room';

  @override
  String get roomSaveError => 'Failed to save room';

  @override
  String get roomDeleteError => 'Failed to delete room';

  @override
  String get roomNameRequired => 'Room name is required';

  @override
  String get roomCreated => 'Room created';

  @override
  String get sceneTitle => 'Scene';

  @override
  String get sceneDetail => 'Scene Details';

  @override
  String get sceneCreate => 'Create Scene';

  @override
  String get sceneEdit => 'Edit Scene';

  @override
  String get sceneDelete => 'Delete Scene';

  @override
  String get sceneDeleteConfirm =>
      'Are you sure you want to delete this scene?';

  @override
  String get sceneName => 'Scene Name';

  @override
  String get sceneDescription => 'Description';

  @override
  String get sceneActions => 'Actions';

  @override
  String sceneActionsCount(int count) {
    return '$count actions';
  }

  @override
  String get sceneExecute => 'Execute Scene';

  @override
  String get sceneExecuting => 'Executing...';

  @override
  String get sceneExecuted => 'Scene executed';

  @override
  String get sceneExecuteFailed => 'Failed to execute';

  @override
  String get sceneAddAction => 'Add Action';

  @override
  String get sceneEditAction => 'Edit Action';

  @override
  String get sceneRemoveAction => 'Remove Action';

  @override
  String get sceneActionDevice => 'Device';

  @override
  String get sceneActionCommand => 'Command';

  @override
  String get sceneActionDelay => 'Delay (ms)';

  @override
  String get sceneEmpty => 'No scenes';

  @override
  String get sceneLoadingError => 'Failed to load scenes';

  @override
  String get sceneSaveError => 'Failed to save scene';

  @override
  String get sceneNameRequired => 'Scene name is required';

  @override
  String get sceneCreated => 'Scene created';

  @override
  String get automationTitle => 'Automation';

  @override
  String get automationDetail => 'Automation Details';

  @override
  String get automationCreate => 'Create Automation';

  @override
  String get automationEdit => 'Edit Automation';

  @override
  String get automationDelete => 'Delete Automation';

  @override
  String get automationDeleteConfirm =>
      'Are you sure you want to delete this automation?';

  @override
  String get automationName => 'Name';

  @override
  String get automationDescription => 'Description';

  @override
  String get automationEnabled => 'Enabled';

  @override
  String get automationDisabled => 'Disabled';

  @override
  String get automationEnable => 'Enable';

  @override
  String get automationDisable => 'Disable';

  @override
  String get automationTrigger => 'Trigger';

  @override
  String get automationCondition => 'Condition';

  @override
  String get automationAction => 'Action';

  @override
  String get automationTime => 'Time';

  @override
  String get automationSchedule => 'Schedule';

  @override
  String get automationWeekday => 'Weekday';

  @override
  String get automationSensor => 'Sensor';

  @override
  String get automationSensorThreshold => 'Threshold';

  @override
  String get automationAddTrigger => 'Add Trigger';

  @override
  String get automationAddCondition => 'Add Condition';

  @override
  String get automationAddAction => 'Add Action';

  @override
  String get automationEmpty => 'No automations';

  @override
  String get automationLoadingError => 'Failed to load automations';

  @override
  String get automationSaveError => 'Failed to save automation';

  @override
  String get automationNameRequired => 'Please enter automation name';

  @override
  String get automationCreated => 'Automation created';

  @override
  String automationNextRun(String time) {
    return 'Next run at $time';
  }

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get analyticsOverview => 'Overview';

  @override
  String get analyticsEnergy => 'Energy Usage';

  @override
  String get analyticsEnergyUsage => 'Power Consumption';

  @override
  String get analyticsEnergyTrend => 'Trend';

  @override
  String get analyticsDeviceUsage => 'Device Usage';

  @override
  String get analyticsDeviceUsageHours => 'Usage Hours';

  @override
  String get analyticsTodayUsage => 'Today Usage';

  @override
  String get analyticsWeeklyUsage => 'Weekly Usage';

  @override
  String get analyticsMonthlyUsage => 'Monthly Usage';

  @override
  String get analyticsTimeRange => 'Time Range';

  @override
  String get analyticsSelectDate => 'Select Date';

  @override
  String get analyticsSelectRange => 'Select Range';

  @override
  String get analyticsNoData => 'No data';

  @override
  String get analyticsLoadingError => 'Failed to load analytics';

  @override
  String get analyticsExport => 'Export';

  @override
  String get analyticsChart => 'Chart';

  @override
  String get analyticsList => 'List';

  @override
  String get analyticsCost => 'Cost';

  @override
  String get analyticsSavings => 'Savings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsProfile => 'Account Information';

  @override
  String get settingsProfileDescription => 'View your account details';

  @override
  String get settingsEmail => 'Email';

  @override
  String get settingsPassword => 'Password';

  @override
  String get settingsChangePassword => 'Change Password';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationEnabled => 'Enable Notifications';

  @override
  String get settingsNotificationDescription =>
      'Receive notifications from HomeFlow';

  @override
  String get settingsNotificationDeviceStatus => 'Device Status Change';

  @override
  String get settingsNotificationDeviceAlerts => 'Device Alerts';

  @override
  String get settingsNotificationAutomationTriggered => 'Automation Triggered';

  @override
  String get settingsNotificationAutomationAlerts => 'Automation Alerts';

  @override
  String get settingsNotificationSceneExecuted => 'Scene Executed';

  @override
  String get settingsNotificationEnergyAlerts => 'Energy Alerts';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeLight => 'Light Mode';

  @override
  String get settingsDark => 'Dark Mode';

  @override
  String get settingsAutoTheme => 'Follow System';

  @override
  String get settingsAutoThemeDescription =>
      'Automatically switch based on system settings';

  @override
  String get settingsThemeLightDescription => 'Always use light theme';

  @override
  String get settingsThemeDarkDescription => 'Always use dark theme';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystemDefault => 'System Default';

  @override
  String get settingsLanguageZhTW => '繁體中文';

  @override
  String get settingsLanguageEnUS => 'English';

  @override
  String get settingsAbout => 'About HomeFlow';

  @override
  String get settingsAboutFeatures => 'Features:';

  @override
  String get settingsAppVersion => 'App Version';

  @override
  String get settingsLogout => 'Logout';

  @override
  String get settingsLogoutConfirm => 'Are you sure you want to logout?';

  @override
  String get settingsFeedback => 'Feedback';

  @override
  String get settingsPrivacy => 'Privacy Policy';

  @override
  String get settingsTerms => 'Terms of Use';

  @override
  String get settingsClearCache => 'Clear Cache';

  @override
  String get settingsClearCacheConfirm =>
      'Are you sure you want to clear all cache?';

  @override
  String get settingsCacheCleared => 'Cache cleared';

  @override
  String get errorNetwork =>
      'Network error. Please check your internet connection';

  @override
  String get errorTimeout => 'Request timeout. Please try again';

  @override
  String get errorUnauthorized => 'Unauthorized. Please login again';

  @override
  String get errorForbidden => 'Access forbidden';

  @override
  String get errorNotFound => 'Requested resource not found';

  @override
  String get errorServerError => 'Server error. Please try later';

  @override
  String get errorUnknown => 'Unknown error occurred';

  @override
  String get errorValidation => 'Validation failed';

  @override
  String get errorEmailInvalid => 'Invalid email format';

  @override
  String get errorPasswordTooShort =>
      'Password too short (at least 8 characters)';

  @override
  String get errorPasswordMismatch => 'Passwords do not match';

  @override
  String get errorFieldRequired => 'This field is required';

  @override
  String get errorDeviceNotFound => 'Device not found';

  @override
  String get errorRoomNotFound => 'Room not found';

  @override
  String get errorSceneNotFound => 'Scene not found';

  @override
  String get errorAutomationNotFound => 'Automation not found';

  @override
  String get errorDuplicateName => 'Name already exists';

  @override
  String get errorOffline => 'Device offline';

  @override
  String get errorConnectionLost => 'Connection lost';

  @override
  String get errorRetrying => 'Reconnecting...';

  @override
  String get errorDataNotFound => 'Data not found';

  @override
  String get errorPermissionDenied => 'Permission denied';

  @override
  String get errorSomethingWentWrong =>
      'Something went wrong. Please try again';

  @override
  String get errorTryAgain => 'Please try again';

  @override
  String get authLogin => 'Login';

  @override
  String get authRegister => 'Register';

  @override
  String get authLogout => 'Logout';

  @override
  String get authUsername => 'Username';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordConfirm => 'Confirm Password';

  @override
  String get authForgotPassword => 'Forgot Password?';

  @override
  String get authRememberMe => 'Remember me';

  @override
  String get authLoginFailed => 'Login failed';

  @override
  String get authRegisterFailed => 'Registration failed';

  @override
  String get authLoggingIn => 'Logging in...';

  @override
  String get authAlreadyHaveAccount => 'Already have an account';

  @override
  String get authNoAccount => 'Don\'t have an account';

  @override
  String get authCreateOne => 'Create one';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get dateTomorrow => 'Tomorrow';

  @override
  String get dateJustNow => 'Just now';

  @override
  String dateMinutesAgo(int minutes) {
    return '$minutes minutes ago';
  }

  @override
  String dateHoursAgo(int hours) {
    return '$hours hours ago';
  }

  @override
  String dateDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String dateMonthsAgo(int months) {
    return '$months months ago';
  }

  @override
  String dateYearsAgo(int years) {
    return '$years years ago';
  }

  @override
  String get settingsAboutTitle => 'About';

  @override
  String get settingsAboutDescription =>
      'HomeFlow is a smart home control application for managing smart devices.';

  @override
  String get settingsAboutFeatureDeviceControl => 'Device Control & Monitoring';

  @override
  String get settingsAboutFeatureSceneAutomation => 'Scene Automation';

  @override
  String get settingsAboutFeatureEnergyAnalytics => 'Energy Usage Analytics';

  @override
  String get settingsAboutFeatureRealTimeNotifications =>
      'Real-time Notifications';

  @override
  String get settingsTermsTitle => 'Terms of Service';

  @override
  String get settingsTermsServiceDescription => 'Service Description';

  @override
  String get settingsTermsServiceDescriptionContent =>
      'HomeFlow provides smart home device control and management services.';

  @override
  String get settingsTermsUsageTerms => 'Usage Terms';

  @override
  String get settingsTermsUsageTermsContent =>
      'Users must comply with applicable laws and must not use the service for illegal purposes.';

  @override
  String get settingsTermsDisclaimer => 'Disclaimer';

  @override
  String get settingsTermsDisclaimerContent =>
      'The service is provided \"as is\" without any express or implied warranties.';

  @override
  String get settingsTermsModifications => 'Modifications';

  @override
  String get settingsTermsModificationsContent =>
      'We reserve the right to modify these terms at any time.';

  @override
  String get settingsPrivacyTitle => 'Privacy Policy';

  @override
  String get settingsPrivacyDataCollection => 'Data Collection';

  @override
  String get settingsPrivacyDataCollectionContent =>
      'We only collect data necessary to provide the service.';

  @override
  String get settingsPrivacyDataUsage => 'Data Usage';

  @override
  String get settingsPrivacyDataUsageContent =>
      'Your data will not be sold or shared with third parties.';

  @override
  String get settingsPrivacyDataSecurity => 'Data Security';

  @override
  String get settingsPrivacyDataSecurityContent =>
      'We use industry-standard security measures to protect your data.';

  @override
  String get settingsPrivacyUserRights => 'User Rights';

  @override
  String get settingsPrivacyUserRightsContent =>
      'You have the right to request access, correction, or deletion of your personal data.';

  @override
  String get settingsAccountType => 'Account Type';

  @override
  String get settingsAccountTypeStandard => 'Standard User';

  @override
  String get settingsRegistrationDate => 'Registration Date';

  @override
  String settingsLanguageErrorLoading(String error) {
    return 'Failed to load language settings: $error';
  }

  @override
  String get sceneListTitle => 'Scene List';

  @override
  String get sceneEmptyTitle => 'No Scenes';

  @override
  String get sceneEmptyDescription =>
      'Create a scene to automatically execute a series of actions';

  @override
  String get sceneBasicInfo => 'Basic Information';

  @override
  String get sceneNameHint => 'e.g.: Good Morning Mode';

  @override
  String get sceneDescriptionHint => 'A brief description of the scene';

  @override
  String get sceneAtLeastOneActionRequired => 'Please add at least one action';

  @override
  String get sceneUpdated => 'Scene updated';

  @override
  String sceneSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get sceneCommandToggle => 'Toggle Switch';

  @override
  String sceneCommandSetLevel(int level) {
    return 'Set brightness: $level%';
  }

  @override
  String sceneCommandSetMode(String mode) {
    return 'Set mode: $mode';
  }

  @override
  String get sceneExecuteSuccess => 'Scene executed successfully';

  @override
  String get sceneDeleteSuccess => 'Scene deleted';

  @override
  String get sceneDeleteFailed => 'Delete failed';

  @override
  String get sceneNotFound => 'Scene not found';

  @override
  String get automationEnableAfterSave =>
      'Enable immediately after saving this automation';

  @override
  String get automationAtLeastOneTrigger => 'Please add at least one trigger';

  @override
  String get automationAtLeastOneAction => 'Please add at least one action';

  @override
  String get automationUpdated => 'Automation updated';

  @override
  String automationSaveFailed(String error) {
    return 'Failed to save automation: $error';
  }

  @override
  String get automationListTitle => 'Automation List';

  @override
  String get automationEmptyTitle => 'No Automations';

  @override
  String get automationEmptyDescription =>
      'Set up automation rules to make your devices work automatically';

  @override
  String get automationToggleSuccess => 'Automation status updated';

  @override
  String get deviceSettingsTitle => 'Device Settings';

  @override
  String get deviceNameUpdateFailed => 'Failed to update device name';

  @override
  String get deviceRoomUpdateFailed => 'Failed to update room assignment';

  @override
  String get deviceSettingsName => 'Device Name';

  @override
  String get deviceSettingsNameHint => 'Enter device name';

  @override
  String get deviceSettingsRoom => 'Room Assignment';

  @override
  String get deviceSettingsRoomUnassigned => 'Unassigned';

  @override
  String get deviceSettingsInfo => 'Device Information';

  @override
  String get deviceSettingsId => 'Device ID';

  @override
  String get deviceSettingsType => 'Device Type';

  @override
  String get deviceSettingsStatus => 'Connection Status';

  @override
  String get deviceSettingsBattery => 'Battery Level';

  @override
  String get deviceSettingsLastSeen => 'Last Updated';

  @override
  String get deviceCameraRecording => 'Recording';

  @override
  String get deviceCameraNotRecording => 'Not Recording';

  @override
  String get deviceCameraSnapshot => 'Snapshot';

  @override
  String get deviceCameraFullscreen => 'Fullscreen';

  @override
  String get deviceSensorTemperature => 'Temperature';

  @override
  String get deviceSensorHumidity => 'Humidity';

  @override
  String get deviceSensorMotion => 'Motion Detection';

  @override
  String get sensorDataTitle => 'Real-time Data';

  @override
  String get sensorTemperature => 'Temperature';

  @override
  String get sensorHumidity => 'Humidity';

  @override
  String get sensorPressure => 'Pressure';

  @override
  String get sensorMotion => 'Motion Detection';

  @override
  String get sensorDetected => 'Detected';

  @override
  String get sensorNone => 'None';

  @override
  String get sensorLight => 'Light';

  @override
  String get sensorCO2 => 'CO2';

  @override
  String get sensorNoData => 'No sensor data';

  @override
  String get sensorChartTitle => '24-Hour Trend';

  @override
  String get thermostatCurrent => 'Current';

  @override
  String get thermostatTarget => 'Target Temperature';

  @override
  String get thermostatEco => 'Eco';

  @override
  String get thermostatComfort => 'Comfort';

  @override
  String get thermostatWarm => 'Warm';

  @override
  String get plugOn => 'On';

  @override
  String get plugOff => 'Off';

  @override
  String get plugCurrentPower => 'Current Power';

  @override
  String get plugTotalEnergy => 'Total Energy';

  @override
  String get plugNoSchedule => 'No schedule set';

  @override
  String get plugScheduleSet => 'Set';

  @override
  String get plugNextSchedule => 'Next Schedule';

  @override
  String get cameraLivePreview => 'Live Preview';

  @override
  String get cameraOffline => 'Camera Offline';

  @override
  String get cameraPreviewDeveloping => '(Preview feature under development)';

  @override
  String get cameraCheckConnection => 'Please check camera connection';

  @override
  String get cameraStartRecording => 'Start Recording';

  @override
  String get cameraStopRecording => 'Stop Recording';

  @override
  String get cameraSnapshot => 'Screenshot';

  @override
  String get cameraFullscreen => 'Fullscreen';

  @override
  String get cameraInfo => 'Camera Information';

  @override
  String get cameraResolution => 'Resolution';

  @override
  String get cameraNightVision => 'Night Vision';

  @override
  String get cameraOn => 'On';

  @override
  String get cameraOff => 'Off';

  @override
  String get cameraMotionDetection => 'Motion Detection';

  @override
  String get cameraStorage => 'Storage';

  @override
  String get homeRoomsTitle => 'Rooms';

  @override
  String get homeDeviceTotal => 'Total Devices';

  @override
  String get homeDeviceOnline => 'Online';

  @override
  String get homeDeviceActive => 'Active';

  @override
  String get homeDeviceShort => 'Devices';

  @override
  String get homeDeviceOnlineShort => 'Online';

  @override
  String get homeDeviceActiveShort => 'Active';

  @override
  String get greetingMorning => 'Good Morning';

  @override
  String get greetingNoon => 'Good Afternoon';

  @override
  String get greetingEvening => 'Good Evening';

  @override
  String get analyticsRefresh => 'Refresh';

  @override
  String get dateRangeLast7Days => 'Last 7 days';

  @override
  String get dateRangeLast30Days => 'Last 30 days';

  @override
  String get dateRangeLast90Days => 'Last 90 days';

  @override
  String get analyticsEnergyTrendTitle => 'Energy Usage Trend';

  @override
  String get analyticsEnergyUnit => 'kWh';

  @override
  String get analyticsDeviceUsageTitle => 'Device Usage Statistics';

  @override
  String get analyticsDeviceUsageSubtitle => 'Usage Count';

  @override
  String get analyticsRoomActivityTitle => 'Room Activity Statistics';

  @override
  String get analyticsTotalEnergyUsage => 'Total Energy Usage';

  @override
  String get analyticsDailyAverageUsage => 'Daily Average Usage';

  @override
  String get analyticsMostActiveDevice => 'Most Active Device';

  @override
  String get analyticsMostActiveRoom => 'Most Active Room';

  @override
  String get analyticsComparedToPreviousPeriod =>
      ' compared to previous period';

  @override
  String get chartNoData => 'No Data';

  @override
  String get roomDetailTitle => 'Room Details';

  @override
  String roomDeviceCountPlural(int count) {
    return '$count devices';
  }

  @override
  String get roomActiveDevices => 'Active';

  @override
  String get roomOfflineDevices => 'Offline';

  @override
  String get roomTotalDevices => 'Total';

  @override
  String get roomDeviceStatusOnline => 'Online';

  @override
  String get roomDeviceStatusOffline => 'Offline';

  @override
  String get roomDeviceStatusError => 'Error';

  @override
  String roomDeviceStatusBrightnessOn(int brightness) {
    return 'On · $brightness%';
  }

  @override
  String get roomDeviceStatusOff => 'Off';

  @override
  String roomDeviceStatusTemperature(int temperature) {
    return '$temperature°C';
  }

  @override
  String get roomDeviceStatusRecording => 'Recording';

  @override
  String get roomDeviceStatusStandby => 'Standby';

  @override
  String get roomDeviceStatusReading => 'Reading...';

  @override
  String get roomEmptyTitle => 'No Devices in This Room';

  @override
  String get roomEmptyDescription =>
      'You can add devices to this room from settings';

  @override
  String get appSubtitle => 'Smart Home Control Center';

  @override
  String get loginWelcomeBack => 'Welcome Back';

  @override
  String get loginSubtitle => 'Please log in to your account';

  @override
  String get loginEmailHint => 'Enter your email';

  @override
  String get loginPasswordHint => 'Enter your password';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginEmailValidationRequired => 'Please enter your email';

  @override
  String get loginEmailValidationInvalid => 'Please enter a valid email format';

  @override
  String get loginButton => 'Login';

  @override
  String get loginPasswordValidationRequired => 'Please enter your password';

  @override
  String get loginPasswordValidationTooShort =>
      'Password must be at least 8 characters';

  @override
  String get authErrorInvalidEmail => 'Please enter a valid email';

  @override
  String get authErrorPasswordRequired => 'Please enter your password';

  @override
  String get authErrorInvalidCredentials => 'Invalid email or password';

  @override
  String get authErrorLoginFailed => 'Login failed, please try again later';

  @override
  String get splashInitializationFailed => 'Initialization Failed';

  @override
  String get automationTriggerTypeTime => 'Time Trigger';

  @override
  String get automationTriggerTypeCron => 'Cron Trigger';

  @override
  String get automationTriggerTypeSensor => 'Sensor Trigger';

  @override
  String get automationWeekdayEveryDay => 'Every Day';

  @override
  String get automationWeekdayWorkdays => 'Workdays';

  @override
  String get automationWeekdayWeekend => 'Weekend';

  @override
  String get automationWeekdayMonday => 'Monday';

  @override
  String get automationWeekdayTuesday => 'Tuesday';

  @override
  String get automationWeekdayWednesday => 'Wednesday';

  @override
  String get automationWeekdayThursday => 'Thursday';

  @override
  String get automationWeekdayFriday => 'Friday';

  @override
  String get automationWeekdaySaturday => 'Saturday';

  @override
  String get automationWeekdaySunday => 'Sunday';

  @override
  String automationActionsCount(int count) {
    return '$count actions';
  }

  @override
  String automationConditionsCount(int count) {
    return '$count conditions';
  }

  @override
  String automationTriggersCount(int count) {
    return '$count triggers';
  }

  @override
  String get automationNoTrigger => 'No Trigger';

  @override
  String automationDeleteConfirmMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? This action cannot be undone.';
  }

  @override
  String get automationCommandToggle => 'Toggle Switch';

  @override
  String automationCommandSetLevel(int level) {
    return 'Set Brightness: $level%';
  }

  @override
  String automationCommandSetMode(String mode) {
    return 'Set Mode: $mode';
  }

  @override
  String automationConditionExpectedValue(String value) {
    return 'Expected Value: $value';
  }

  @override
  String get automationSensorTemperature => 'Temperature';

  @override
  String get automationSensorHumidity => 'Humidity';

  @override
  String get automationSensorLightLevel => 'Light Level';

  @override
  String get automationSensorMotion => 'Motion Detection';

  @override
  String automationDelayMs(int ms) {
    return '${ms}ms';
  }

  @override
  String get triggerEditorTitle => 'Add Trigger';

  @override
  String get triggerEditorTitleEdit => 'Edit Trigger';

  @override
  String get triggerEditorTypeLabel => 'Trigger Type';

  @override
  String get triggerTypeTime => 'Time Trigger';

  @override
  String get triggerTypeCron => 'Cron Expression';

  @override
  String get triggerTypeSensor => 'Sensor Threshold';

  @override
  String get triggerTimeLabel => 'Trigger Time';

  @override
  String get triggerTimeSelectButton => 'Select';

  @override
  String get triggerWeekdayLabel => 'Repeat Days';

  @override
  String get triggerWeekdayHint => 'Leave blank to trigger daily';

  @override
  String get triggerWeekdayMon => 'Mon';

  @override
  String get triggerWeekdayTue => 'Tue';

  @override
  String get triggerWeekdayWed => 'Wed';

  @override
  String get triggerWeekdayThu => 'Thu';

  @override
  String get triggerWeekdayFri => 'Fri';

  @override
  String get triggerWeekdaySat => 'Sat';

  @override
  String get triggerWeekdaySun => 'Sun';

  @override
  String get triggerQuickSelectWorkdays => 'Workdays';

  @override
  String get triggerQuickSelectWeekend => 'Weekend';

  @override
  String get triggerQuickSelectEveryDay => 'Daily';

  @override
  String get triggerCronLabel => 'Cron Expression';

  @override
  String get triggerCronHint => '*/30 * * * *';

  @override
  String get triggerCronHelp =>
      'Cron format: Minute Hour Day Month DayOfWeek\nExamples:\n• */30 * * * * - Every 30 minutes\n• 0 9 * * 1-5 - Workdays at 09:00\n• 0 0 * * * - Every day at midnight';

  @override
  String get triggerSensorSelectLabel => 'Select Sensor';

  @override
  String get triggerSensorKeyLabel => 'Sensor Property';

  @override
  String get triggerSensorKeyHint => 'temperature, humidity';

  @override
  String get triggerSensorOperatorLabel => 'Comparison Operator';

  @override
  String get triggerSensorOperatorGt => 'Greater than (>)';

  @override
  String get triggerSensorOperatorLt => 'Less than (<)';

  @override
  String get triggerSensorOperatorGte => 'Greater than or equal (>=)';

  @override
  String get triggerSensorOperatorLte => 'Less than or equal (<=)';

  @override
  String get triggerSensorOperatorEq => 'Equal (==)';

  @override
  String get triggerSensorThresholdLabel => 'Threshold';

  @override
  String get triggerErrorCronRequired => 'Please enter a Cron expression';

  @override
  String get triggerErrorSensorKeyRequired => 'Please enter a sensor property';

  @override
  String get triggerErrorThresholdInvalid => 'Please enter a valid threshold';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonAdd => 'Add';

  @override
  String get automationBasicInfoSection => 'Basic Information';

  @override
  String get automationNameLabel => 'Automation Name';

  @override
  String get automationNameHint => 'e.g. Good Morning';

  @override
  String get automationEnabledLabel => 'Enable';

  @override
  String get automationEnabledSubtitle => 'Enable this automation after saving';

  @override
  String get automationTriggersSection => 'Triggers';

  @override
  String get automationAddTriggerButton => 'Add Trigger';

  @override
  String get automationNoTriggersTitle => 'No Triggers';

  @override
  String get automationEditTooltip => 'Edit';

  @override
  String get automationDeleteTooltip => 'Delete';

  @override
  String get automationActionsSection => 'Actions';

  @override
  String get automationNoActionsTitle => 'No Actions';

  @override
  String get automationAddActionButton => 'Add Action';

  @override
  String get automationDetailTitle => 'Automation Details';

  @override
  String get automationDetailEditTooltip => 'Edit Automation';

  @override
  String get automationDetailDeleteTooltip => 'Delete Automation';

  @override
  String get automationDetailTriggersHeader => 'Triggers';

  @override
  String get automationDetailConditionsHeader => 'Conditions';

  @override
  String get automationDetailActionsHeader => 'Actions';

  @override
  String get automationDetailStatusEnabled => 'Enabled';

  @override
  String get automationDetailStatusDisabled => 'Disabled';

  @override
  String automationDetailConditionExpected(String value) {
    return 'Expected Value: $value';
  }

  @override
  String automationCommandSetBrightness(int level) {
    return 'Set Brightness: $level%';
  }

  @override
  String get automationCommandDefaultValue => 'N/A';

  @override
  String get sensorLightLevel => 'Light Level';

  @override
  String analytics_tooltip_deviceUsage(
    String deviceType,
    int count,
    double percentage,
  ) {
    return '$deviceType\n$count times ($percentage%)';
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
  String get analytics_deviceType_light => 'Light';

  @override
  String get analytics_deviceType_ac => 'Air Conditioner';

  @override
  String get analytics_deviceType_curtain => 'Curtain';

  @override
  String get analytics_deviceType_socket => 'Socket';

  @override
  String get analytics_deviceType_sensor => 'Sensor';

  @override
  String get analytics_room_livingRoom => 'Living Room';

  @override
  String get analytics_room_bedroom => 'Bedroom';

  @override
  String get analytics_room_kitchen => 'Kitchen';

  @override
  String get analytics_room_bathroom => 'Bathroom';

  @override
  String get analytics_room_study => 'Study';

  @override
  String get analytics_dateFormat_monthDay => 'M/d';

  @override
  String get sceneBrightnessHint => 'Brightness (0-100)';

  @override
  String get unitMilliseconds => 'ms';

  @override
  String get sceneActionDelayHint => 'Wait time after executing this action';

  @override
  String get cameraRecIndicator => 'REC';

  @override
  String get sceneSelectDevice => 'Select Device';

  @override
  String get sceneCommandType => 'Command Type';

  @override
  String get sceneCommandToggleShort => 'Toggle';

  @override
  String get sceneModeHint => 'e.g. heat, cool, auto';

  @override
  String get sceneDeviceIdHint => 'Enter Device ID';

  @override
  String get sceneDeviceIdRequired => 'Please enter Device ID';

  @override
  String get unitMs => 'ms';

  @override
  String sceneDeleteConfirmMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? This action cannot be undone.';
  }
}
