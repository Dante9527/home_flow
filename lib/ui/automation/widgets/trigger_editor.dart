/// 觸發器編輯器
///
/// 提供編輯自動化觸發器的對話框元件,支援時間、Cron 和感測器閾值觸發器
library;

import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/automation.dart';
import '../../../l10n/app_localizations.dart';

/// 觸發器類型
enum TriggerType {
  time(Icons.schedule),
  cron(Icons.event_repeat),
  sensorThreshold(Icons.sensors);

  final IconData icon;

  const TriggerType(this.icon);
}

extension TriggerTypeLocalizations on TriggerType {
  /// 取得本地化的觸發器類型標籤
  String label(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (this) {
      TriggerType.time => l10n.triggerTypeTime,
      TriggerType.cron => l10n.triggerTypeCron,
      TriggerType.sensorThreshold => l10n.triggerTypeSensor,
    };
  }
}

/// 顯示觸發器編輯對話框
///
/// 參數:
/// - [context] BuildContext
/// - [trigger] 要編輯的觸發器,若為 null 則為新增模式
/// - [availableSensors] 可選的感測器列表 (sensorKey -> displayName)
///
/// 返回:
/// - [Trigger] 如果用戶確認編輯
/// - `null` 如果用戶取消
Future<Trigger?> showTriggerEditorDialog(
  BuildContext context, {
  Trigger? trigger,
  Map<String, String> availableSensors = const {},
}) async {
  return showDialog<Trigger>(
    context: context,
    builder: (context) => TriggerEditorDialog(
      trigger: trigger,
      availableSensors: availableSensors,
    ),
  );
}

/// 觸發器編輯對話框
class TriggerEditorDialog extends StatefulWidget {
  /// 要編輯的觸發器 (null 為新增模式)
  final Trigger? trigger;

  /// 可選的感測器列表
  final Map<String, String> availableSensors;

  const TriggerEditorDialog({
    super.key,
    this.trigger,
    this.availableSensors = const {},
  });

  @override
  State<TriggerEditorDialog> createState() => _TriggerEditorDialogState();
}

class _TriggerEditorDialogState extends State<TriggerEditorDialog> {
  late TriggerType _selectedType;

  // Time trigger fields
  late TimeOfDay _timeOfDay;
  late Set<int> _selectedWeekdays;

  // Cron trigger fields
  late TextEditingController _cronController;

  // Sensor trigger fields
  late TextEditingController _sensorKeyController;
  late String _selectedOperator;
  late TextEditingController _thresholdController;

  bool get isEditMode => widget.trigger != null;

  @override
  void initState() {
    super.initState();

    // 初始化預設值
    _selectedType = TriggerType.time;
    _timeOfDay = TimeOfDay.now();
    _selectedWeekdays = {};
    _cronController = TextEditingController();
    _sensorKeyController = TextEditingController();
    _selectedOperator = defaultTriggerOperator;
    _thresholdController = TextEditingController(text: defaultSensorThreshold);

    // 如果是編輯模式,從現有觸發器載入值
    final trigger = widget.trigger;
    if (trigger != null) {
      trigger.when(
        time: (timeOfDay, weekdays) {
          _selectedType = TriggerType.time;
          final parts = timeOfDay.split(':');
          _timeOfDay = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
          _selectedWeekdays = weekdays.toSet();
        },
        cron: (expression) {
          _selectedType = TriggerType.cron;
          _cronController.text = expression;
        },
        sensorThreshold: (sensorKey, operator, value) {
          _selectedType = TriggerType.sensorThreshold;
          _sensorKeyController.text = sensorKey;
          _selectedOperator = operator;
          _thresholdController.text = value.toString();
        },
      );
    }
  }

  @override
  void dispose() {
    _cronController.dispose();
    _sensorKeyController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(
        isEditMode ? l10n.triggerEditorTitleEdit : l10n.triggerEditorTitle,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 觸發器類型選擇
            Text(
              l10n.triggerEditorTypeLabel,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: spacingSmall),
            SegmentedButton<TriggerType>(
              segments: TriggerType.values.map((type) {
                return ButtonSegment(
                  value: type,
                  label: Text(type.label(context)),
                  icon: Icon(type.icon),
                );
              }).toList(),
              selected: {_selectedType},
              onSelectionChanged: (selected) {
                setState(() => _selectedType = selected.first);
              },
            ),

            const SizedBox(height: spacingExtraLarge),

            // 根據類型顯示不同的編輯器
            AnimatedSwitcher(
              duration: animationTriggerEditor,
              child: switch (_selectedType) {
                TriggerType.time => _buildTimeEditor(),
                TriggerType.cron => _buildCronEditor(),
                TriggerType.sensorThreshold => _buildSensorEditor(),
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _handleSave,
          child: Text(isEditMode ? l10n.commonSave : l10n.commonAdd),
        ),
      ],
    );
  }

  Widget _buildTimeEditor() {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Column(
      key: const ValueKey('time'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 時間選擇
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.triggerTimeLabel),
          subtitle: Text(
            _formatTimeOfDay(_timeOfDay),
            style: theme.textTheme.headlineMedium,
          ),
          trailing: FilledButton.tonal(
            onPressed: _selectTime,
            child: Text(l10n.triggerTimeSelectButton),
          ),
        ),

        const SizedBox(height: spacingBase),

        // 星期選擇
        Text(l10n.triggerWeekdayLabel, style: theme.textTheme.labelLarge),
        const SizedBox(height: spacingSmall),
        Text(
          l10n.triggerWeekdayHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: spacingSmall),
        Wrap(
          spacing: spacingSmall,
          children: List.generate(7, (index) {
            final weekday = index + 1;
            final isSelected = _selectedWeekdays.contains(weekday);
            final weekdayLabel = _getWeekdayLabel(l10n, weekday);
            return FilterChip(
              label: Text(weekdayLabel),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedWeekdays.add(weekday);
                  } else {
                    _selectedWeekdays.remove(weekday);
                  }
                });
              },
            );
          }),
        ),

        const SizedBox(height: spacingSmall),

        // 快速選擇
        Row(
          children: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedWeekdays = workdayIndexes.toSet();
                });
              },
              child: Text(l10n.triggerQuickSelectWorkdays),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedWeekdays = weekendIndexes.toSet();
                });
              },
              child: Text(l10n.triggerQuickSelectWeekend),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedWeekdays = {};
                });
              },
              child: Text(l10n.triggerQuickSelectEveryDay),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCronEditor() {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Column(
      key: const ValueKey('cron'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _cronController,
          decoration: InputDecoration(
            labelText: l10n.triggerCronLabel,
            border: const OutlineInputBorder(),
            hintText: l10n.triggerCronHint,
          ),
        ),
        const SizedBox(height: spacingMedium),
        Text(
          l10n.triggerCronHelp,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSensorEditor() {
    final l10n = AppLocalizations.of(context);

    return Column(
      key: const ValueKey('sensor'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 感測器選擇
        if (widget.availableSensors.isNotEmpty)
          DropdownButtonFormField<String>(
            initialValue: _sensorKeyController.text.isEmpty
                ? null
                : _sensorKeyController.text,
            decoration: InputDecoration(
              labelText: l10n.triggerSensorSelectLabel,
              border: const OutlineInputBorder(),
            ),
            items: widget.availableSensors.entries.map((entry) {
              return DropdownMenuItem(
                value: entry.key,
                child: Text(entry.value),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _sensorKeyController.text = value;
              }
            },
          )
        else
          TextField(
            controller: _sensorKeyController,
            decoration: InputDecoration(
              labelText: l10n.triggerSensorKeyLabel,
              border: const OutlineInputBorder(),
              hintText: l10n.triggerSensorKeyHint,
            ),
          ),

        const SizedBox(height: spacingBase),

        // 運算子選擇
        DropdownButtonFormField<String>(
          initialValue: _selectedOperator,
          decoration: InputDecoration(
            labelText: l10n.triggerSensorOperatorLabel,
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(
              value: '>',
              child: Text(l10n.triggerSensorOperatorGt),
            ),
            DropdownMenuItem(
              value: '<',
              child: Text(l10n.triggerSensorOperatorLt),
            ),
            DropdownMenuItem(
              value: '>=',
              child: Text(l10n.triggerSensorOperatorGte),
            ),
            DropdownMenuItem(
              value: '<=',
              child: Text(l10n.triggerSensorOperatorLte),
            ),
            DropdownMenuItem(
              value: '==',
              child: Text(l10n.triggerSensorOperatorEq),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedOperator = value);
            }
          },
        ),

        const SizedBox(height: spacingBase),

        // 閾值輸入
        TextField(
          controller: _thresholdController,
          decoration: InputDecoration(
            labelText: l10n.triggerSensorThresholdLabel,
            border: const OutlineInputBorder(),
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
      ],
    );
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _timeOfDay,
    );
    if (picked != null) {
      setState(() => _timeOfDay = picked);
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _getWeekdayLabel(AppLocalizations l10n, int weekday) {
    return switch (weekday) {
      1 => l10n.triggerWeekdayMon,
      2 => l10n.triggerWeekdayTue,
      3 => l10n.triggerWeekdayWed,
      4 => l10n.triggerWeekdayThu,
      5 => l10n.triggerWeekdayFri,
      6 => l10n.triggerWeekdaySat,
      7 => l10n.triggerWeekdaySun,
      _ => '',
    };
  }

  void _handleSave() {
    final l10n = AppLocalizations.of(context);
    Trigger? trigger;

    switch (_selectedType) {
      case TriggerType.time:
        final timeStr = _formatTimeOfDay(_timeOfDay);
        trigger = Trigger.time(
          timeOfDay: timeStr,
          weekdays: _selectedWeekdays.toList()..sort(),
        );

      case TriggerType.cron:
        final expression = _cronController.text.trim();
        if (expression.isEmpty) {
          _showError(l10n.triggerErrorCronRequired);
          return;
        }
        trigger = Trigger.cron(expression: expression);

      case TriggerType.sensorThreshold:
        final sensorKey = _sensorKeyController.text.trim();
        if (sensorKey.isEmpty) {
          _showError(l10n.triggerErrorSensorKeyRequired);
          return;
        }
        final value = num.tryParse(_thresholdController.text);
        if (value == null) {
          _showError(l10n.triggerErrorThresholdInvalid);
          return;
        }
        trigger = Trigger.sensorThreshold(
          sensorKey: sensorKey,
          operator: _selectedOperator,
          value: value,
        );
    }

    Navigator.pop(context, trigger);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
