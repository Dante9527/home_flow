/// 場景動作編輯器
///
/// 提供編輯場景動作的對話框元件
library;

import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/constants/lighting_constants.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/scene.dart';
import '../../../l10n/app_localizations.dart';

/// 動作編輯結果
class ActionEditResult {
  /// 設備 ID
  final String deviceId;

  /// 指令類型
  final CommandType command;

  /// 指令參數
  final Map<String, Object?> payload;

  /// 延遲時間 (毫秒)
  final int delayMs;

  const ActionEditResult({
    required this.deviceId,
    required this.command,
    this.payload = const {},
    this.delayMs = 0,
  });
}

/// 顯示動作編輯對話框
///
/// 參數:
/// - [context] BuildContext
/// - [action] 要編輯的動作,若為 null 則為新增模式
/// - [availableDevices] 可選的設備列表 (deviceId -> deviceName)
///
/// 返回:
/// - [ActionEditResult] 如果用戶確認編輯
/// - `null` 如果用戶取消
Future<ActionEditResult?> showActionEditorDialog(
  BuildContext context, {
  SceneAction? action,
  Map<String, String> availableDevices = const {},
}) async {
  return showDialog<ActionEditResult>(
    context: context,
    builder: (context) =>
        ActionEditorDialog(action: action, availableDevices: availableDevices),
  );
}

/// 動作編輯對話框
class ActionEditorDialog extends StatefulWidget {
  /// 要編輯的動作 (null 為新增模式)
  final SceneAction? action;

  /// 可選的設備列表
  final Map<String, String> availableDevices;

  const ActionEditorDialog({
    super.key,
    this.action,
    this.availableDevices = const {},
  });

  @override
  State<ActionEditorDialog> createState() => _ActionEditorDialogState();
}

class _ActionEditorDialogState extends State<ActionEditorDialog> {
  late TextEditingController _deviceIdController;
  late CommandType _selectedCommand;
  late TextEditingController _levelController;
  late TextEditingController _modeController;
  late TextEditingController _delayController;

  bool get isEditMode => widget.action != null;

  @override
  void initState() {
    super.initState();

    final action = widget.action;
    _deviceIdController = TextEditingController(text: action?.deviceId ?? '');
    _selectedCommand = action?.command ?? CommandType.toggle;
    _levelController = TextEditingController(
      text: action?.payload['level']?.toString() ?? maxBrightness.toString(),
    );
    _modeController = TextEditingController(
      text: action?.payload['mode']?.toString() ?? '',
    );
    _delayController = TextEditingController(
      text: action?.delayMs.toString() ?? defaultSceneActionDelayMs.toString(),
    );
  }

  @override
  void dispose() {
    _deviceIdController.dispose();
    _levelController.dispose();
    _modeController.dispose();
    _delayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(isEditMode ? s.sceneEditAction : s.sceneAddAction),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 設備選擇
            if (widget.availableDevices.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _deviceIdController.text.isEmpty
                    ? null
                    : _deviceIdController.text,
                decoration: InputDecoration(
                  labelText: s.sceneSelectDevice,
                  border: const OutlineInputBorder(),
                ),
                items: widget.availableDevices.entries.map((entry) {
                  return DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    _deviceIdController.text = value;
                  }
                },
              )
            else
              TextField(
                controller: _deviceIdController,
                decoration: InputDecoration(
                  labelText: s.deviceSettingsId,
                  border: const OutlineInputBorder(),
                  hintText: s.sceneDeviceIdHint,
                ),
              ),

            const SizedBox(height: spacingBase),

            // 指令類型
            Text(s.sceneCommandType, style: theme.textTheme.labelLarge),
            const SizedBox(height: spacingSmall),
            SegmentedButton<CommandType>(
              segments: [
                ButtonSegment(
                  value: CommandType.toggle,
                  label: Text(s.sceneCommandToggleShort),
                  icon: const Icon(Icons.power_settings_new),
                ),
                ButtonSegment(
                  value: CommandType.setLevel,
                  label: Text(s.deviceBrightness),
                  icon: const Icon(Icons.brightness_6),
                ),
                ButtonSegment(
                  value: CommandType.setMode,
                  label: Text(s.deviceMode),
                  icon: const Icon(Icons.tune),
                ),
              ],
              selected: {_selectedCommand},
              onSelectionChanged: (selected) {
                setState(() => _selectedCommand = selected.first);
              },
            ),

            const SizedBox(height: spacingBase),

            // 指令參數
            if (_selectedCommand == CommandType.setLevel) ...[
              TextField(
                controller: _levelController,
                decoration: InputDecoration(
                  labelText: s.sceneBrightnessHint,
                  border: const OutlineInputBorder(),
                  suffixText: '%',
                ),
                keyboardType: TextInputType.number,
              ),
            ],

            if (_selectedCommand == CommandType.setMode) ...[
              TextField(
                controller: _modeController,
                decoration: InputDecoration(
                  labelText: s.deviceMode,
                  border: const OutlineInputBorder(),
                  hintText: s.sceneModeHint,
                ),
              ),
            ],

            const SizedBox(height: spacingBase),

            // 延遲時間
            TextField(
              controller: _delayController,
              decoration: InputDecoration(
                labelText: s.sceneActionDelay,
                border: const OutlineInputBorder(),
                suffixText: s.unitMs,
                helperText: s.sceneActionDelayHint,
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _handleSave,
          child: Text(isEditMode ? s.save : s.add),
        ),
      ],
    );
  }

  void _handleSave() {
    final deviceId = _deviceIdController.text.trim();
    if (deviceId.isEmpty) {
      final s = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.sceneDeviceIdRequired)));
      return;
    }

    Map<String, Object?> payload = {};
    if (_selectedCommand == CommandType.setLevel) {
      final level = int.tryParse(_levelController.text) ?? maxBrightness;
      payload = {'level': level.clamp(minBrightness, maxBrightness)};
    } else if (_selectedCommand == CommandType.setMode) {
      final mode = _modeController.text.trim();
      if (mode.isNotEmpty) {
        payload = {'mode': mode};
      }
    }

    final delayMs = int.tryParse(_delayController.text) ?? 0;

    Navigator.pop(
      context,
      ActionEditResult(
        deviceId: deviceId,
        command: _selectedCommand,
        payload: payload,
        delayMs: delayMs.clamp(0, maxSceneActionDelayMs),
      ),
    );
  }
}
