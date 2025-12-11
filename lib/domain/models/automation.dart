/// 自動化領域模型
///
/// 定義自動化觸發器（時間、Cron、感測器閾值）、條件、動作及排程邏輯。
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../exceptions/domain_exception.dart';
import 'scene.dart';

part 'automation.freezed.dart';

/// 自動化觸發器 Union Type
///
/// 所有觸發器都必須是此類型的一個變體。目前支援的觸發器類型:
/// - [TimeTrigger] 固定時間觸發
/// - [CronTrigger] Cron 表達式觸發
/// - [SensorThresholdTrigger] 感測器閾值觸發
///
/// 範例:
/// ```dart
/// // 建立時間觸發器
/// final trigger = Trigger.time(timeOfDay: '07:00', weekdays: [1, 2, 3, 4, 5]);
///
/// // 使用 when 進行 pattern matching
/// trigger.when(
///   time: (timeOfDay, weekdays) => print('時間觸發: $timeOfDay'),
///   cron: (expression) => print('Cron 觸發: $expression'),
///   sensorThreshold: (sensorKey, operator, value) =>
///     print('感測器觸發: $sensorKey $operator $value'),
/// );
/// ```
@freezed
sealed class Trigger with _$Trigger {
  /// 用於自訂方法的私有建構子
  const Trigger._();

  /// 固定時間觸發器,在指定的時間點觸發自動化。
  ///
  /// 支援兩種模式:
  /// 1. **每日觸發**: [weekdays] 為空,每天指定時間觸發
  /// 2. **特定星期觸發**: [weekdays] 指定星期幾,僅在這些日子觸發
  ///
  /// 時間格式使用 24 小時制 "HH:mm",例如 "07:30", "18:45"。
  /// 星期使用數字 1-7 表示週一到週日 (符合 [DateTime.weekday] 標準)。
  ///
  /// 參數:
  /// - [timeOfDay] 觸發時間,24 小時制格式 "HH:mm",如 "07:30"
  /// - [weekdays] 觸發的星期列表,1-7 代表週一到週日。預設為空列表 (每日觸發)
  ///
  /// 範例:
  /// ```dart
  /// // 每天早上 7:00 觸發
  /// final dailyTrigger = Trigger.time(timeOfDay: '07:00');
  ///
  /// // 僅在工作日 (週一到週五) 早上 8:30 觸發
  /// final weekdayTrigger = Trigger.time(
  ///   timeOfDay: '08:30',
  ///   weekdays: [1, 2, 3, 4, 5],
  /// );
  ///
  /// // 週末 (週六、週日) 晚上 10:00 觸發
  /// final weekendTrigger = Trigger.time(
  ///   timeOfDay: '22:00',
  ///   weekdays: [6, 7],
  /// );
  /// ```
  @Assert(
    'timeOfDay.length == 5 && timeOfDay.contains(":")',
    'timeOfDay 格式需為 HH:mm',
  )
  @Assert('weekdays.every((d) => d >= 1 && d <= 7)', 'weekdays 需在 1-7 範圍內')
  factory Trigger.time({
    required String timeOfDay,
    @Default([]) List<int> weekdays,
  }) = TimeTrigger;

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
  /// 參數:
  /// - [expression] 標準 Cron 表達式字串,格式為 "分 時 日 月 星期"
  ///
  /// 範例:
  /// ```dart
  /// // 每 30 分鐘觸發一次
  /// final halfHourly = Trigger.cron(expression: '*/30 * * * *');
  ///
  /// // 工作日早上 9:00 觸發
  /// final workdayMorning = Trigger.cron(expression: '0 9 * * 1-5');
  ///
  /// // 每天午夜 12:00 觸發
  /// final midnight = Trigger.cron(expression: '0 0 * * *');
  /// ```
  @Assert('expression != ""', 'Cron expression 不可為空')
  factory Trigger.cron({required String expression}) = CronTrigger;

  /// 感測器閾值觸發器,當感測器數值達到指定條件時觸發。
  ///
  /// 支援各種比較運算子,如 ">", "<", ">=", "<=", "==" 等,
  /// 當感測器的指定屬性值符合條件時,觸發自動化。
  ///
  /// 參數:
  /// - [sensorKey] 感測器屬性鍵名,如 'temperature', 'humidity'
  /// - [operator] 比較運算子,如 ">", "<", ">=", "<=", "=="
  /// - [value] 閾值,當感測器值與此值比較符合運算子條件時觸發
  ///
  /// 範例:
  /// ```dart
  /// // 溫度超過 30 度時觸發
  /// final heatAlert = Trigger.sensorThreshold(
  ///   sensorKey: 'temperature',
  ///   operator: '>',
  ///   value: 30,
  /// );
  ///
  /// // 濕度低於 40% 時觸發
  /// final dryAlert = Trigger.sensorThreshold(
  ///   sensorKey: 'humidity',
  ///   operator: '<',
  ///   value: 40,
  /// );
  ///
  /// // 光線等於 0 (完全黑暗) 時觸發
  /// final darkTrigger = Trigger.sensorThreshold(
  ///   sensorKey: 'lightLevel',
  ///   operator: '==',
  ///   value: 0,
  /// );
  /// ```
  @Assert('sensorKey != ""', 'sensorKey 不可為空')
  @Assert(
    'operator == ">" || operator == "<" || operator == ">=" || operator == "<=" || operator == "=="',
    'operator 必須為 >, <, >=, <=, == 之一',
  )
  factory Trigger.sensorThreshold({
    required String sensorKey,
    required String operator,
    required num value,
  }) = SensorThresholdTrigger;
}

/// 自動化條件,用於進一步過濾觸發器的執行。
///
/// 條件允許在觸發器啟動後,額外檢查其他狀態,只有條件也滿足時才執行動作。
/// 例如: 時間觸發器在早上 7:00 啟動,但條件檢查 "今天是否為工作日"。
///
/// 範例:
/// ```dart
/// // 檢查天氣是否為晴天
/// const weatherCondition = Condition(key: 'weather', expected: 'sunny');
///
/// // 檢查使用者是否在家
/// const homeCondition = Condition(key: 'userAtHome', expected: true);
/// ```
@freezed
abstract class Condition with _$Condition {
  /// 建立條件實例。
  ///
  /// 參數:
  /// - [key] 條件鍵名,用於查找對應的狀態值
  /// - [expected] 預期值,當實際值等於此值時條件滿足
  @Assert('key != ""', 'key 不可為空')
  const factory Condition({required String key, required Object? expected}) =
      _Condition;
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
/// 範例:
/// ```dart
/// // 工作日早上 7:00 開燈
/// final morningLight = Automation(
///   id: 'auto_001',
///   name: '早晨照明',
///   triggers: [
///     Trigger.time(
///       timeOfDay: '07:00',
///       weekdays: [1, 2, 3, 4, 5],
///     ),
///   ],
///   actions: [
///     SceneAction(
///       deviceId: 'light_living_room',
///       command: CommandType.toggle,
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
///     Trigger.sensorThreshold(
///       sensorKey: 'temperature',
///       operator: '>',
///       value: 28,
///     ),
///   ],
///   actions: [
///     SceneAction(
///       deviceId: 'ac_bedroom',
///       command: CommandType.toggle,
///     ),
///   ],
/// );
/// ```
@freezed
abstract class Automation with _$Automation {
  /// 用於自訂方法的私有建構子
  const Automation._();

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
  ///   triggers: [Trigger.time(timeOfDay: '07:00')],
  ///   actions: [
  ///     SceneAction(
  ///       deviceId: 'light_bedroom',
  ///       command: CommandType.toggle,
  ///     ),
  ///   ],
  ///   timezone: 'Asia/Taipei',
  /// );
  /// ```
  @Assert('id != ""', 'id 不可為空')
  @Assert('name != ""', 'name 不可為空')
  @Assert('triggers.isNotEmpty', '至少需要一個 trigger')
  @Assert('actions.isNotEmpty', '至少需要一個 action')
  factory Automation({
    required String id,
    required String name,
    required List<Trigger> triggers,
    required List<AutomationAction> actions,
    @Default(true) bool enabled,
    @Default([]) List<Condition> conditions,
    String? timezone,
  }) = _Automation;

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
  ///     Trigger.time(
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
  /// 根據觸發器類型使用 pattern matching 分派到對應的計算方法。
  ///
  /// 參數:
  /// - [trigger] 要計算的觸發器
  /// - [now] 當前時間
  ///
  /// 返回下一次執行時間,若無法計算則返回 null。
  DateTime? _nextRunForTrigger(Trigger trigger, DateTime now) {
    return trigger.when(
      time: (timeOfDay, weekdays) =>
          _nextRunForTimeTrigger(timeOfDay, weekdays, now),
      cron: (_) => null, // CronTrigger 計算交給資料層
      sensorThreshold: (sensorKey, operator, value) => null, // 感測器觸發器無法預測
    );
  }

  /// 計算時間觸發器的下一次執行時間。
  ///
  /// 邏輯:
  /// 1. 若未指定 weekdays: 回傳今日觸發時間 (若未過期)
  /// 2. 若有指定 weekdays: 回傳今日或未來第一個符合星期的觸發時間
  ///
  /// 參數:
  /// - [timeOfDay] 觸發時間字串 "HH:mm"
  /// - [weekdays] 星期列表,空列表表示每日觸發
  /// - [now] 當前時間
  ///
  /// 返回下一次執行時間,若無符合條件的時間則返回 null。
  DateTime? _nextRunForTimeTrigger(
    String timeOfDay,
    List<int> weekdays,
    DateTime now,
  ) {
    final candidate = _timeCandidateForToday(timeOfDay, now);

    if (weekdays.isEmpty) {
      // 若未指定星期,僅接受「當日未來」時間;若已過視為無效。
      return candidate.isAfter(now) ? candidate : null;
    }

    if (_isValidToday(weekdays, candidate, now)) {
      return candidate;
    }

    return _nextCandidateInWeekdays(weekdays, candidate, now);
  }

  /// 根據觸發器的 timeOfDay 建立今日的時間候選值。
  ///
  /// 參數:
  /// - [timeOfDay] 時間字串 "HH:mm"
  /// - [now] 當前時間
  ///
  /// 返回今日的觸發時間 (年月日取自 now,時分取自 timeOfDay)。
  DateTime _timeCandidateForToday(String timeOfDay, DateTime now) {
    final parts = timeOfDay.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  /// 檢查今日是否為有效的觸發時間。
  ///
  /// 必須同時滿足:
  /// 1. 今日星期包含在 weekdays 中
  /// 2. 觸發時間在當前時間之後
  ///
  /// 參數:
  /// - [weekdays] 星期列表
  /// - [candidate] 今日的時間候選值
  /// - [now] 當前時間
  ///
  /// 返回 true 若今日可觸發,否則返回 false。
  bool _isValidToday(List<int> weekdays, DateTime candidate, DateTime now) {
    return weekdays.contains(now.weekday) && candidate.isAfter(now);
  }

  /// 在未來 7 天內尋找下一個符合 weekdays 的觸發時間。
  ///
  /// 從明天開始搜尋,找到第一個星期符合條件的日期,
  /// 並使用觸發器指定的時分。
  ///
  /// 參數:
  /// - [weekdays] 星期列表
  /// - [candidate] 包含目標時分的時間候選值
  /// - [now] 當前時間
  ///
  /// 返回未來第一個符合條件的觸發時間,若 7 天內無符合條件則返回 null。
  DateTime? _nextCandidateInWeekdays(
    List<int> weekdays,
    DateTime candidate,
    DateTime now,
  ) {
    for (int i = 1; i <= 7; i++) {
      final nextDay = now.add(Duration(days: i));

      if (weekdays.contains(nextDay.weekday)) {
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
