/// 領域層枚舉定義
///
/// 定義設備類型、連線狀態、指令類型、觸發器類型等枚舉值。
///
library;

/// 設備型態枚舉,定義智慧家庭系統支援的設備類型。
///
/// 每種設備類型有不同的屬性和控制方式:
/// - [light] 燈具,可控制開關、亮度 (brightness: 0-100)
/// - [thermostat] 恆溫器,可控制溫度 (temperature: 10-35 度)
/// - [sensor] 感測器,僅讀取資料,不可控制
/// - [camera] 攝影機,可控制錄影狀態
/// - [plug] 智慧插座,可控制開關
///
/// 範例:
/// ```dart
/// const device = Device(
///   id: '1',
///   name: '客廳主燈',
///   type: DeviceType.light,
///   properties: {'brightness': 80},
/// );
///
/// // 根據設備類型顯示不同控制介面
/// switch (device.type) {
///   case DeviceType.light:
///     return BrightnessSlider();
///   case DeviceType.thermostat:
///     return TemperatureControl();
///   case DeviceType.sensor:
///     return SensorReadout();
///   // ...
/// }
/// ```
enum DeviceType {
  /// 燈具,支援開關和亮度控制。
  light,

  /// 恆溫器,支援溫度設定。
  thermostat,

  /// 感測器,僅提供資料讀取。
  sensor,

  /// 攝影機,支援錄影控制。
  camera,

  /// 智慧插座,支援開關控制。
  plug,
}

/// 設備連線狀態枚舉,表示設備與系統的連接狀況。
///
/// - [online] 設備正常連線,可正常操作
/// - [offline] 設備離線,無法操作
/// - [error] 連線錯誤,可能需要重新配對或檢查網路
///
/// 範例:
/// ```dart
/// if (device.connectionStatus == ConnectionStatus.offline) {
///   throw ConnectivityException('設備離線,無法操作');
/// }
///
/// // 在 UI 中顯示不同的狀態圖示
/// Widget getStatusIcon(ConnectionStatus status) {
///   return switch (status) {
///     ConnectionStatus.online => Icon(Icons.check_circle, color: Colors.green),
///     ConnectionStatus.offline => Icon(Icons.cloud_off, color: Colors.grey),
///     ConnectionStatus.error => Icon(Icons.error, color: Colors.red),
///   };
/// }
/// ```
enum ConnectionStatus {
  /// 設備正常連線中。
  online,

  /// 設備離線。
  offline,

  /// 連線錯誤。
  error,
}

/// 場景與自動化可用的指令型態枚舉。
///
/// 定義場景動作 ([SceneAction]) 可以對設備執行的指令類型:
/// - [toggle] 切換設備開關狀態,不需額外參數
/// - [setLevel] 設定數值型參數 (如亮度、音量),需在 payload 中提供 'level' 鍵值
/// - [setMode] 設定模式 (如恆溫器的加熱/冷卻),需在 payload 中提供 'mode' 鍵值
///
/// 範例:
/// ```dart
/// // 切換燈光開關
/// const toggleAction = SceneAction(
///   deviceId: 'light-1',
///   command: CommandType.toggle,
///   payload: {}, // toggle 不需參數
/// );
///
/// // 設定亮度為 80%
/// const setLevelAction = SceneAction(
///   deviceId: 'light-1',
///   command: CommandType.setLevel,
///   payload: {'level': 80},
/// );
///
/// // 設定恆溫器為冷卻模式
/// const setModeAction = SceneAction(
///   deviceId: 'thermostat-1',
///   command: CommandType.setMode,
///   payload: {'mode': 'cool'},
/// );
/// ```
enum CommandType {
  /// 切換設備開關狀態 (開 ↔ 關)。
  toggle,

  /// 設定數值型參數,payload 必須包含 'level' 鍵。
  setLevel,

  /// 設定模式,payload 必須包含 'mode' 鍵。
  setMode,
}

/// 自動化觸發類型枚舉,定義自動化規則的觸發條件類型。
///
/// - [time] 固定時間觸發,使用 [TimeTrigger]
/// - [cron] Cron 表達式觸發,使用 [CronTrigger]
/// - [sensorThreshold] 感測器閾值觸發,使用 [SensorThresholdTrigger]
///
/// 注意: 此枚舉主要用於序列化/反序列化,實際觸發邏輯使用 [Trigger] sealed class。
///
/// 範例:
/// ```dart
/// // 每天早上 7:00 觸發
/// const timeTrigger = TimeTrigger(
///   timeOfDay: '07:00',
///   weekdays: [1, 2, 3, 4, 5], // 週一到週五
/// );
///
/// // 每 30 分鐘觸發一次 (Cron)
/// const cronTrigger = CronTrigger(
///   expression: '*/30 * * * *',
/// );
///
/// // 溫度超過 30 度觸發
/// const sensorTrigger = SensorThresholdTrigger(
///   sensorKey: 'temperature',
///   operator: '>',
///   value: 30,
/// );
/// ```
enum TriggerType {
  /// 固定時間觸發,配合 [TimeTrigger] 使用。
  time,

  /// Cron 表達式觸發,配合 [CronTrigger] 使用。
  cron,

  /// 感測器閾值觸發,配合 [SensorThresholdTrigger] 使用。
  sensorThreshold,
}
