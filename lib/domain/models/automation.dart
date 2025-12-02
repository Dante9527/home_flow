/// 自動化領域模型
///
/// 定義自動化觸發器（時間、Cron、感測器閾值）、條件、動作及排程邏輯。
///
library;

import 'package:meta/meta.dart';

import '../exceptions/domain_exception.dart';
import 'enums.dart';
import 'scene.dart';

/// Now 函數型態定義,用於測試時注入當前時間。
typedef Now = DateTime Function();

/// 自動化觸發器基礎類別,使用 sealed class 實現類型安全的窮舉。
///
/// 所有觸發器都必須繼承此類別。目前支援的觸發器類型:
/// - [TimeTrigger] 固定時間觸發
/// - [CronTrigger] Cron 表達式觸發
/// - [SensorThresholdTrigger] 感測器閾值觸發
///
/// 使用 sealed class 確保在 switch 語句中可以窮舉所有可能的觸發器類型。
@immutable
sealed class Trigger {
  /// 建立觸發器實例。
  ///
  /// 參數:
  /// - [type] 觸發器類型,用於序列化/反序列化
  const Trigger(this.type);

  /// 觸發器類型枚舉值。
  final TriggerType type;
}

/// 固定時間觸發器,在指定的時間點觸發自動化。
///
/// 支援兩種模式:
/// 1. **每日觸發**: [weekdays] 為空,每天指定時間觸發
/// 2. **特定星期觸發**: [weekdays] 指定星期幾,僅在這些日子觸發
///
/// 時間格式使用 24 小時制 "HH:mm",例如 "07:30", "18:45"。
/// 星期使用數字 1-7 表示週一到週日 (符合 [DateTime.weekday] 標準)。
///
/// 建構時會自動驗證:
/// - [timeOfDay] 格式必須為 5 個字元且包含 ":"
/// - [weekdays] 中的每個值必須在 1-7 之間
///
/// 範例:
/// ```dart
/// // 每天早上 7:00 觸發
/// final dailyTrigger = TimeTrigger(timeOfDay: '07:00');
///
/// // 僅在工作日 (週一到週五) 早上 8:30 觸發
/// final weekdayTrigger = TimeTrigger(
///   timeOfDay: '08:30',
///   weekdays: [1, 2, 3, 4, 5], // 週一到週五
/// );
///
/// // 週末 (週六、週日) 晚上 10:00 觸發
/// final weekendTrigger = TimeTrigger(
///   timeOfDay: '22:00',
///   weekdays: [6, 7], // 週六、週日
/// );
/// ```
final class TimeTrigger extends Trigger {
  /// 建立固定時間觸發器實例。
  ///
  /// 參數:
  /// - [timeOfDay] 觸發時間,24 小時制格式 "HH:mm",如 "07:30"
  /// - [weekdays] 觸發的星期列表,1-7 代表週一到週日。預設為空列表 (每日觸發)
  ///
  /// 拋出:
  /// - [ValidationException] 當 timeOfDay 格式不正確或 weekdays 包含無效值時
  ///
  /// 範例:
  /// ```dart
  /// // 每天早上 6:00
  /// final morning = TimeTrigger(timeOfDay: '06:00');
  ///
  /// // 週一、三、五晚上 8:00
  /// final mwf = TimeTrigger(
  ///   timeOfDay: '20:00',
  ///   weekdays: [1, 3, 5],
  /// );
  /// ```
  TimeTrigger({required this.timeOfDay, this.weekdays = const <int>[]})
    : super(TriggerType.time) {
    if (timeOfDay.length != 5 || !timeOfDay.contains(':')) {
      throw const ValidationException('timeOfDay 格式需為 HH:mm');
    }

    for (final day in weekdays) {
      if (day < 1 || day > 7) {
        throw const ValidationException('weekdays 需介於 1-7');
      }
    }
  }

  /// 觸發時間,24 小時制字串,格式為 "HH:mm"。
  ///
  /// 範例: "07:30", "18:45", "00:00"
  final String timeOfDay;

  /// 觸發的星期列表,1-7 代表週一到週日。
  ///
  /// - 空列表: 每天觸發
  /// - [1, 2, 3, 4, 5]: 僅工作日觸發
  /// - [6, 7]: 僅週末觸發
  ///
  /// 使用 [DateTime.weekday] 標準,1 = 週一, 7 = 週日。
  final List<int> weekdays;
}

/// Cron 表達式觸發器,使用標準 Cron 語法定義複雜的時間規則。
///
/// Cron 表達式支援靈活的時間定義,如:
/// - "0 */2 * * *" 每 2 小時整點觸發
/// - "30 9 * * 1-5" 工作日早上 9:30 觸發
/// - "0 0 1 * *" 每月 1 號午夜觸發
///
/// 注意: 實際的 Cron 表達式解析由 Data 層或後台服務處理,
/// Domain 層僅儲存表達式字串。
///
/// 建構時會自動驗證:
/// - [expression] 不可為空字串
///
/// 範例:
/// ```dart
/// // 每 30 分鐘觸發一次
/// final halfHourly = CronTrigger('*/30 * * * *');
///
/// // 工作日早上 9:00 觸發
/// final workdayMorning = CronTrigger('0 9 * * 1-5');
///
/// // 每天午夜 12:00 觸發
/// final midnight = CronTrigger('0 0 * * *');
/// ```
final class CronTrigger extends Trigger {
  /// 建立 Cron 表達式觸發器實例。
  ///
  /// 參數:
  /// - [expression] 標準 Cron 表達式字串,格式為 "分 時 日 月 星期"
  ///
  /// 拋出:
  /// - [ValidationException] 當 expression 為空字串時
  ///
  /// 範例:
  /// ```dart
  /// // 每 15 分鐘
  /// final trigger = CronTrigger('*/15 * * * *');
  /// ```
  CronTrigger(this.expression) : super(TriggerType.cron) {
    if (expression.isEmpty) {
      throw const ValidationException('Cron expression 不可為空');
    }
  }

  /// Cron 表達式字串。
  ///
  /// 格式: "分 時 日 月 星期" (標準 5 欄位 Cron 格式)
  /// 範例: "0 9 * * 1-5" (工作日早上 9:00)
  final String expression;
}

/// 感測器閾值觸發器,當感測器數值達到指定條件時觸發。
///
/// 支援各種比較運算子,如 ">", "<", ">=", "<=", "==" 等,
/// 當感測器的指定屬性值符合條件時,觸發自動化。
///
/// 建構時會自動驗證:
/// - [sensorKey] 不可為空字串
///
/// 範例:
/// ```dart
/// // 溫度超過 30 度時觸發
/// final heatAlert = SensorThresholdTrigger(
///   sensorKey: 'temperature',
///   operator: '>',
///   value: 30,
/// );
///
/// // 濕度低於 40% 時觸發
/// final dryAlert = SensorThresholdTrigger(
///   sensorKey: 'humidity',
///   operator: '<',
///   value: 40,
/// );
///
/// // 光線等於 0 (完全黑暗) 時觸發
/// final darkTrigger = SensorThresholdTrigger(
///   sensorKey: 'lightLevel',
///   operator: '==',
///   value: 0,
/// );
/// ```
final class SensorThresholdTrigger extends Trigger {
  /// 建立感測器閾值觸發器實例。
  ///
  /// 參數:
  /// - [sensorKey] 感測器屬性鍵名,如 'temperature', 'humidity'
  /// - [operator] 比較運算子,如 ">", "<", ">=", "<=", "=="
  /// - [value] 閾值,當感測器值與此值比較符合運算子條件時觸發
  ///
  /// 拋出:
  /// - [ValidationException] 當 sensorKey 為空字串時
  ///
  /// 範例:
  /// ```dart
  /// final trigger = SensorThresholdTrigger(
  ///   sensorKey: 'temperature',
  ///   operator: '>=',
  ///   value: 28,
  /// );
  /// ```
  SensorThresholdTrigger({
    required this.sensorKey,
    required this.operator,
    required this.value,
  }) : super(TriggerType.sensorThreshold) {
    if (sensorKey.isEmpty) {
      throw const ValidationException('sensorKey 不可為空');
    }
  }

  /// 感測器屬性鍵名。
  ///
  /// 對應 Device.properties 中的鍵,如 'temperature', 'humidity', 'lightLevel'。
  final String sensorKey;

  /// 比較運算子字串。
  ///
  /// 常見值: ">", "<", ">=", "<=", "==", "!="
  final String operator;

  /// 比較的閾值。
  final num value;
}

/// 自動化條件,用於進一步過濾觸發器的執行。
///
/// 條件允許在觸發器啟動後,額外檢查其他狀態,只有條件也滿足時才執行動作。
/// 例如: 時間觸發器在早上 7:00 啟動,但條件檢查 "今天是否為工作日"。
///
/// 此為簡化實作,使用 key/value 比對方式。
///
/// 範例:
/// ```dart
/// // 檢查天氣是否為晴天
/// const weatherCondition = Condition(key: 'weather', expected: 'sunny');
///
/// // 檢查使用者是否在家
/// const homeCondition = Condition(key: 'userAtHome', expected: true);
/// ```
@immutable
class Condition {
  /// 建立條件實例。
  ///
  /// 參數:
  /// - [key] 條件鍵名,用於查找對應的狀態值
  /// - [expected] 預期值,當實際值等於此值時條件滿足
  const Condition({required this.key, required this.expected});

  /// 條件鍵名。
  final String key;

  /// 預期值,用於比對實際狀態。
  final Object? expected;
}

/// 自動化動作型態別名,重用場景動作模型。
///
/// 自動化的動作與場景的動作完全相同,都是 [SceneAction],
/// 包含設備 ID、指令類型、參數等。
typedef AutomationAction = SceneAction;

/// 自動化規則,定義觸發器、條件與動作的組合。
///
/// 自動化是智慧家庭的核心功能,允許系統根據特定觸發條件自動執行一系列動作。
/// 每個自動化必須包含:
/// - 至少一個觸發器 ([Trigger])
/// - 至少一個動作 ([AutomationAction])
/// - 可選的額外條件 ([Condition])
///
/// 執行流程:
/// 1. 觸發器啟動 (時間到達/感測器閾值)
/// 2. 檢查額外條件 (可選)
/// 3. 執行所有動作
///
/// 支援的觸發器類型:
/// - [TimeTrigger]: 固定時間或特定星期觸發
/// - [CronTrigger]: 使用 Cron 表達式定義複雜時間規則
/// - [SensorThresholdTrigger]: 感測器數值達到閾值時觸發
///
/// 範例:
/// ```dart
/// // 工作日早上 7:00 開燈
/// final morningLight = Automation(
///   id: 'auto_001',
///   name: '早晨照明',
///   triggers: [
///     TimeTrigger(
///       timeOfDay: '07:00',
///       weekdays: [1, 2, 3, 4, 5], // 週一到週五
///     ),
///   ],
///   actions: [
///     SceneAction(
///       deviceId: 'light_living_room',
///       commandType: DeviceCommandType.turnOn,
///     ),
///   ],
///   conditions: [
///     Condition(key: 'userAtHome', expected: true),
///   ],
/// );
///
/// // 溫度過高時開啟冷氣
/// final autoAC = Automation(
///   id: 'auto_002',
///   name: '自動空調',
///   triggers: [
///     SensorThresholdTrigger(
///       sensorKey: 'temperature',
///       operator: '>',
///       value: 28,
///     ),
///   ],
///   actions: [
///     SceneAction(
///       deviceId: 'ac_bedroom',
///       commandType: DeviceCommandType.turnOn,
///       parameters: {'temperature': 24, 'mode': 'cool'},
///     ),
///   ],
/// );
/// ```
@immutable
class Automation {
  /// 建立自動化規則實例。
  ///
  /// 參數:
  /// - [id] 自動化唯一識別碼,不可為空字串
  /// - [name] 自動化名稱,用於顯示,不可為空字串
  /// - [triggers] 觸發器列表,至少需要一個觸發器
  /// - [actions] 動作列表,至少需要一個動作
  /// - [enabled] 是否啟用此自動化,預設為 true
  /// - [conditions] 額外條件列表,預設為空 (無額外條件)
  /// - [timezone] 時區字串 (IANA 格式,如 'Asia/Taipei'),用於時間觸發器。預設為 null (使用系統時區)
  ///
  /// 拋出:
  /// - [ValidationException] 當 id 或 name 為空字串時
  /// - [ValidationException] 當 triggers 列表為空時
  /// - [ValidationException] 當 actions 列表為空時
  ///
  /// 範例:
  /// ```dart
  /// final automation = Automation(
  ///   id: 'auto_morning',
  ///   name: '早安模式',
  ///   triggers: [TimeTrigger(timeOfDay: '07:00')],
  ///   actions: [
  ///     SceneAction(
  ///       deviceId: 'light_bedroom',
  ///       commandType: DeviceCommandType.turnOn,
  ///     ),
  ///   ],
  ///   timezone: 'Asia/Taipei',
  /// );
  /// ```
  Automation({
    required this.id,
    required this.name,
    required this.triggers,
    required this.actions,
    this.enabled = true,
    this.conditions = const [],
    this.timezone,
  }) {
    if (id.isEmpty || name.isEmpty) {
      throw const ValidationException('id/name 不可為空');
    }

    if (triggers.isEmpty) {
      throw const ValidationException('至少需要一個 trigger');
    }

    if (actions.isEmpty) {
      throw const ValidationException('至少需要一個 action');
    }
  }

  /// 自動化唯一識別碼。
  final String id;

  /// 自動化名稱,顯示於使用者介面。
  final String name;

  /// 觸發器列表,任一觸發器啟動即可執行動作。
  ///
  /// 支援多個觸發器的 OR 邏輯,任何一個觸發器條件滿足即執行。
  final List<Trigger> triggers;

  /// 動作列表,當觸發器啟動且條件滿足時執行。
  ///
  /// 所有動作會依序執行。
  final List<AutomationAction> actions;

  /// 額外條件列表,所有條件必須同時滿足才執行動作。
  ///
  /// 實現 AND 邏輯,用於進一步過濾觸發器的執行時機。
  /// 空列表表示無額外條件,觸發器啟動即執行。
  final List<Condition> conditions;

  /// 是否啟用此自動化。
  ///
  /// - `true`: 自動化生效,觸發器可正常運作
  /// - `false`: 自動化暫停,不會執行任何動作
  final bool enabled;

  /// 時區字串,用於時間觸發器的時間計算。
  ///
  /// 使用 IANA 時區格式 (如 'Asia/Taipei', 'America/New_York')。
  /// 為 null 時使用系統預設時區。
  final String? timezone;

  /// 建立自動化的副本,可選擇性更新指定欄位。
  ///
  /// 使用不可變物件模式,返回新實例而非修改原物件。
  ///
  /// 參數:
  /// - [id] 新的 ID,為 null 時保留原值
  /// - [name] 新的名稱,為 null 時保留原值
  /// - [triggers] 新的觸發器列表,為 null 時保留原值
  /// - [actions] 新的動作列表,為 null 時保留原值
  /// - [conditions] 新的條件列表,為 null 時保留原值
  /// - [enabled] 新的啟用狀態,為 null 時保留原值
  /// - [timezone] 新的時區,為 null 時保留原值
  ///
  /// 返回新的 [Automation] 實例。
  ///
  /// 範例:
  /// ```dart
  /// final original = Automation(
  ///   id: 'auto_001',
  ///   name: '早晨模式',
  ///   triggers: [TimeTrigger(timeOfDay: '07:00')],
  ///   actions: [/* ... */],
  /// );
  ///
  /// // 僅更新名稱
  /// final renamed = original.copyWith(name: '新早晨模式');
  ///
  /// // 停用自動化
  /// final disabled = original.copyWith(enabled: false);
  ///
  /// // 更新多個欄位
  /// final updated = original.copyWith(
  ///   name: '修改後的早晨模式',
  ///   timezone: 'Asia/Taipei',
  /// );
  /// ```
  Automation copyWith({
    String? id,
    String? name,
    List<Trigger>? triggers,
    List<AutomationAction>? actions,
    List<Condition>? conditions,
    bool? enabled,
    String? timezone,
  }) {
    return Automation(
      id: id ?? this.id,
      name: name ?? this.name,
      triggers: triggers ?? this.triggers,
      actions: actions ?? this.actions,
      conditions: conditions ?? this.conditions,
      enabled: enabled ?? this.enabled,
      timezone: timezone ?? this.timezone,
    );
  }

  /// 計算此自動化的下一次執行時間。
  ///
  /// 根據觸發器類型進行計算:
  /// - [TimeTrigger]: 計算當日或未來符合 weekday 條件的時間
  /// - [CronTrigger]: 回傳 null,由資料層或排程服務處理 Cron 表達式
  /// - [SensorThresholdTrigger]: 回傳 null,感測器觸發器無法預測觸發時間
  ///
  /// 當有多個觸發器時,返回第一個可計算的時間。
  ///
  /// 參數:
  /// - [now] 當前時間,用於計算相對時間
  ///
  /// 返回下一次執行時間,若無法計算則返回 null。
  ///
  /// 範例:
  /// ```dart
  /// final automation = Automation(
  ///   id: 'auto_001',
  ///   name: '工作日早晨',
  ///   triggers: [
  ///     TimeTrigger(
  ///       timeOfDay: '07:00',
  ///       weekdays: [1, 2, 3, 4, 5],
  ///     ),
  ///   ],
  ///   actions: [/* ... */],
  /// );
  ///
  /// // 假設今天是週一 2024-01-15 06:30
  /// final now = DateTime(2024, 1, 15, 6, 30);
  /// final nextRun = automation.nextRunAt(now);
  /// // 返回: 2024-01-15 07:00 (今天早上 7:00)
  ///
  /// // 假設今天是週六 2024-01-13 08:00
  /// final saturday = DateTime(2024, 1, 13, 8, 0);
  /// final nextWeekday = automation.nextRunAt(saturday);
  /// // 返回: 2024-01-15 07:00 (下週一早上 7:00)
  /// ```
  DateTime? nextRunAt(DateTime now) {
    for (final trigger in triggers) {
      final nextRun = _nextRunForTrigger(trigger, now);

      if (nextRun != null) {
        return nextRun;
      }
    }

    return null;
  }

  /// 計算單一觸發器的下一次執行時間。
  ///
  /// 根據觸發器類型分派到對應的計算方法。
  ///
  /// 參數:
  /// - [trigger] 要計算的觸發器
  /// - [now] 當前時間
  ///
  /// 返回下一次執行時間,若無法計算則返回 null。
  DateTime? _nextRunForTrigger(Trigger trigger, DateTime now) {
    if (trigger is TimeTrigger) {
      return _nextRunForTimeTrigger(trigger, now);
    }
    // CronTrigger 與其他類型的計算交給資料層或後續擴充。
    return null;
  }

  /// 計算時間觸發器的下一次執行時間。
  ///
  /// 邏輯:
  /// 1. 若未指定 weekdays: 回傳今日觸發時間 (若未過期)
  /// 2. 若有指定 weekdays: 回傳今日或未來第一個符合星期的觸發時間
  ///
  /// 參數:
  /// - [trigger] 時間觸發器
  /// - [now] 當前時間
  ///
  /// 返回下一次執行時間,若無符合條件的時間則返回 null。
  DateTime? _nextRunForTimeTrigger(TimeTrigger trigger, DateTime now) {
    final candidate = _timeCandidateForToday(trigger, now);

    if (trigger.weekdays.isEmpty) {
      // 若未指定星期,僅接受「當日未來」時間;若已過視為無效。
      return candidate.isAfter(now) ? candidate : null;
    }

    if (_isValidToday(trigger, candidate, now)) {
      return candidate;
    }

    return _nextCandidateInWeekdays(trigger, candidate, now);
  }

  /// 根據觸發器的 timeOfDay 建立今日的時間候選值。
  ///
  /// 參數:
  /// - [trigger] 時間觸發器
  /// - [now] 當前時間
  ///
  /// 返回今日的觸發時間 (年月日取自 now,時分取自 trigger.timeOfDay)。
  DateTime _timeCandidateForToday(TimeTrigger trigger, DateTime now) {
    final parts = trigger.timeOfDay.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  /// 檢查今日是否為有效的觸發時間。
  ///
  /// 必須同時滿足:
  /// 1. 今日星期包含在 trigger.weekdays 中
  /// 2. 觸發時間在當前時間之後
  ///
  /// 參數:
  /// - [trigger] 時間觸發器
  /// - [candidate] 今日的時間候選值
  /// - [now] 當前時間
  ///
  /// 返回 true 若今日可觸發,否則返回 false。
  bool _isValidToday(TimeTrigger trigger, DateTime candidate, DateTime now) {
    return trigger.weekdays.contains(now.weekday) && candidate.isAfter(now);
  }

  /// 在未來 7 天內尋找下一個符合 weekdays 的觸發時間。
  ///
  /// 從明天開始搜尋,找到第一個星期符合條件的日期,
  /// 並使用觸發器指定的時分。
  ///
  /// 參數:
  /// - [trigger] 時間觸發器
  /// - [candidate] 包含目標時分的時間候選值
  /// - [now] 當前時間
  ///
  /// 返回未來第一個符合條件的觸發時間,若 7 天內無符合條件則返回 null。
  DateTime? _nextCandidateInWeekdays(
    TimeTrigger trigger,
    DateTime candidate,
    DateTime now,
  ) {
    for (int i = 1; i <= 7; i++) {
      final nextDay = now.add(Duration(days: i));

      if (trigger.weekdays.contains(nextDay.weekday)) {
        return DateTime(
          nextDay.year,
          nextDay.month,
          nextDay.day,
          candidate.hour,
          candidate.minute,
        );
      }
    }

    return null;
  }
}
