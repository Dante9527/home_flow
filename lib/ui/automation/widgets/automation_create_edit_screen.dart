/// 自動化建立/編輯畫面
///
/// 提供自動化建立和編輯的介面
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/tokens/ui_tokens.dart';
import '../../../data/repositories/automation_repository_impl.dart';
import '../../../data/repositories/device_repository_impl.dart';
import '../../../domain/models/automation.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../scene/widgets/action_editor.dart';
import '../../shared/error_view.dart';
import '../../shared/section_header.dart';
import '../view_models/automation_list_view_model.dart';
import 'trigger_editor.dart';

/// 自動化建立/編輯畫面
///
/// 支援:
/// - 建立新自動化
/// - 編輯現有自動化
/// - 新增/編輯/刪除觸發器
/// - 新增/編輯/刪除動作
/// - 拖曳排序動作
///
/// 參數:
/// - [automationId] 自動化 ID,若為 null 則為建立模式
class AutomationCreateEditScreen extends ConsumerStatefulWidget {
  /// 自動化 ID (null 為建立模式)
  final String? automationId;

  const AutomationCreateEditScreen({super.key, this.automationId});

  @override
  ConsumerState<AutomationCreateEditScreen> createState() =>
      _AutomationCreateEditScreenState();
}

class _AutomationCreateEditScreenState
    extends ConsumerState<AutomationCreateEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  List<Trigger> _triggers = [];
  List<AutomationAction> _actions = [];
  bool _isEnabled = true;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  Map<String, String> _availableDevices = {};
  Map<String, String> _availableSensors = {};

  bool get isEditMode => widget.automationId != null;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // 載入設備列表
      final deviceRepo = await ref.read(deviceRepositoryProvider.future);
      final devicesResult = await deviceRepo.getDevices();
      devicesResult.when(
        onOk: (devices) {
          _availableDevices = {for (final d in devices) d.id: d.name};
          // 建立感測器列表 (假設溫度、濕度等感測器)
          final l10n = AppLocalizations.of(context);
          _availableSensors = {
            'temperature': l10n.sensorTemperature,
            'humidity': l10n.sensorHumidity,
            'lightLevel': l10n.sensorLightLevel,
            'motion': l10n.sensorMotion,
          };
        },
        onError: (_) {},
      );

      // 如果是編輯模式,載入自動化資料
      if (isEditMode) {
        final automationRepo = await ref.read(
          automationRepositoryProvider.future,
        );
        final result = await automationRepo.getAutomation(widget.automationId!);
        result.when(
          onOk: (automation) {
            _nameController.text = automation.name;
            _triggers = List.from(automation.triggers);
            _actions = List.from(automation.actions);
            _isEnabled = automation.enabled;
          },
          onError: (error) {
            _error = error.toString();
          },
        );
      }
    } catch (e) {
      _error = e.toString();
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(isEditMode ? s.automationEdit : s.automationCreate),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null && isEditMode) {
      return Scaffold(
        appBar: AppBar(title: Text(s.automationEdit)),
        body: ErrorView(message: _error!, onRetry: _loadData),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? s.automationEdit : s.automationCreate),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _handleSave,
            child: _isSaving
                ? const SizedBox(
                    width: iconBase,
                    height: iconBase,
                    child: CircularProgressIndicator(
                      strokeWidth: borderWidthMedium,
                    ),
                  )
                : Text(s.save),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(spacingBase),
          children: [
            // 基本資訊
            _buildBasicInfoSection(),
            const SizedBox(height: spacingExtraLarge),

            // 觸發器列表
            _buildTriggersSection(),
            const SizedBox(height: spacingExtraLarge),

            // 動作列表
            _buildActionsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: AppLocalizations.of(context).automationBasicInfoSection,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: spacingMedium),
        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).automationNameLabel,
            border: const OutlineInputBorder(),
            hintText: AppLocalizations.of(context).automationNameHint,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return AppLocalizations.of(context).automationNameRequired;
            }
            return null;
          },
        ),
        const SizedBox(height: spacingBase),
        SwitchListTile(
          title: Text(AppLocalizations.of(context).automationEnabledLabel),
          subtitle: Text(
            AppLocalizations.of(context).automationEnabledSubtitle,
          ),
          value: _isEnabled,
          onChanged: (value) => setState(() => _isEnabled = value),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildTriggersSection() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: AppLocalizations.of(context).automationTriggersSection,
          subtitle: AppLocalizations.of(
            context,
          ).automationTriggersCount(_triggers.length),
          padding: EdgeInsets.zero,
          action: IconButton(
            icon: const Icon(Icons.add),
            onPressed: _handleAddTrigger,
            tooltip: AppLocalizations.of(context).automationAddTriggerButton,
          ),
        ),
        const SizedBox(height: spacingMedium),

        if (_triggers.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(spacingExtraLarge),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.sensors_off,
                      size: icon3xl,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(height: spacingMedium),
                    Text(
                      AppLocalizations.of(context).automationNoTriggersTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: spacingSmall),
                    FilledButton.icon(
                      onPressed: _handleAddTrigger,
                      icon: const Icon(Icons.add),
                      label: Text(
                        AppLocalizations.of(context).automationAddTriggerButton,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _triggers.length,
            itemBuilder: (context, index) {
              final trigger = _triggers[index];
              return Card(
                margin: const EdgeInsets.only(bottom: spacingSmall),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    child: Icon(
                      _getTriggerIcon(trigger),
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  title: Text(_getTriggerTitle(trigger)),
                  subtitle: Text(_getTriggerDescription(trigger)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _handleEditTrigger(index),
                        tooltip: AppLocalizations.of(
                          context,
                        ).automationEditTooltip,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _handleRemoveTrigger(index),
                        tooltip: AppLocalizations.of(
                          context,
                        ).automationDeleteTooltip,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildActionsSection() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: AppLocalizations.of(context).automationActionsSection,
          subtitle: AppLocalizations.of(
            context,
          ).automationActionsCount(_actions.length),
          padding: EdgeInsets.zero,
          action: IconButton(
            icon: const Icon(Icons.add),
            onPressed: _handleAddAction,
            tooltip: AppLocalizations.of(context).automationAddActionButton,
          ),
        ),
        const SizedBox(height: spacingMedium),

        if (_actions.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(spacingExtraLarge),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.auto_fix_high,
                      size: icon3xl,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(height: spacingMedium),
                    Text(
                      AppLocalizations.of(context).automationNoActionsTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: spacingSmall),
                    FilledButton.icon(
                      onPressed: _handleAddAction,
                      icon: const Icon(Icons.add),
                      label: Text(
                        AppLocalizations.of(context).automationAddActionButton,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _actions.length,
            onReorder: _handleReorderActions,
            itemBuilder: (context, index) {
              final action = _actions[index];
              return Card(
                key: Key('action-$index'),
                margin: const EdgeInsets.only(bottom: spacingSmall),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: fontWeightBold,
                      ),
                    ),
                  ),
                  title: Text(
                    _availableDevices[action.deviceId] ?? action.deviceId,
                  ),
                  subtitle: Text(_getCommandDescription(action)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _handleEditAction(index),
                        tooltip: AppLocalizations.of(
                          context,
                        ).automationEditTooltip,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _handleRemoveAction(index),
                        tooltip: AppLocalizations.of(
                          context,
                        ).automationDeleteTooltip,
                      ),
                      ReorderableDragStartListener(
                        index: index,
                        child: const Icon(Icons.drag_handle),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  IconData _getTriggerIcon(Trigger trigger) {
    return trigger.when(
      time: (timeOfDay, weekdays) => Icons.schedule,
      cron: (expression) => Icons.event_repeat,
      sensorThreshold: (sensorKey, op, value) => Icons.sensors,
    );
  }

  String _getTriggerTitle(Trigger trigger) {
    final l10n = AppLocalizations.of(context);
    return trigger.when(
      time: (timeOfDay, weekdays) => l10n.automationTriggerTypeTime,
      cron: (expression) => l10n.automationTriggerTypeCron,
      sensorThreshold: (sensorKey, op, value) =>
          l10n.automationTriggerTypeSensor,
    );
  }

  String _getTriggerDescription(Trigger trigger) {
    final l10n = AppLocalizations.of(context);
    return trigger.when(
      time: (timeOfDay, weekdays) {
        if (weekdays.isEmpty) {
          return '${l10n.automationWeekdayEveryDay} $timeOfDay';
        }
        final weekdayStr = _formatWeekdays(weekdays);
        return '$weekdayStr $timeOfDay';
      },
      cron: (expression) => expression,
      sensorThreshold: (sensorKey, operator, value) =>
          '$sensorKey $operator $value',
    );
  }

  String _formatWeekdays(List<int> weekdays) {
    final l10n = AppLocalizations.of(context);
    if (weekdays.length == 7) return l10n.automationWeekdayEveryDay;
    if (weekdays.length == 5 && weekdays.every((d) => d >= 1 && d <= 5)) {
      return l10n.automationWeekdayWorkdays;
    }
    if (weekdays.length == 2 && weekdays.contains(6) && weekdays.contains(7)) {
      return l10n.automationWeekdayWeekend;
    }

    return weekdays
        .map((d) {
          return switch (d) {
            1 => l10n.triggerWeekdayMon,
            2 => l10n.triggerWeekdayTue,
            3 => l10n.triggerWeekdayWed,
            4 => l10n.triggerWeekdayThu,
            5 => l10n.triggerWeekdayFri,
            6 => l10n.triggerWeekdaySat,
            7 => l10n.triggerWeekdaySun,
            _ => '',
          };
        })
        .where((s) => s.isNotEmpty)
        .join(', ');
  }

  String _getCommandDescription(AutomationAction action) {
    final l10n = AppLocalizations.of(context);
    return switch (action.command) {
      CommandType.toggle => l10n.automationCommandToggle,
      CommandType.setLevel => l10n.automationCommandSetBrightness(
        (action.payload['level'] as int?) ?? 0,
      ),
      CommandType.setMode => l10n.automationCommandSetMode(
        (action.payload['mode'] as String?) ??
            l10n.automationCommandDefaultValue,
      ),
    };
  }

  Future<void> _handleAddTrigger() async {
    final result = await showTriggerEditorDialog(
      context,
      availableSensors: _availableSensors,
    );

    if (result != null) {
      setState(() => _triggers.add(result));
    }
  }

  Future<void> _handleEditTrigger(int index) async {
    final trigger = _triggers[index];
    final result = await showTriggerEditorDialog(
      context,
      trigger: trigger,
      availableSensors: _availableSensors,
    );

    if (result != null) {
      setState(() => _triggers[index] = result);
    }
  }

  void _handleRemoveTrigger(int index) {
    setState(() => _triggers.removeAt(index));
  }

  Future<void> _handleAddAction() async {
    final result = await showActionEditorDialog(
      context,
      availableDevices: _availableDevices,
    );

    if (result != null) {
      setState(() {
        _actions.add(
          SceneAction(
            deviceId: result.deviceId,
            command: result.command,
            payload: result.payload,
            order: _actions.length,
            delayMs: result.delayMs,
          ),
        );
      });
    }
  }

  Future<void> _handleEditAction(int index) async {
    final action = _actions[index];
    final result = await showActionEditorDialog(
      context,
      action: action,
      availableDevices: _availableDevices,
    );

    if (result != null) {
      setState(() {
        _actions[index] = SceneAction(
          deviceId: result.deviceId,
          command: result.command,
          payload: result.payload,
          order: action.order,
          delayMs: result.delayMs,
        );
      });
    }
  }

  void _handleRemoveAction(int index) {
    setState(() => _actions.removeAt(index));
  }

  void _handleReorderActions(int oldIndex, int newIndex) {
    setState(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = _actions.removeAt(oldIndex);
      _actions.insert(newIndex, item);

      // 更新 order
      _actions = _actions.asMap().entries.map((entry) {
        return entry.value.copyWith(order: entry.key);
      }).toList();
    });
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final s = AppLocalizations.of(context);

    if (_triggers.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.automationAtLeastOneTrigger)));
      return;
    }

    if (_actions.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.automationAtLeastOneAction)));
      return;
    }

    setState(() => _isSaving = true);

    try {
      final automationRepo = await ref.read(
        automationRepositoryProvider.future,
      );
      final automation = Automation(
        id:
            widget.automationId ??
            'auto-${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        triggers: _triggers,
        actions: _actions,
        enabled: _isEnabled,
      );

      final result = isEditMode
          ? await automationRepo.updateAutomation(automation)
          : await automationRepo.createAutomation(automation);

      result.when(
        onOk: (_) {
          // 重新整理自動化列表
          ref.invalidate(automationListViewModelProvider);

          if (mounted) {
            context.pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isEditMode ? s.automationUpdated : s.automationCreated,
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        onError: (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(s.automationSaveFailed(error.toString())),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.automationSaveFailed(e.toString())),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
