/// 自動化相關資料傳輸物件 (DTO)
///
/// 包含自動化規則、觸發器、條件、動作的所有 DTO,支援多型態觸發器的 JSON 序列化。
library;

import 'package:home_flow/data/models/dto/scene_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'automation_dto.g.dart';

/// 觸發器資料傳輸物件 (DTO)
///
/// 將 sealed class `Trigger` 的各型別欄位扁平化為單一 JSON 結構，並透過 `type` 區分不同觸發器。
///
/// 觸發器類型:
/// - `'time'`: 固定時間觸發器，使用 `time_of_day` 與 `weekdays` 欄位。
/// - `'cron'`: Cron 表達式觸發器，使用 `expression` 欄位。
/// - `'sensorThreshold'`: 感測器閾值觸發器，使用 `sensor_key`、`operator` 與 `value` 欄位。
///
/// 範例:
/// ```json
/// // TimeTrigger
/// {
///   "type": "time",
///   "time_of_day": "07:00",
///   "weekdays": [1, 2, 3, 4, 5]
/// }
///
/// // CronTrigger
/// {
///   "type": "cron",
///   "expression": "0 9 * * 1-5"
/// }
///
/// // SensorThresholdTrigger
/// {
///   "type": "sensorThreshold",
///   "sensor_key": "temperature",
///   "operator": ">",
///   "value": 30
/// }
/// ```
@JsonSerializable()
class TriggerDto {
  /// 觸發器類型
  ///
  /// 可能的值:
  /// - `'time'`: [TimeTrigger]
  /// - `'cron'`: [CronTrigger]
  /// - `'sensorThreshold'`: [SensorThresholdTrigger]
  final String type;

  /// 觸發時間,24 小時制格式 "HH:mm"
  ///
  /// 僅在 type = 'time' 時使用。
  /// 範例: "07:30", "18:45"
  @JsonKey(name: 'time_of_day')
  final String? timeOfDay;

  /// 觸發的星期列表,1-7 代表週一到週日
  ///
  /// 僅在 type = 'time' 時使用。
  /// 空列表或 null 表示每日觸發。
  final List<int>? weekdays;

  /// Cron 表達式字串
  ///
  /// 僅在 type = 'cron' 時使用。
  /// 範例: "0 9 * * 1-5" (工作日早上 9:00)
  final String? expression;

  /// 感測器屬性鍵名
  ///
  /// 僅在 type = 'sensorThreshold' 時使用。
  /// 範例: "temperature", "humidity"
  @JsonKey(name: 'sensor_key')
  final String? sensorKey;

  /// 比較運算子
  ///
  /// 僅在 type = 'sensorThreshold' 時使用。
  /// 範例: ">", "<", ">=", "<=", "=="
  final String? operator;

  /// 比較的閾值
  ///
  /// 僅在 type = 'sensorThreshold' 時使用。
  final num? value;

  /// 建立觸發器 DTO 實例
  ///
  /// 參數:
  /// - [type] 觸發器類型 ('time', 'cron', 'sensorThreshold')
  /// - [timeOfDay] 時間 (僅 TimeTrigger)
  /// - [weekdays] 星期列表 (僅 TimeTrigger)
  /// - [expression] Cron 表達式 (僅 CronTrigger)
  /// - [sensorKey] 感測器鍵名 (僅 SensorThresholdTrigger)
  /// - [operator] 比較運算子 (僅 SensorThresholdTrigger)
  /// - [value] 閾值 (僅 SensorThresholdTrigger)
  const TriggerDto({
    required this.type,
    this.timeOfDay,
    this.weekdays,
    this.expression,
    this.sensorKey,
    this.operator,
    this.value,
  });

  /// 從 JSON 建立 DTO
  factory TriggerDto.fromJson(Map<String, dynamic> json) =>
      _$TriggerDtoFromJson(json);

  /// 轉換為 JSON
  Map<String, dynamic> toJson() => _$TriggerDtoToJson(this);

  @override
  String toString() => 'TriggerDto{type: $type}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TriggerDto &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          timeOfDay == other.timeOfDay &&
          _listEquals(weekdays, other.weekdays) &&
          expression == other.expression &&
          sensorKey == other.sensorKey &&
          operator == other.operator &&
          value == other.value;

  @override
  int get hashCode =>
      type.hashCode ^
      (timeOfDay?.hashCode ?? 0) ^
      (weekdays != null ? Object.hashAll(weekdays!) : 0) ^
      (expression?.hashCode ?? 0) ^
      (sensorKey?.hashCode ?? 0) ^
      (operator?.hashCode ?? 0) ^
      (value?.hashCode ?? 0);

  /// 比較兩個 int 列表是否相等
  bool _listEquals(List<int>? a, List<int>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// 條件資料傳輸物件 (DTO)
///
/// 用於序列化自動化額外條件
/// 條件為簡單的 key-value 比對結構
///
/// 範例:
/// ```json
/// {
///   "key": "weather",
///   "expected": "sunny"
/// }
/// ```
@JsonSerializable()
class ConditionDto {
  /// 條件鍵名
  final String key;

  /// 預期值,當實際值等於此值時條件滿足
  ///
  /// 注意: JSON 序列化時 dynamic 型別可能有限制
  /// 建議使用基本型別 (String, int, bool) 作為 expected 值
  final dynamic expected;

  /// 建立條件 DTO 實例
  ///
  /// 參數:
  /// - [key] 條件鍵名
  /// - [expected] 預期值
  const ConditionDto({required this.key, required this.expected});

  /// 從 JSON 建立 DTO
  factory ConditionDto.fromJson(Map<String, dynamic> json) =>
      _$ConditionDtoFromJson(json);

  /// 轉換為 JSON
  Map<String, dynamic> toJson() => _$ConditionDtoToJson(this);

  @override
  String toString() => 'ConditionDto{key: $key, expected: $expected}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConditionDto &&
          runtimeType == other.runtimeType &&
          key == other.key &&
          expected == other.expected;

  @override
  int get hashCode => key.hashCode ^ expected.hashCode;
}

/// 自動化資料傳輸物件 (DTO)
///
/// 用於 API 資料傳輸的 JSON 序列化類別
/// 表示包含觸發器、條件、動作的自動化規則
///
/// 範例:
/// ```json
/// {
///   "id": "auto-morning",
///   "name": "早晨自動化",
///   "enabled": true,
///   "timezone": "Asia/Taipei",
///   "triggers": [
///     {
///       "type": "time",
///       "time_of_day": "07:00",
///       "weekdays": [1, 2, 3, 4, 5]
///     }
///   ],
///   "conditions": [
///     {"key": "weather", "expected": "sunny"}
///   ],
///   "actions": [
///     {
///       "device_id": "light-1",
///       "command": "toggle",
///       "payload": {},
///       "order": 0,
///       "delay_ms": 0
///     }
///   ]
/// }
/// ```
@JsonSerializable(explicitToJson: true)
class AutomationDto {
  /// 自動化唯一識別碼
  final String id;

  /// 自動化名稱
  final String name;

  /// 是否啟用此自動化
  final bool enabled;

  /// 時區字串 (IANA 格式,如 'Asia/Taipei')
  final String? timezone;

  /// 觸發器列表
  final List<TriggerDto> triggers;

  /// 額外條件列表
  final List<ConditionDto> conditions;

  /// 動作列表 (重用 SceneActionDto)
  final List<SceneActionDto> actions;

  /// 建立自動化 DTO 實例
  ///
  /// 參數:
  /// - [id] 自動化 ID
  /// - [name] 自動化名稱
  /// - [enabled] 是否啟用
  /// - [timezone] 時區字串
  /// - [triggers] 觸發器列表
  /// - [conditions] 條件列表
  /// - [actions] 動作列表
  const AutomationDto({
    required this.id,
    required this.name,
    required this.enabled,
    this.timezone,
    required this.triggers,
    required this.conditions,
    required this.actions,
  });

  /// 從 JSON 建立 DTO
  factory AutomationDto.fromJson(Map<String, dynamic> json) =>
      _$AutomationDtoFromJson(json);

  /// 轉換為 JSON
  Map<String, dynamic> toJson() => _$AutomationDtoToJson(this);

  @override
  String toString() =>
      'AutomationDto{id: $id, name: $name, triggers: ${triggers.length}, actions: ${actions.length}}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AutomationDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          enabled == other.enabled &&
          timezone == other.timezone &&
          _listEquals(triggers, other.triggers) &&
          _listEquals(conditions, other.conditions) &&
          _listEquals(actions, other.actions);

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      enabled.hashCode ^
      (timezone?.hashCode ?? 0) ^
      Object.hashAll(triggers) ^
      Object.hashAll(conditions) ^
      Object.hashAll(actions);

  /// 比較兩個列表是否相等
  bool _listEquals<T>(List<T> a, List<T> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
