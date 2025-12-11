/// 自動化 DTO 與 Domain Model 轉換器
///
/// 提供 AutomationDto 與 Automation 之間的雙向轉換，包含多態觸發器和條件的處理。
library;

import 'package:home_flow/data/models/dto/automation_dto.dart';
import 'package:home_flow/data/models/mappers/scene_mapper.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/automation.dart';

/// 自動化 DTO 與 Domain Model 轉換器
///
/// 提供 AutomationDto 與 Automation 之間的雙向轉換，包含：
/// - TriggerDto ↔ Trigger (sealed class 多態轉換)
/// - ConditionDto ↔ Condition 轉換
/// - 巢狀結構處理
class AutomationMapper {
  /// 將 TriggerDto 轉換為 Trigger 領域模型 (多態轉換)
  ///
  /// 使用 switch expression 根據 type 欄位建立對應的 Trigger 子類型
  ///
  /// 參數:
  /// - [dto] 觸發器 DTO
  ///
  /// 返回:
  /// - 對應的 Trigger 子類型實例
  ///
  /// 拋出:
  /// - [ValidationException] 當遇到未知的觸發器類型時
  /// - [ValidationException] 當必要欄位缺失時 (例如 timeOfDay 為 null)
  ///
  /// 範例:
  /// ```dart
  /// // TimeTrigger
  /// final timeDto = TriggerDto(
  ///   type: 'time',
  ///   timeOfDay: '07:00',
  ///   weekdays: [1, 2, 3, 4, 5],
  /// );
  /// final timeTrigger = AutomationMapper.triggerToDomain(timeDto);
  /// // 返回: TimeTrigger(timeOfDay: '07:00', weekdays: [1, 2, 3, 4, 5])
  ///
  /// // CronTrigger
  /// final cronDto = TriggerDto(
  ///   type: 'cron',
  ///   expression: '0 9 * * 1-5',
  /// );
  /// final cronTrigger = AutomationMapper.triggerToDomain(cronDto);
  /// // 返回: CronTrigger('0 9 * * 1-5')
  /// ```
  static Trigger triggerToDomain(TriggerDto dto) {
    return switch (dto.type) {
      'time' => Trigger.time(
        timeOfDay:
            dto.timeOfDay ??
            (throw const ValidationException('TimeTrigger 缺少必要欄位: timeOfDay')),
        weekdays: dto.weekdays ?? const [],
      ),
      'cron' => Trigger.cron(
        expression:
            dto.expression ??
            (throw const ValidationException('CronTrigger 缺少必要欄位: expression')),
      ),
      'sensorThreshold' => Trigger.sensorThreshold(
        sensorKey:
            dto.sensorKey ??
            (throw const ValidationException(
              'SensorThresholdTrigger 缺少必要欄位: sensorKey',
            )),
        operator:
            dto.operator ??
            (throw const ValidationException(
              'SensorThresholdTrigger 缺少必要欄位: operator',
            )),
        value:
            dto.value ??
            (throw const ValidationException(
              'SensorThresholdTrigger 缺少必要欄位: value',
            )),
      ),
      _ => throw ValidationException('未知的觸發器類型: ${dto.type}'),
    };
  }

  /// 將 Trigger 領域模型轉換為 TriggerDto (多態轉換)
  ///
  /// 使用 switch expression 根據 Trigger 子類型填充對應的 DTO 欄位
  ///
  /// 參數:
  /// - [trigger] Trigger 領域模型
  ///
  /// 返回:
  /// - 對應的 TriggerDto 實例
  ///
  /// 範例:
  /// ```dart
  /// // TimeTrigger → TriggerDto
  /// final timeTrigger = TimeTrigger(
  ///   timeOfDay: '07:00',
  ///   weekdays: [1, 2, 3, 4, 5],
  /// );
  /// final dto = AutomationMapper.triggerFromDomain(timeTrigger);
  /// // 返回: TriggerDto(type: 'time', timeOfDay: '07:00', weekdays: [1,2,3,4,5])
  ///
  /// // CronTrigger → TriggerDto
  /// final cronTrigger = CronTrigger('0 9 * * 1-5');
  /// final cronDto = AutomationMapper.triggerFromDomain(cronTrigger);
  /// // 返回: TriggerDto(type: 'cron', expression: '0 9 * * 1-5')
  /// ```
  static TriggerDto triggerFromDomain(Trigger trigger) {
    return switch (trigger) {
      TimeTrigger t => TriggerDto(
        type: 'time',
        timeOfDay: t.timeOfDay,
        weekdays: t.weekdays,
      ),
      CronTrigger t => TriggerDto(type: 'cron', expression: t.expression),
      SensorThresholdTrigger t => TriggerDto(
        type: 'sensorThreshold',
        sensorKey: t.sensorKey,
        operator: t.operator,
        value: t.value,
      ),
    };
  }

  /// 將 ConditionDto 轉換為 Condition 領域模型
  ///
  /// 參數:
  /// - [dto] 條件 DTO
  ///
  /// 返回:
  /// - Condition 領域模型
  ///
  /// 範例:
  /// ```dart
  /// final dto = ConditionDto(key: 'weather', expected: 'sunny');
  /// final condition = AutomationMapper.conditionToDomain(dto);
  /// ```
  static Condition conditionToDomain(ConditionDto dto) {
    return Condition(key: dto.key, expected: dto.expected);
  }

  /// 將 Condition 領域模型轉換為 ConditionDto
  ///
  /// 參數:
  /// - [condition] Condition 領域模型
  ///
  /// 返回:
  /// - ConditionDto 資料傳輸物件
  ///
  /// 範例:
  /// ```dart
  /// final condition = Condition(key: 'weather', expected: 'sunny');
  /// final dto = AutomationMapper.conditionFromDomain(condition);
  /// ```
  static ConditionDto conditionFromDomain(Condition condition) {
    return ConditionDto(key: condition.key, expected: condition.expected);
  }

  /// 將 AutomationDto 轉換為 Automation 領域模型
  ///
  /// 參數:
  /// - [dto] 自動化 DTO
  ///
  /// 返回:
  /// - Automation 領域模型
  ///
  /// 範例:
  /// ```dart
  /// final dto = AutomationDto(
  ///   id: 'auto-morning',
  ///   name: '早安模式',
  ///   enabled: true,
  ///   timezone: 'Asia/Taipei',
  ///   triggers: [triggerDto],
  ///   conditions: [conditionDto],
  ///   actions: [actionDto],
  /// );
  /// final automation = AutomationMapper.toDomain(dto);
  /// ```
  static Automation toDomain(AutomationDto dto) {
    final triggers = dto.triggers.map((t) => triggerToDomain(t)).toList();
    final conditions = dto.conditions.map((c) => conditionToDomain(c)).toList();
    final actions = dto.actions
        .map((a) => SceneMapper.actionToDomain(a))
        .toList();

    return Automation(
      id: dto.id,
      name: dto.name,
      triggers: triggers,
      actions: actions,
      enabled: dto.enabled,
      conditions: conditions,
      timezone: dto.timezone,
    );
  }

  /// 將 Automation 領域模型轉換為 AutomationDto
  ///
  /// 參數:
  /// - [automation] Automation 領域模型
  ///
  /// 返回:
  /// - AutomationDto 資料傳輸物件
  ///
  /// 範例:
  /// ```dart
  /// final automation = Automation(
  ///   id: 'auto-morning',
  ///   name: '早安模式',
  ///   triggers: [trigger],
  ///   actions: [action],
  /// );
  /// final dto = AutomationMapper.fromDomain(automation);
  /// ```
  static AutomationDto fromDomain(Automation automation) {
    final triggerDtos = automation.triggers
        .map((t) => triggerFromDomain(t))
        .toList();
    final conditionDtos = automation.conditions
        .map((c) => conditionFromDomain(c))
        .toList();
    final actionDtos = automation.actions
        .map((a) => SceneMapper.actionFromDomain(a))
        .toList();

    return AutomationDto(
      id: automation.id,
      name: automation.name,
      enabled: automation.enabled,
      timezone: automation.timezone,
      triggers: triggerDtos,
      conditions: conditionDtos,
      actions: actionDtos,
    );
  }

  /// 批量轉換 DTO 列表為 Domain Model 列表
  ///
  /// 參數:
  /// - [dtos] AutomationDto 列表
  ///
  /// 返回:
  /// - Automation 列表
  static List<Automation> toDomainList(List<AutomationDto> dtos) {
    return dtos.map((dto) => toDomain(dto)).toList();
  }

  /// 批量轉換 Domain Model 列表為 DTO 列表
  ///
  /// 參數:
  /// - [automations] Automation 列表
  ///
  /// 返回:
  /// - AutomationDto 列表
  static List<AutomationDto> fromDomainList(List<Automation> automations) {
    return automations.map((automation) => fromDomain(automation)).toList();
  }
}
