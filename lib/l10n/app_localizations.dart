import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('zh', 'TW'),
    Locale('zh'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'HomeFlow'**
  String get appName;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get info;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternet;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @settingsMenu.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsMenu;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get navScenes;

  /// No description provided for @navAutomations.
  ///
  /// In en, this message translates to:
  /// **'Automations'**
  String get navAutomations;

  /// No description provided for @navAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navAnalytics;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @homeWelcomeMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get homeWelcomeMorning;

  /// No description provided for @homeWelcomeAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get homeWelcomeAfternoon;

  /// No description provided for @homeWelcomeEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get homeWelcomeEvening;

  /// No description provided for @homeWelcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Smart Home Control Center'**
  String get homeWelcomeMessage;

  /// No description provided for @homeDeviceCount.
  ///
  /// In en, this message translates to:
  /// **'{count} devices'**
  String homeDeviceCount(int count);

  /// No description provided for @homeActiveDevices.
  ///
  /// In en, this message translates to:
  /// **'Active Devices'**
  String get homeActiveDevices;

  /// No description provided for @homeOfflineDevices.
  ///
  /// In en, this message translates to:
  /// **'Offline Devices'**
  String get homeOfflineDevices;

  /// No description provided for @homeOnlineDevices.
  ///
  /// In en, this message translates to:
  /// **'Online Devices'**
  String get homeOnlineDevices;

  /// No description provided for @homeQuickControl.
  ///
  /// In en, this message translates to:
  /// **'Quick Control'**
  String get homeQuickControl;

  /// No description provided for @homeRoomSummary.
  ///
  /// In en, this message translates to:
  /// **'Room Summary'**
  String get homeRoomSummary;

  /// No description provided for @homeDeviceSummary.
  ///
  /// In en, this message translates to:
  /// **'Device Summary'**
  String get homeDeviceSummary;

  /// No description provided for @homeRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get homeRecentActivity;

  /// No description provided for @homeNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No recent activity'**
  String get homeNoActivity;

  /// No description provided for @homeLoadingError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load home'**
  String get homeLoadingError;

  /// No description provided for @homeFetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching data...'**
  String get homeFetching;

  /// No description provided for @homeRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get homeRefresh;

  /// No description provided for @homeLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated at {time}'**
  String homeLastUpdated(String time);

  /// No description provided for @deviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deviceTitle;

  /// No description provided for @deviceBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get deviceBrightness;

  /// No description provided for @deviceTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get deviceTemperature;

  /// No description provided for @deviceMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get deviceMode;

  /// No description provided for @devicePower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get devicePower;

  /// No description provided for @deviceStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get deviceStatus;

  /// No description provided for @deviceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get deviceOnline;

  /// No description provided for @deviceOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get deviceOffline;

  /// No description provided for @deviceError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get deviceError;

  /// No description provided for @deviceOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get deviceOn;

  /// No description provided for @deviceOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get deviceOff;

  /// No description provided for @deviceControl.
  ///
  /// In en, this message translates to:
  /// **'Control'**
  String get deviceControl;

  /// No description provided for @deviceSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get deviceSettings;

  /// No description provided for @deviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get deviceInfo;

  /// No description provided for @deviceType.
  ///
  /// In en, this message translates to:
  /// **'Device Type'**
  String get deviceType;

  /// No description provided for @deviceName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get deviceName;

  /// No description provided for @deviceRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get deviceRoom;

  /// No description provided for @deviceLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen at {time}'**
  String deviceLastSeen(String time);

  /// No description provided for @deviceBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get deviceBattery;

  /// No description provided for @deviceSignal.
  ///
  /// In en, this message translates to:
  /// **'Signal Strength'**
  String get deviceSignal;

  /// No description provided for @deviceToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get deviceToggle;

  /// No description provided for @deviceToggleFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to toggle device'**
  String get deviceToggleFailed;

  /// No description provided for @deviceToggleSuccess.
  ///
  /// In en, this message translates to:
  /// **'Device toggled'**
  String get deviceToggleSuccess;

  /// No description provided for @deviceUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed'**
  String get deviceUpdateFailed;

  /// No description provided for @deviceUpdateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Update successful'**
  String get deviceUpdateSuccess;

  /// No description provided for @deviceConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get deviceConnecting;

  /// No description provided for @deviceDisconnecting.
  ///
  /// In en, this message translates to:
  /// **'Disconnecting...'**
  String get deviceDisconnecting;

  /// No description provided for @deviceWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get deviceWarning;

  /// No description provided for @deviceDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Device'**
  String get deviceDelete;

  /// No description provided for @deviceDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this device?'**
  String get deviceDeleteConfirm;

  /// No description provided for @deviceRetryConnection.
  ///
  /// In en, this message translates to:
  /// **'Retry Connection'**
  String get deviceRetryConnection;

  /// No description provided for @deviceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Device not found'**
  String get deviceNotFound;

  /// No description provided for @deviceBatteryLow.
  ///
  /// In en, this message translates to:
  /// **'Battery low'**
  String get deviceBatteryLow;

  /// No description provided for @deviceTypeLightBulb.
  ///
  /// In en, this message translates to:
  /// **'Light Bulb'**
  String get deviceTypeLightBulb;

  /// No description provided for @deviceTypeThermostat.
  ///
  /// In en, this message translates to:
  /// **'Thermostat'**
  String get deviceTypeThermostat;

  /// No description provided for @deviceTypeSensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor'**
  String get deviceTypeSensor;

  /// No description provided for @deviceTypeCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get deviceTypeCamera;

  /// No description provided for @deviceTypePlug.
  ///
  /// In en, this message translates to:
  /// **'Smart Plug'**
  String get deviceTypePlug;

  /// No description provided for @lightBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get lightBrightness;

  /// No description provided for @lightColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get lightColor;

  /// No description provided for @lightColorTemperature.
  ///
  /// In en, this message translates to:
  /// **'Color Temperature'**
  String get lightColorTemperature;

  /// No description provided for @lightWarm.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get lightWarm;

  /// No description provided for @lightCold.
  ///
  /// In en, this message translates to:
  /// **'Cold'**
  String get lightCold;

  /// No description provided for @lightScene.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get lightScene;

  /// No description provided for @lightOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get lightOn;

  /// No description provided for @lightOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get lightOff;

  /// No description provided for @lightToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get lightToggle;

  /// No description provided for @lightRgbMode.
  ///
  /// In en, this message translates to:
  /// **'RGB Mode'**
  String get lightRgbMode;

  /// No description provided for @thermostatTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get thermostatTemperature;

  /// No description provided for @thermostatTargetTemperature.
  ///
  /// In en, this message translates to:
  /// **'Target Temperature'**
  String get thermostatTargetTemperature;

  /// No description provided for @thermostatMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get thermostatMode;

  /// No description provided for @thermostatModeHeat.
  ///
  /// In en, this message translates to:
  /// **'Heat'**
  String get thermostatModeHeat;

  /// No description provided for @thermostatModeCool.
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get thermostatModeCool;

  /// No description provided for @thermostatModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get thermostatModeAuto;

  /// No description provided for @thermostatModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get thermostatModeOff;

  /// No description provided for @thermostatFanMode.
  ///
  /// In en, this message translates to:
  /// **'Fan Mode'**
  String get thermostatFanMode;

  /// No description provided for @thermostatFanAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get thermostatFanAuto;

  /// No description provided for @thermostatFanLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get thermostatFanLow;

  /// No description provided for @thermostatFanMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get thermostatFanMedium;

  /// No description provided for @thermostatFanHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get thermostatFanHigh;

  /// No description provided for @thermostatSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get thermostatSchedule;

  /// No description provided for @roomTitle.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get roomTitle;

  /// No description provided for @roomDetail.
  ///
  /// In en, this message translates to:
  /// **'Room Details'**
  String get roomDetail;

  /// No description provided for @roomDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get roomDevices;

  /// No description provided for @roomAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Room'**
  String get roomAdd;

  /// No description provided for @roomEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Room'**
  String get roomEdit;

  /// No description provided for @roomDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Room'**
  String get roomDelete;

  /// No description provided for @roomDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this room?'**
  String get roomDeleteConfirm;

  /// No description provided for @roomName.
  ///
  /// In en, this message translates to:
  /// **'Room Name'**
  String get roomName;

  /// No description provided for @roomDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get roomDescription;

  /// No description provided for @roomEmpty.
  ///
  /// In en, this message translates to:
  /// **'No devices'**
  String get roomEmpty;

  /// No description provided for @roomLoadingError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load room'**
  String get roomLoadingError;

  /// No description provided for @roomSaveError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save room'**
  String get roomSaveError;

  /// No description provided for @roomDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete room'**
  String get roomDeleteError;

  /// No description provided for @roomNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Room name is required'**
  String get roomNameRequired;

  /// No description provided for @roomCreated.
  ///
  /// In en, this message translates to:
  /// **'Room created'**
  String get roomCreated;

  /// No description provided for @sceneTitle.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get sceneTitle;

  /// No description provided for @sceneDetail.
  ///
  /// In en, this message translates to:
  /// **'Scene Details'**
  String get sceneDetail;

  /// No description provided for @sceneCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Scene'**
  String get sceneCreate;

  /// No description provided for @sceneEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Scene'**
  String get sceneEdit;

  /// No description provided for @sceneDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Scene'**
  String get sceneDelete;

  /// No description provided for @sceneDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this scene?'**
  String get sceneDeleteConfirm;

  /// No description provided for @sceneName.
  ///
  /// In en, this message translates to:
  /// **'Scene Name'**
  String get sceneName;

  /// No description provided for @sceneDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sceneDescription;

  /// No description provided for @sceneActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get sceneActions;

  /// No description provided for @sceneActionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} actions'**
  String sceneActionsCount(int count);

  /// No description provided for @sceneExecute.
  ///
  /// In en, this message translates to:
  /// **'Execute Scene'**
  String get sceneExecute;

  /// No description provided for @sceneExecuting.
  ///
  /// In en, this message translates to:
  /// **'Executing...'**
  String get sceneExecuting;

  /// No description provided for @sceneExecuted.
  ///
  /// In en, this message translates to:
  /// **'Scene executed'**
  String get sceneExecuted;

  /// No description provided for @sceneExecuteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to execute'**
  String get sceneExecuteFailed;

  /// No description provided for @sceneAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add Action'**
  String get sceneAddAction;

  /// No description provided for @sceneEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit Action'**
  String get sceneEditAction;

  /// No description provided for @sceneRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove Action'**
  String get sceneRemoveAction;

  /// No description provided for @sceneActionDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get sceneActionDevice;

  /// No description provided for @sceneActionCommand.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get sceneActionCommand;

  /// No description provided for @sceneActionDelay.
  ///
  /// In en, this message translates to:
  /// **'Delay (ms)'**
  String get sceneActionDelay;

  /// No description provided for @sceneEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scenes'**
  String get sceneEmpty;

  /// No description provided for @sceneLoadingError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load scenes'**
  String get sceneLoadingError;

  /// No description provided for @sceneSaveError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save scene'**
  String get sceneSaveError;

  /// No description provided for @sceneNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Scene name is required'**
  String get sceneNameRequired;

  /// No description provided for @sceneCreated.
  ///
  /// In en, this message translates to:
  /// **'Scene created'**
  String get sceneCreated;

  /// No description provided for @automationTitle.
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get automationTitle;

  /// No description provided for @automationDetail.
  ///
  /// In en, this message translates to:
  /// **'Automation Details'**
  String get automationDetail;

  /// No description provided for @automationCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Automation'**
  String get automationCreate;

  /// No description provided for @automationEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Automation'**
  String get automationEdit;

  /// No description provided for @automationDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Automation'**
  String get automationDelete;

  /// No description provided for @automationDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this automation?'**
  String get automationDeleteConfirm;

  /// No description provided for @automationName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get automationName;

  /// No description provided for @automationDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get automationDescription;

  /// No description provided for @automationEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get automationEnabled;

  /// No description provided for @automationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get automationDisabled;

  /// No description provided for @automationEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get automationEnable;

  /// No description provided for @automationDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get automationDisable;

  /// No description provided for @automationTrigger.
  ///
  /// In en, this message translates to:
  /// **'Trigger'**
  String get automationTrigger;

  /// No description provided for @automationCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get automationCondition;

  /// No description provided for @automationAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get automationAction;

  /// No description provided for @automationTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get automationTime;

  /// No description provided for @automationSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get automationSchedule;

  /// No description provided for @automationWeekday.
  ///
  /// In en, this message translates to:
  /// **'Weekday'**
  String get automationWeekday;

  /// No description provided for @automationSensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor'**
  String get automationSensor;

  /// No description provided for @automationSensorThreshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold'**
  String get automationSensorThreshold;

  /// No description provided for @automationAddTrigger.
  ///
  /// In en, this message translates to:
  /// **'Add Trigger'**
  String get automationAddTrigger;

  /// No description provided for @automationAddCondition.
  ///
  /// In en, this message translates to:
  /// **'Add Condition'**
  String get automationAddCondition;

  /// No description provided for @automationAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add Action'**
  String get automationAddAction;

  /// No description provided for @automationEmpty.
  ///
  /// In en, this message translates to:
  /// **'No automations'**
  String get automationEmpty;

  /// No description provided for @automationLoadingError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load automations'**
  String get automationLoadingError;

  /// No description provided for @automationSaveError.
  ///
  /// In en, this message translates to:
  /// **'Failed to save automation'**
  String get automationSaveError;

  /// No description provided for @automationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter automation name'**
  String get automationNameRequired;

  /// No description provided for @automationCreated.
  ///
  /// In en, this message translates to:
  /// **'Automation created'**
  String get automationCreated;

  /// No description provided for @automationNextRun.
  ///
  /// In en, this message translates to:
  /// **'Next run at {time}'**
  String automationNextRun(String time);

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get analyticsOverview;

  /// No description provided for @analyticsEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy Usage'**
  String get analyticsEnergy;

  /// No description provided for @analyticsEnergyUsage.
  ///
  /// In en, this message translates to:
  /// **'Power Consumption'**
  String get analyticsEnergyUsage;

  /// No description provided for @analyticsEnergyTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get analyticsEnergyTrend;

  /// No description provided for @analyticsDeviceUsage.
  ///
  /// In en, this message translates to:
  /// **'Device Usage'**
  String get analyticsDeviceUsage;

  /// No description provided for @analyticsDeviceUsageHours.
  ///
  /// In en, this message translates to:
  /// **'Usage Hours'**
  String get analyticsDeviceUsageHours;

  /// No description provided for @analyticsTodayUsage.
  ///
  /// In en, this message translates to:
  /// **'Today Usage'**
  String get analyticsTodayUsage;

  /// No description provided for @analyticsWeeklyUsage.
  ///
  /// In en, this message translates to:
  /// **'Weekly Usage'**
  String get analyticsWeeklyUsage;

  /// No description provided for @analyticsMonthlyUsage.
  ///
  /// In en, this message translates to:
  /// **'Monthly Usage'**
  String get analyticsMonthlyUsage;

  /// No description provided for @analyticsTimeRange.
  ///
  /// In en, this message translates to:
  /// **'Time Range'**
  String get analyticsTimeRange;

  /// No description provided for @analyticsSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get analyticsSelectDate;

  /// No description provided for @analyticsSelectRange.
  ///
  /// In en, this message translates to:
  /// **'Select Range'**
  String get analyticsSelectRange;

  /// No description provided for @analyticsNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get analyticsNoData;

  /// No description provided for @analyticsLoadingError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load analytics'**
  String get analyticsLoadingError;

  /// No description provided for @analyticsExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get analyticsExport;

  /// No description provided for @analyticsChart.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get analyticsChart;

  /// No description provided for @analyticsList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get analyticsList;

  /// No description provided for @analyticsCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get analyticsCost;

  /// No description provided for @analyticsSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get analyticsSavings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Account Information'**
  String get settingsProfile;

  /// No description provided for @settingsProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'View your account details'**
  String get settingsProfileDescription;

  /// No description provided for @settingsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get settingsEmail;

  /// No description provided for @settingsPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get settingsPassword;

  /// No description provided for @settingsChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get settingsChangePassword;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get settingsNotificationEnabled;

  /// No description provided for @settingsNotificationDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive notifications from HomeFlow'**
  String get settingsNotificationDescription;

  /// No description provided for @settingsNotificationDeviceStatus.
  ///
  /// In en, this message translates to:
  /// **'Device Status Change'**
  String get settingsNotificationDeviceStatus;

  /// No description provided for @settingsNotificationDeviceAlerts.
  ///
  /// In en, this message translates to:
  /// **'Device Alerts'**
  String get settingsNotificationDeviceAlerts;

  /// No description provided for @settingsNotificationAutomationTriggered.
  ///
  /// In en, this message translates to:
  /// **'Automation Triggered'**
  String get settingsNotificationAutomationTriggered;

  /// No description provided for @settingsNotificationAutomationAlerts.
  ///
  /// In en, this message translates to:
  /// **'Automation Alerts'**
  String get settingsNotificationAutomationAlerts;

  /// No description provided for @settingsNotificationSceneExecuted.
  ///
  /// In en, this message translates to:
  /// **'Scene Executed'**
  String get settingsNotificationSceneExecuted;

  /// No description provided for @settingsNotificationEnergyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Energy Alerts'**
  String get settingsNotificationEnergyAlerts;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get settingsThemeLight;

  /// No description provided for @settingsDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get settingsDark;

  /// No description provided for @settingsAutoTheme.
  ///
  /// In en, this message translates to:
  /// **'Follow System'**
  String get settingsAutoTheme;

  /// No description provided for @settingsAutoThemeDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically switch based on system settings'**
  String get settingsAutoThemeDescription;

  /// No description provided for @settingsThemeLightDescription.
  ///
  /// In en, this message translates to:
  /// **'Always use light theme'**
  String get settingsThemeLightDescription;

  /// No description provided for @settingsThemeDarkDescription.
  ///
  /// In en, this message translates to:
  /// **'Always use dark theme'**
  String get settingsThemeDarkDescription;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsLanguageSystemDefault;

  /// No description provided for @settingsLanguageZhTW.
  ///
  /// In en, this message translates to:
  /// **'繁體中文'**
  String get settingsLanguageZhTW;

  /// No description provided for @settingsLanguageEnUS.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnUS;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About HomeFlow'**
  String get settingsAbout;

  /// No description provided for @settingsAboutFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features:'**
  String get settingsAboutFeatures;

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get settingsAppVersion;

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get settingsLogout;

  /// No description provided for @settingsLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get settingsLogoutConfirm;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get settingsTerms;

  /// No description provided for @settingsClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get settingsClearCache;

  /// No description provided for @settingsClearCacheConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear all cache?'**
  String get settingsClearCacheConfirm;

  /// No description provided for @settingsCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get settingsCacheCleared;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your internet connection'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timeout. Please try again'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized. Please login again'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Access forbidden'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Requested resource not found'**
  String get errorNotFound;

  /// No description provided for @errorServerError.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try later'**
  String get errorServerError;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown error occurred'**
  String get errorUnknown;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Validation failed'**
  String get errorValidation;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password too short (at least 8 characters)'**
  String get errorPasswordTooShort;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get errorPasswordMismatch;

  /// No description provided for @errorFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get errorFieldRequired;

  /// No description provided for @errorDeviceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Device not found'**
  String get errorDeviceNotFound;

  /// No description provided for @errorRoomNotFound.
  ///
  /// In en, this message translates to:
  /// **'Room not found'**
  String get errorRoomNotFound;

  /// No description provided for @errorSceneNotFound.
  ///
  /// In en, this message translates to:
  /// **'Scene not found'**
  String get errorSceneNotFound;

  /// No description provided for @errorAutomationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Automation not found'**
  String get errorAutomationNotFound;

  /// No description provided for @errorDuplicateName.
  ///
  /// In en, this message translates to:
  /// **'Name already exists'**
  String get errorDuplicateName;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'Device offline'**
  String get errorOffline;

  /// No description provided for @errorConnectionLost.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get errorConnectionLost;

  /// No description provided for @errorRetrying.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting...'**
  String get errorRetrying;

  /// No description provided for @errorDataNotFound.
  ///
  /// In en, this message translates to:
  /// **'Data not found'**
  String get errorDataNotFound;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get errorPermissionDenied;

  /// No description provided for @errorSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again'**
  String get errorSomethingWentWrong;

  /// No description provided for @errorTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again'**
  String get errorTryAgain;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get authRegister;

  /// No description provided for @authLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get authLogout;

  /// No description provided for @authUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsername;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authPasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authPasswordConfirm;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get authRememberMe;

  /// No description provided for @authLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get authLoginFailed;

  /// No description provided for @authRegisterFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed'**
  String get authRegisterFailed;

  /// No description provided for @authLoggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in...'**
  String get authLoggingIn;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account'**
  String get authNoAccount;

  /// No description provided for @authCreateOne.
  ///
  /// In en, this message translates to:
  /// **'Create one'**
  String get authCreateOne;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// No description provided for @dateTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dateTomorrow;

  /// No description provided for @dateJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get dateJustNow;

  /// No description provided for @dateMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes ago'**
  String dateMinutesAgo(int minutes);

  /// No description provided for @dateHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours ago'**
  String dateHoursAgo(int hours);

  /// No description provided for @dateDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String dateDaysAgo(int days);

  /// No description provided for @dateMonthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{months} months ago'**
  String dateMonthsAgo(int months);

  /// No description provided for @dateYearsAgo.
  ///
  /// In en, this message translates to:
  /// **'{years} years ago'**
  String dateYearsAgo(int years);

  /// No description provided for @settingsAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutTitle;

  /// No description provided for @settingsAboutDescription.
  ///
  /// In en, this message translates to:
  /// **'HomeFlow is a smart home control application for managing smart devices.'**
  String get settingsAboutDescription;

  /// No description provided for @settingsAboutFeatureDeviceControl.
  ///
  /// In en, this message translates to:
  /// **'Device Control & Monitoring'**
  String get settingsAboutFeatureDeviceControl;

  /// No description provided for @settingsAboutFeatureSceneAutomation.
  ///
  /// In en, this message translates to:
  /// **'Scene Automation'**
  String get settingsAboutFeatureSceneAutomation;

  /// No description provided for @settingsAboutFeatureEnergyAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Energy Usage Analytics'**
  String get settingsAboutFeatureEnergyAnalytics;

  /// No description provided for @settingsAboutFeatureRealTimeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Real-time Notifications'**
  String get settingsAboutFeatureRealTimeNotifications;

  /// No description provided for @settingsTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTermsTitle;

  /// No description provided for @settingsTermsServiceDescription.
  ///
  /// In en, this message translates to:
  /// **'Service Description'**
  String get settingsTermsServiceDescription;

  /// No description provided for @settingsTermsServiceDescriptionContent.
  ///
  /// In en, this message translates to:
  /// **'HomeFlow provides smart home device control and management services.'**
  String get settingsTermsServiceDescriptionContent;

  /// No description provided for @settingsTermsUsageTerms.
  ///
  /// In en, this message translates to:
  /// **'Usage Terms'**
  String get settingsTermsUsageTerms;

  /// No description provided for @settingsTermsUsageTermsContent.
  ///
  /// In en, this message translates to:
  /// **'Users must comply with applicable laws and must not use the service for illegal purposes.'**
  String get settingsTermsUsageTermsContent;

  /// No description provided for @settingsTermsDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get settingsTermsDisclaimer;

  /// No description provided for @settingsTermsDisclaimerContent.
  ///
  /// In en, this message translates to:
  /// **'The service is provided \"as is\" without any express or implied warranties.'**
  String get settingsTermsDisclaimerContent;

  /// No description provided for @settingsTermsModifications.
  ///
  /// In en, this message translates to:
  /// **'Modifications'**
  String get settingsTermsModifications;

  /// No description provided for @settingsTermsModificationsContent.
  ///
  /// In en, this message translates to:
  /// **'We reserve the right to modify these terms at any time.'**
  String get settingsTermsModificationsContent;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsPrivacyDataCollection.
  ///
  /// In en, this message translates to:
  /// **'Data Collection'**
  String get settingsPrivacyDataCollection;

  /// No description provided for @settingsPrivacyDataCollectionContent.
  ///
  /// In en, this message translates to:
  /// **'We only collect data necessary to provide the service.'**
  String get settingsPrivacyDataCollectionContent;

  /// No description provided for @settingsPrivacyDataUsage.
  ///
  /// In en, this message translates to:
  /// **'Data Usage'**
  String get settingsPrivacyDataUsage;

  /// No description provided for @settingsPrivacyDataUsageContent.
  ///
  /// In en, this message translates to:
  /// **'Your data will not be sold or shared with third parties.'**
  String get settingsPrivacyDataUsageContent;

  /// No description provided for @settingsPrivacyDataSecurity.
  ///
  /// In en, this message translates to:
  /// **'Data Security'**
  String get settingsPrivacyDataSecurity;

  /// No description provided for @settingsPrivacyDataSecurityContent.
  ///
  /// In en, this message translates to:
  /// **'We use industry-standard security measures to protect your data.'**
  String get settingsPrivacyDataSecurityContent;

  /// No description provided for @settingsPrivacyUserRights.
  ///
  /// In en, this message translates to:
  /// **'User Rights'**
  String get settingsPrivacyUserRights;

  /// No description provided for @settingsPrivacyUserRightsContent.
  ///
  /// In en, this message translates to:
  /// **'You have the right to request access, correction, or deletion of your personal data.'**
  String get settingsPrivacyUserRightsContent;

  /// No description provided for @settingsAccountType.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get settingsAccountType;

  /// No description provided for @settingsAccountTypeStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard User'**
  String get settingsAccountTypeStandard;

  /// No description provided for @settingsRegistrationDate.
  ///
  /// In en, this message translates to:
  /// **'Registration Date'**
  String get settingsRegistrationDate;

  /// No description provided for @settingsLanguageErrorLoading.
  ///
  /// In en, this message translates to:
  /// **'Failed to load language settings: {error}'**
  String settingsLanguageErrorLoading(String error);

  /// No description provided for @sceneListTitle.
  ///
  /// In en, this message translates to:
  /// **'Scene List'**
  String get sceneListTitle;

  /// No description provided for @sceneEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Scenes'**
  String get sceneEmptyTitle;

  /// No description provided for @sceneEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Create a scene to automatically execute a series of actions'**
  String get sceneEmptyDescription;

  /// No description provided for @sceneBasicInfo.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get sceneBasicInfo;

  /// No description provided for @sceneNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g.: Good Morning Mode'**
  String get sceneNameHint;

  /// No description provided for @sceneDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'A brief description of the scene'**
  String get sceneDescriptionHint;

  /// No description provided for @sceneAtLeastOneActionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one action'**
  String get sceneAtLeastOneActionRequired;

  /// No description provided for @sceneUpdated.
  ///
  /// In en, this message translates to:
  /// **'Scene updated'**
  String get sceneUpdated;

  /// No description provided for @sceneSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String sceneSaveFailed(String error);

  /// No description provided for @sceneCommandToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle Switch'**
  String get sceneCommandToggle;

  /// No description provided for @sceneCommandSetLevel.
  ///
  /// In en, this message translates to:
  /// **'Set brightness: {level}%'**
  String sceneCommandSetLevel(int level);

  /// No description provided for @sceneCommandSetMode.
  ///
  /// In en, this message translates to:
  /// **'Set mode: {mode}'**
  String sceneCommandSetMode(String mode);

  /// No description provided for @sceneExecuteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Scene executed successfully'**
  String get sceneExecuteSuccess;

  /// No description provided for @sceneDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Scene deleted'**
  String get sceneDeleteSuccess;

  /// No description provided for @sceneDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed'**
  String get sceneDeleteFailed;

  /// No description provided for @sceneNotFound.
  ///
  /// In en, this message translates to:
  /// **'Scene not found'**
  String get sceneNotFound;

  /// No description provided for @automationEnableAfterSave.
  ///
  /// In en, this message translates to:
  /// **'Enable immediately after saving this automation'**
  String get automationEnableAfterSave;

  /// No description provided for @automationAtLeastOneTrigger.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one trigger'**
  String get automationAtLeastOneTrigger;

  /// No description provided for @automationAtLeastOneAction.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one action'**
  String get automationAtLeastOneAction;

  /// No description provided for @automationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Automation updated'**
  String get automationUpdated;

  /// No description provided for @automationSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save automation: {error}'**
  String automationSaveFailed(String error);

  /// No description provided for @automationListTitle.
  ///
  /// In en, this message translates to:
  /// **'Automation List'**
  String get automationListTitle;

  /// No description provided for @automationEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Automations'**
  String get automationEmptyTitle;

  /// No description provided for @automationEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Set up automation rules to make your devices work automatically'**
  String get automationEmptyDescription;

  /// No description provided for @automationToggleSuccess.
  ///
  /// In en, this message translates to:
  /// **'Automation status updated'**
  String get automationToggleSuccess;

  /// No description provided for @deviceSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Device Settings'**
  String get deviceSettingsTitle;

  /// No description provided for @deviceNameUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update device name'**
  String get deviceNameUpdateFailed;

  /// No description provided for @deviceRoomUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update room assignment'**
  String get deviceRoomUpdateFailed;

  /// No description provided for @deviceSettingsName.
  ///
  /// In en, this message translates to:
  /// **'Device Name'**
  String get deviceSettingsName;

  /// No description provided for @deviceSettingsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter device name'**
  String get deviceSettingsNameHint;

  /// No description provided for @deviceSettingsRoom.
  ///
  /// In en, this message translates to:
  /// **'Room Assignment'**
  String get deviceSettingsRoom;

  /// No description provided for @deviceSettingsRoomUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get deviceSettingsRoomUnassigned;

  /// No description provided for @deviceSettingsInfo.
  ///
  /// In en, this message translates to:
  /// **'Device Information'**
  String get deviceSettingsInfo;

  /// No description provided for @deviceSettingsId.
  ///
  /// In en, this message translates to:
  /// **'Device ID'**
  String get deviceSettingsId;

  /// No description provided for @deviceSettingsType.
  ///
  /// In en, this message translates to:
  /// **'Device Type'**
  String get deviceSettingsType;

  /// No description provided for @deviceSettingsStatus.
  ///
  /// In en, this message translates to:
  /// **'Connection Status'**
  String get deviceSettingsStatus;

  /// No description provided for @deviceSettingsBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery Level'**
  String get deviceSettingsBattery;

  /// No description provided for @deviceSettingsLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get deviceSettingsLastSeen;

  /// No description provided for @deviceCameraRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get deviceCameraRecording;

  /// No description provided for @deviceCameraNotRecording.
  ///
  /// In en, this message translates to:
  /// **'Not Recording'**
  String get deviceCameraNotRecording;

  /// No description provided for @deviceCameraSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Snapshot'**
  String get deviceCameraSnapshot;

  /// No description provided for @deviceCameraFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get deviceCameraFullscreen;

  /// No description provided for @deviceSensorTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get deviceSensorTemperature;

  /// No description provided for @deviceSensorHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get deviceSensorHumidity;

  /// No description provided for @deviceSensorMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion Detection'**
  String get deviceSensorMotion;

  /// No description provided for @sensorDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Real-time Data'**
  String get sensorDataTitle;

  /// No description provided for @sensorTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get sensorTemperature;

  /// No description provided for @sensorHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get sensorHumidity;

  /// No description provided for @sensorPressure.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get sensorPressure;

  /// No description provided for @sensorMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion Detection'**
  String get sensorMotion;

  /// No description provided for @sensorDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected'**
  String get sensorDetected;

  /// No description provided for @sensorNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get sensorNone;

  /// No description provided for @sensorLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get sensorLight;

  /// No description provided for @sensorCO2.
  ///
  /// In en, this message translates to:
  /// **'CO2'**
  String get sensorCO2;

  /// No description provided for @sensorNoData.
  ///
  /// In en, this message translates to:
  /// **'No sensor data'**
  String get sensorNoData;

  /// No description provided for @sensorChartTitle.
  ///
  /// In en, this message translates to:
  /// **'24-Hour Trend'**
  String get sensorChartTitle;

  /// No description provided for @thermostatCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get thermostatCurrent;

  /// No description provided for @thermostatTarget.
  ///
  /// In en, this message translates to:
  /// **'Target Temperature'**
  String get thermostatTarget;

  /// No description provided for @thermostatEco.
  ///
  /// In en, this message translates to:
  /// **'Eco'**
  String get thermostatEco;

  /// No description provided for @thermostatComfort.
  ///
  /// In en, this message translates to:
  /// **'Comfort'**
  String get thermostatComfort;

  /// No description provided for @thermostatWarm.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get thermostatWarm;

  /// No description provided for @plugOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get plugOn;

  /// No description provided for @plugOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get plugOff;

  /// No description provided for @plugCurrentPower.
  ///
  /// In en, this message translates to:
  /// **'Current Power'**
  String get plugCurrentPower;

  /// No description provided for @plugTotalEnergy.
  ///
  /// In en, this message translates to:
  /// **'Total Energy'**
  String get plugTotalEnergy;

  /// No description provided for @plugNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No schedule set'**
  String get plugNoSchedule;

  /// No description provided for @plugScheduleSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get plugScheduleSet;

  /// No description provided for @plugNextSchedule.
  ///
  /// In en, this message translates to:
  /// **'Next Schedule'**
  String get plugNextSchedule;

  /// No description provided for @cameraLivePreview.
  ///
  /// In en, this message translates to:
  /// **'Live Preview'**
  String get cameraLivePreview;

  /// No description provided for @cameraOffline.
  ///
  /// In en, this message translates to:
  /// **'Camera Offline'**
  String get cameraOffline;

  /// No description provided for @cameraPreviewDeveloping.
  ///
  /// In en, this message translates to:
  /// **'(Preview feature under development)'**
  String get cameraPreviewDeveloping;

  /// No description provided for @cameraCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Please check camera connection'**
  String get cameraCheckConnection;

  /// No description provided for @cameraStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Start Recording'**
  String get cameraStartRecording;

  /// No description provided for @cameraStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop Recording'**
  String get cameraStopRecording;

  /// No description provided for @cameraSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get cameraSnapshot;

  /// No description provided for @cameraFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get cameraFullscreen;

  /// No description provided for @cameraInfo.
  ///
  /// In en, this message translates to:
  /// **'Camera Information'**
  String get cameraInfo;

  /// No description provided for @cameraResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get cameraResolution;

  /// No description provided for @cameraNightVision.
  ///
  /// In en, this message translates to:
  /// **'Night Vision'**
  String get cameraNightVision;

  /// No description provided for @cameraOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get cameraOn;

  /// No description provided for @cameraOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get cameraOff;

  /// No description provided for @cameraMotionDetection.
  ///
  /// In en, this message translates to:
  /// **'Motion Detection'**
  String get cameraMotionDetection;

  /// No description provided for @cameraStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get cameraStorage;

  /// No description provided for @homeRoomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get homeRoomsTitle;

  /// No description provided for @homeDeviceTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Devices'**
  String get homeDeviceTotal;

  /// No description provided for @homeDeviceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get homeDeviceOnline;

  /// No description provided for @homeDeviceActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get homeDeviceActive;

  /// No description provided for @homeDeviceShort.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get homeDeviceShort;

  /// No description provided for @homeDeviceOnlineShort.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get homeDeviceOnlineShort;

  /// No description provided for @homeDeviceActiveShort.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get homeDeviceActiveShort;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get greetingMorning;

  /// No description provided for @greetingNoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get greetingNoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get greetingEvening;

  /// No description provided for @analyticsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get analyticsRefresh;

  /// No description provided for @dateRangeLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get dateRangeLast7Days;

  /// No description provided for @dateRangeLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get dateRangeLast30Days;

  /// No description provided for @dateRangeLast90Days.
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get dateRangeLast90Days;

  /// No description provided for @analyticsEnergyTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Energy Usage Trend'**
  String get analyticsEnergyTrendTitle;

  /// No description provided for @analyticsEnergyUnit.
  ///
  /// In en, this message translates to:
  /// **'kWh'**
  String get analyticsEnergyUnit;

  /// No description provided for @analyticsDeviceUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Device Usage Statistics'**
  String get analyticsDeviceUsageTitle;

  /// No description provided for @analyticsDeviceUsageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Usage Count'**
  String get analyticsDeviceUsageSubtitle;

  /// No description provided for @analyticsRoomActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Room Activity Statistics'**
  String get analyticsRoomActivityTitle;

  /// No description provided for @analyticsTotalEnergyUsage.
  ///
  /// In en, this message translates to:
  /// **'Total Energy Usage'**
  String get analyticsTotalEnergyUsage;

  /// No description provided for @analyticsDailyAverageUsage.
  ///
  /// In en, this message translates to:
  /// **'Daily Average Usage'**
  String get analyticsDailyAverageUsage;

  /// No description provided for @analyticsMostActiveDevice.
  ///
  /// In en, this message translates to:
  /// **'Most Active Device'**
  String get analyticsMostActiveDevice;

  /// No description provided for @analyticsMostActiveRoom.
  ///
  /// In en, this message translates to:
  /// **'Most Active Room'**
  String get analyticsMostActiveRoom;

  /// No description provided for @analyticsComparedToPreviousPeriod.
  ///
  /// In en, this message translates to:
  /// **' compared to previous period'**
  String get analyticsComparedToPreviousPeriod;

  /// No description provided for @chartNoData.
  ///
  /// In en, this message translates to:
  /// **'No Data'**
  String get chartNoData;

  /// No description provided for @roomDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Room Details'**
  String get roomDetailTitle;

  /// No description provided for @roomDeviceCountPlural.
  ///
  /// In en, this message translates to:
  /// **'{count} devices'**
  String roomDeviceCountPlural(int count);

  /// No description provided for @roomActiveDevices.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get roomActiveDevices;

  /// No description provided for @roomOfflineDevices.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get roomOfflineDevices;

  /// No description provided for @roomTotalDevices.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get roomTotalDevices;

  /// No description provided for @roomDeviceStatusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get roomDeviceStatusOnline;

  /// No description provided for @roomDeviceStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get roomDeviceStatusOffline;

  /// No description provided for @roomDeviceStatusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get roomDeviceStatusError;

  /// No description provided for @roomDeviceStatusBrightnessOn.
  ///
  /// In en, this message translates to:
  /// **'On · {brightness}%'**
  String roomDeviceStatusBrightnessOn(int brightness);

  /// No description provided for @roomDeviceStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get roomDeviceStatusOff;

  /// No description provided for @roomDeviceStatusTemperature.
  ///
  /// In en, this message translates to:
  /// **'{temperature}°C'**
  String roomDeviceStatusTemperature(int temperature);

  /// No description provided for @roomDeviceStatusRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get roomDeviceStatusRecording;

  /// No description provided for @roomDeviceStatusStandby.
  ///
  /// In en, this message translates to:
  /// **'Standby'**
  String get roomDeviceStatusStandby;

  /// No description provided for @roomDeviceStatusReading.
  ///
  /// In en, this message translates to:
  /// **'Reading...'**
  String get roomDeviceStatusReading;

  /// No description provided for @roomEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Devices in This Room'**
  String get roomEmptyTitle;

  /// No description provided for @roomEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'You can add devices to this room from settings'**
  String get roomEmptyDescription;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Home Control Center'**
  String get appSubtitle;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get loginWelcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please log in to your account'**
  String get loginSubtitle;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get loginEmailHint;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginEmailValidationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get loginEmailValidationRequired;

  /// No description provided for @loginEmailValidationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email format'**
  String get loginEmailValidationInvalid;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @loginPasswordValidationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get loginPasswordValidationRequired;

  /// No description provided for @loginPasswordValidationTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get loginPasswordValidationTooShort;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get authErrorPasswordRequired;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed, please try again later'**
  String get authErrorLoginFailed;

  /// No description provided for @splashInitializationFailed.
  ///
  /// In en, this message translates to:
  /// **'Initialization Failed'**
  String get splashInitializationFailed;

  /// No description provided for @automationTriggerTypeTime.
  ///
  /// In en, this message translates to:
  /// **'Time Trigger'**
  String get automationTriggerTypeTime;

  /// No description provided for @automationTriggerTypeCron.
  ///
  /// In en, this message translates to:
  /// **'Cron Trigger'**
  String get automationTriggerTypeCron;

  /// No description provided for @automationTriggerTypeSensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor Trigger'**
  String get automationTriggerTypeSensor;

  /// No description provided for @automationWeekdayEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every Day'**
  String get automationWeekdayEveryDay;

  /// No description provided for @automationWeekdayWorkdays.
  ///
  /// In en, this message translates to:
  /// **'Workdays'**
  String get automationWeekdayWorkdays;

  /// No description provided for @automationWeekdayWeekend.
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get automationWeekdayWeekend;

  /// No description provided for @automationWeekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get automationWeekdayMonday;

  /// No description provided for @automationWeekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get automationWeekdayTuesday;

  /// No description provided for @automationWeekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get automationWeekdayWednesday;

  /// No description provided for @automationWeekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get automationWeekdayThursday;

  /// No description provided for @automationWeekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get automationWeekdayFriday;

  /// No description provided for @automationWeekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get automationWeekdaySaturday;

  /// No description provided for @automationWeekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get automationWeekdaySunday;

  /// No description provided for @automationActionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} actions'**
  String automationActionsCount(int count);

  /// No description provided for @automationConditionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} conditions'**
  String automationConditionsCount(int count);

  /// No description provided for @automationTriggersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} triggers'**
  String automationTriggersCount(int count);

  /// No description provided for @automationNoTrigger.
  ///
  /// In en, this message translates to:
  /// **'No Trigger'**
  String get automationNoTrigger;

  /// No description provided for @automationDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This action cannot be undone.'**
  String automationDeleteConfirmMessage(String name);

  /// No description provided for @automationCommandToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle Switch'**
  String get automationCommandToggle;

  /// No description provided for @automationCommandSetLevel.
  ///
  /// In en, this message translates to:
  /// **'Set Brightness: {level}%'**
  String automationCommandSetLevel(int level);

  /// No description provided for @automationCommandSetMode.
  ///
  /// In en, this message translates to:
  /// **'Set Mode: {mode}'**
  String automationCommandSetMode(String mode);

  /// No description provided for @automationConditionExpectedValue.
  ///
  /// In en, this message translates to:
  /// **'Expected Value: {value}'**
  String automationConditionExpectedValue(String value);

  /// No description provided for @automationSensorTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get automationSensorTemperature;

  /// No description provided for @automationSensorHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get automationSensorHumidity;

  /// No description provided for @automationSensorLightLevel.
  ///
  /// In en, this message translates to:
  /// **'Light Level'**
  String get automationSensorLightLevel;

  /// No description provided for @automationSensorMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion Detection'**
  String get automationSensorMotion;

  /// No description provided for @automationDelayMs.
  ///
  /// In en, this message translates to:
  /// **'{ms}ms'**
  String automationDelayMs(int ms);

  /// No description provided for @triggerEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Trigger'**
  String get triggerEditorTitle;

  /// No description provided for @triggerEditorTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Trigger'**
  String get triggerEditorTitleEdit;

  /// No description provided for @triggerEditorTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Trigger Type'**
  String get triggerEditorTypeLabel;

  /// No description provided for @triggerTypeTime.
  ///
  /// In en, this message translates to:
  /// **'Time Trigger'**
  String get triggerTypeTime;

  /// No description provided for @triggerTypeCron.
  ///
  /// In en, this message translates to:
  /// **'Cron Expression'**
  String get triggerTypeCron;

  /// No description provided for @triggerTypeSensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor Threshold'**
  String get triggerTypeSensor;

  /// No description provided for @triggerTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Trigger Time'**
  String get triggerTimeLabel;

  /// No description provided for @triggerTimeSelectButton.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get triggerTimeSelectButton;

  /// No description provided for @triggerWeekdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat Days'**
  String get triggerWeekdayLabel;

  /// No description provided for @triggerWeekdayHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to trigger daily'**
  String get triggerWeekdayHint;

  /// No description provided for @triggerWeekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get triggerWeekdayMon;

  /// No description provided for @triggerWeekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get triggerWeekdayTue;

  /// No description provided for @triggerWeekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get triggerWeekdayWed;

  /// No description provided for @triggerWeekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get triggerWeekdayThu;

  /// No description provided for @triggerWeekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get triggerWeekdayFri;

  /// No description provided for @triggerWeekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get triggerWeekdaySat;

  /// No description provided for @triggerWeekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get triggerWeekdaySun;

  /// No description provided for @triggerQuickSelectWorkdays.
  ///
  /// In en, this message translates to:
  /// **'Workdays'**
  String get triggerQuickSelectWorkdays;

  /// No description provided for @triggerQuickSelectWeekend.
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get triggerQuickSelectWeekend;

  /// No description provided for @triggerQuickSelectEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get triggerQuickSelectEveryDay;

  /// No description provided for @triggerCronLabel.
  ///
  /// In en, this message translates to:
  /// **'Cron Expression'**
  String get triggerCronLabel;

  /// No description provided for @triggerCronHint.
  ///
  /// In en, this message translates to:
  /// **'*/30 * * * *'**
  String get triggerCronHint;

  /// No description provided for @triggerCronHelp.
  ///
  /// In en, this message translates to:
  /// **'Cron format: Minute Hour Day Month DayOfWeek\nExamples:\n• */30 * * * * - Every 30 minutes\n• 0 9 * * 1-5 - Workdays at 09:00\n• 0 0 * * * - Every day at midnight'**
  String get triggerCronHelp;

  /// No description provided for @triggerSensorSelectLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Sensor'**
  String get triggerSensorSelectLabel;

  /// No description provided for @triggerSensorKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Sensor Property'**
  String get triggerSensorKeyLabel;

  /// No description provided for @triggerSensorKeyHint.
  ///
  /// In en, this message translates to:
  /// **'temperature, humidity'**
  String get triggerSensorKeyHint;

  /// No description provided for @triggerSensorOperatorLabel.
  ///
  /// In en, this message translates to:
  /// **'Comparison Operator'**
  String get triggerSensorOperatorLabel;

  /// No description provided for @triggerSensorOperatorGt.
  ///
  /// In en, this message translates to:
  /// **'Greater than (>)'**
  String get triggerSensorOperatorGt;

  /// No description provided for @triggerSensorOperatorLt.
  ///
  /// In en, this message translates to:
  /// **'Less than (<)'**
  String get triggerSensorOperatorLt;

  /// No description provided for @triggerSensorOperatorGte.
  ///
  /// In en, this message translates to:
  /// **'Greater than or equal (>=)'**
  String get triggerSensorOperatorGte;

  /// No description provided for @triggerSensorOperatorLte.
  ///
  /// In en, this message translates to:
  /// **'Less than or equal (<=)'**
  String get triggerSensorOperatorLte;

  /// No description provided for @triggerSensorOperatorEq.
  ///
  /// In en, this message translates to:
  /// **'Equal (==)'**
  String get triggerSensorOperatorEq;

  /// No description provided for @triggerSensorThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Threshold'**
  String get triggerSensorThresholdLabel;

  /// No description provided for @triggerErrorCronRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a Cron expression'**
  String get triggerErrorCronRequired;

  /// No description provided for @triggerErrorSensorKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a sensor property'**
  String get triggerErrorSensorKeyRequired;

  /// No description provided for @triggerErrorThresholdInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid threshold'**
  String get triggerErrorThresholdInvalid;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @automationBasicInfoSection.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get automationBasicInfoSection;

  /// No description provided for @automationNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Automation Name'**
  String get automationNameLabel;

  /// No description provided for @automationNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Good Morning'**
  String get automationNameHint;

  /// No description provided for @automationEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get automationEnabledLabel;

  /// No description provided for @automationEnabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable this automation after saving'**
  String get automationEnabledSubtitle;

  /// No description provided for @automationTriggersSection.
  ///
  /// In en, this message translates to:
  /// **'Triggers'**
  String get automationTriggersSection;

  /// No description provided for @automationAddTriggerButton.
  ///
  /// In en, this message translates to:
  /// **'Add Trigger'**
  String get automationAddTriggerButton;

  /// No description provided for @automationNoTriggersTitle.
  ///
  /// In en, this message translates to:
  /// **'No Triggers'**
  String get automationNoTriggersTitle;

  /// No description provided for @automationEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get automationEditTooltip;

  /// No description provided for @automationDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get automationDeleteTooltip;

  /// No description provided for @automationActionsSection.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get automationActionsSection;

  /// No description provided for @automationNoActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Actions'**
  String get automationNoActionsTitle;

  /// No description provided for @automationAddActionButton.
  ///
  /// In en, this message translates to:
  /// **'Add Action'**
  String get automationAddActionButton;

  /// No description provided for @automationDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Automation Details'**
  String get automationDetailTitle;

  /// No description provided for @automationDetailEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit Automation'**
  String get automationDetailEditTooltip;

  /// No description provided for @automationDetailDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete Automation'**
  String get automationDetailDeleteTooltip;

  /// No description provided for @automationDetailTriggersHeader.
  ///
  /// In en, this message translates to:
  /// **'Triggers'**
  String get automationDetailTriggersHeader;

  /// No description provided for @automationDetailConditionsHeader.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get automationDetailConditionsHeader;

  /// No description provided for @automationDetailActionsHeader.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get automationDetailActionsHeader;

  /// No description provided for @automationDetailStatusEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get automationDetailStatusEnabled;

  /// No description provided for @automationDetailStatusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get automationDetailStatusDisabled;

  /// No description provided for @automationDetailConditionExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected Value: {value}'**
  String automationDetailConditionExpected(String value);

  /// No description provided for @automationCommandSetBrightness.
  ///
  /// In en, this message translates to:
  /// **'Set Brightness: {level}%'**
  String automationCommandSetBrightness(int level);

  /// No description provided for @automationCommandDefaultValue.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get automationCommandDefaultValue;

  /// No description provided for @sensorLightLevel.
  ///
  /// In en, this message translates to:
  /// **'Light Level'**
  String get sensorLightLevel;

  /// Device usage chart tooltip format
  ///
  /// In en, this message translates to:
  /// **'{deviceType}\n{count} times ({percentage}%)'**
  String analytics_tooltip_deviceUsage(
    String deviceType,
    int count,
    double percentage,
  );

  /// Energy usage chart tooltip format
  ///
  /// In en, this message translates to:
  /// **'{month}/{day}\n{usage} kWh'**
  String analytics_tooltip_energyUsage(int month, int day, double usage);

  /// Energy usage format
  ///
  /// In en, this message translates to:
  /// **'{value} kWh'**
  String analytics_energyFormat(double value);

  /// Percentage change format
  ///
  /// In en, this message translates to:
  /// **'{sign}{value}%'**
  String analytics_percentageChange(String sign, double value);

  /// Device type: Light
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get analytics_deviceType_light;

  /// Device type: Air Conditioner
  ///
  /// In en, this message translates to:
  /// **'Air Conditioner'**
  String get analytics_deviceType_ac;

  /// Device type: Curtain
  ///
  /// In en, this message translates to:
  /// **'Curtain'**
  String get analytics_deviceType_curtain;

  /// Device type: Socket
  ///
  /// In en, this message translates to:
  /// **'Socket'**
  String get analytics_deviceType_socket;

  /// Device type: Sensor
  ///
  /// In en, this message translates to:
  /// **'Sensor'**
  String get analytics_deviceType_sensor;

  /// Room name: Living Room
  ///
  /// In en, this message translates to:
  /// **'Living Room'**
  String get analytics_room_livingRoom;

  /// Room name: Bedroom
  ///
  /// In en, this message translates to:
  /// **'Bedroom'**
  String get analytics_room_bedroom;

  /// Room name: Kitchen
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get analytics_room_kitchen;

  /// Room name: Bathroom
  ///
  /// In en, this message translates to:
  /// **'Bathroom'**
  String get analytics_room_bathroom;

  /// Room name: Study
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get analytics_room_study;

  /// Date format: Month/Day
  ///
  /// In en, this message translates to:
  /// **'M/d'**
  String get analytics_dateFormat_monthDay;

  /// Brightness input hint text in scene action editor
  ///
  /// In en, this message translates to:
  /// **'Brightness (0-100)'**
  String get sceneBrightnessHint;

  /// Time unit: milliseconds
  ///
  /// In en, this message translates to:
  /// **'ms'**
  String get unitMilliseconds;

  /// Description text for scene action delay
  ///
  /// In en, this message translates to:
  /// **'Wait time after executing this action'**
  String get sceneActionDelayHint;

  /// Camera recording indicator text
  ///
  /// In en, this message translates to:
  /// **'REC'**
  String get cameraRecIndicator;

  /// Select device label in scene action editor
  ///
  /// In en, this message translates to:
  /// **'Select Device'**
  String get sceneSelectDevice;

  /// Command type label in scene action editor
  ///
  /// In en, this message translates to:
  /// **'Command Type'**
  String get sceneCommandType;

  /// Scene action command: Toggle (short version)
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get sceneCommandToggleShort;

  /// Mode input hint text in scene action editor
  ///
  /// In en, this message translates to:
  /// **'e.g. heat, cool, auto'**
  String get sceneModeHint;

  /// Device ID input hint text in scene action editor
  ///
  /// In en, this message translates to:
  /// **'Enter Device ID'**
  String get sceneDeviceIdHint;

  /// Device ID validation error message
  ///
  /// In en, this message translates to:
  /// **'Please enter Device ID'**
  String get sceneDeviceIdRequired;

  /// Time unit: milliseconds (abbreviation)
  ///
  /// In en, this message translates to:
  /// **'ms'**
  String get unitMs;

  /// Scene delete confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This action cannot be undone.'**
  String sceneDeleteConfirmMessage(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
