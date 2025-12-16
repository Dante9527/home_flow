/// 場景建立/編輯畫面
///
/// 提供場景建立和編輯的介面
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/constants/lighting_constants.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../data/repositories/device_repository_impl.dart';
import '../../../data/repositories/scene_repository_impl.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/error_view.dart';
import '../../shared/section_header.dart';
import '../view_models/scene_list_view_model.dart';
import 'action_editor.dart';

/// 場景建立/編輯畫面
///
/// 支援:
/// - 建立新場景
/// - 編輯現有場景
/// - 新增/編輯/刪除動作
/// - 拖曳排序動作
///
/// 參數:
/// - [sceneId] 場景 ID,若為 null 則為建立模式
class SceneCreateEditScreen extends ConsumerStatefulWidget {
  /// 場景 ID (null 為建立模式)
  final String? sceneId;

  const SceneCreateEditScreen({super.key, this.sceneId});

  @override
  ConsumerState<SceneCreateEditScreen> createState() =>
      _SceneCreateEditScreenState();
}

class _SceneCreateEditScreenState extends ConsumerState<SceneCreateEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  List<SceneAction> _actions = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  Map<String, String> _availableDevices = {};

  bool get isEditMode => widget.sceneId != null;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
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
        },
        onError: (_) {},
      );

      // 如果是編輯模式,載入場景資料
      if (isEditMode) {
        final sceneRepo = await ref.read(sceneRepositoryProvider.future);
        final result = await sceneRepo.getScene(widget.sceneId!);
        result.when(
          onOk: (scene) {
            _nameController.text = scene.name;
            _descriptionController.text = scene.description ?? '';
            _actions = List.from(scene.actions);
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
        appBar: AppBar(title: Text(isEditMode ? s.sceneEdit : s.sceneCreate)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null && isEditMode) {
      return Scaffold(
        appBar: AppBar(title: Text(s.sceneEdit)),
        body: ErrorView(message: _error!, onRetry: _loadData),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? s.sceneEdit : s.sceneCreate),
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
                      strokeWidth: progressIndicatorStrokeWidth,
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

            // 動作列表
            _buildActionsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    final s = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: s.sceneBasicInfo, padding: EdgeInsets.zero),
        const SizedBox(height: spacingMedium),
        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: s.sceneName,
            border: const OutlineInputBorder(),
            hintText: s.sceneNameHint,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return s.sceneNameRequired;
            }
            return null;
          },
        ),
        const SizedBox(height: spacingBase),
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: s.sceneDescription,
            border: const OutlineInputBorder(),
            hintText: s.sceneDescriptionHint,
          ),
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildActionsSection() {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: s.sceneActions,
          subtitle: s.sceneActionsCount(_actions.length),
          padding: EdgeInsets.zero,
          action: IconButton(
            icon: const Icon(Icons.add),
            onPressed: _handleAddAction,
            tooltip: s.sceneAddAction,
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
                      s.sceneEmpty,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: spacingSmall),
                    FilledButton.icon(
                      onPressed: _handleAddAction,
                      icon: const Icon(Icons.add),
                      label: Text(s.sceneAddAction),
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
                        tooltip: '編輯',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _handleRemoveAction(index),
                        tooltip: '刪除',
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

  String _getCommandDescription(SceneAction action) {
    final s = AppLocalizations.of(context);
    return switch (action.command) {
      CommandType.toggle => s.sceneCommandToggle,
      CommandType.setLevel => s.sceneCommandSetLevel(
        (action.payload['level'] as int?) ?? minBrightness,
      ),
      CommandType.setMode => s.sceneCommandSetMode(
        (action.payload['mode'] as String?) ?? 'N/A',
      ),
    };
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

    if (_actions.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.sceneAtLeastOneActionRequired)));
      return;
    }

    setState(() => _isSaving = true);

    try {
      final sceneRepo = await ref.read(sceneRepositoryProvider.future);
      final scene = Scene.create(
        id: widget.sceneId ?? 'scene-${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        actions: _actions,
      );

      final result = isEditMode
          ? await sceneRepo.updateScene(scene)
          : await sceneRepo.createScene(scene);

      result.when(
        onOk: (_) {
          // 重新整理場景列表
          ref.invalidate(sceneListViewModelProvider);

          if (mounted) {
            context.pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isEditMode ? s.sceneUpdated : s.sceneCreated),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        onError: (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(s.sceneSaveFailed(error.toString())),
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
            content: Text(s.sceneSaveFailed(e.toString())),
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
