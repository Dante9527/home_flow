/// 設備設定畫面
///
/// 提供設備詳細設定介面,包含名稱編輯、房間歸屬等功能
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/device.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/room.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/error_view.dart';
import '../../shared/extensions/enum_extensions.dart';
import '../../shared/utils/time_formatter.dart';
import '../view_models/device_settings_view_model.dart';

/// 設備設定畫面
///
/// 提供設備設定介面:
/// - 設備名稱編輯
/// - 房間歸屬選擇
/// - 設備資訊顯示
///
/// 參數:
/// - [deviceId] 設備 ID
///
/// 範例:
/// ```dart
/// GoRoute(
///   path: RoutePaths.deviceSettings,
///   builder: (context, state) {
///     final deviceId = state.pathParameters['id']!;
///     return DeviceSettingsScreen(deviceId: deviceId);
///   },
/// )
/// ```
class DeviceSettingsScreen extends ConsumerWidget {
  /// 設備 ID
  final String deviceId;

  const DeviceSettingsScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    final settingsAsync = ref.watch(deviceSettingsViewModelProvider(deviceId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(s.deviceSettingsTitle),
      ),
      body: settingsAsync.when(
        data: (state) =>
            _DeviceSettingsContent(state: state, deviceId: deviceId),
        loading: () => const _DeviceSettingsSkeleton(),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(deviceSettingsViewModelProvider(deviceId)),
        ),
      ),
    );
  }
}

/// 設備設定內容
class _DeviceSettingsContent extends ConsumerStatefulWidget {
  final DeviceSettingsState state;
  final String deviceId;

  const _DeviceSettingsContent({required this.state, required this.deviceId});

  @override
  ConsumerState<_DeviceSettingsContent> createState() =>
      _DeviceSettingsContentState();
}

class _DeviceSettingsContentState
    extends ConsumerState<_DeviceSettingsContent> {
  late TextEditingController _nameController;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.state.device.name);
  }

  @override
  void didUpdateWidget(covariant _DeviceSettingsContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.device.name != widget.state.device.name) {
      _nameController.text = widget.state.device.name;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    final notifier = ref.read(
      deviceSettingsViewModelProvider(widget.deviceId).notifier,
    );
    final success = await notifier.updateDeviceName(_nameController.text);

    if (mounted) {
      setState(() {
        _isSaving = false;
        if (success) _isEditing = false;
      });

      if (!success) {
        final s = AppLocalizations.of(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.deviceNameUpdateFailed)));
      }
    }
  }

  Future<void> _updateRoom(String? roomId) async {
    setState(() => _isSaving = true);

    final notifier = ref.read(
      deviceSettingsViewModelProvider(widget.deviceId).notifier,
    );
    final success = await notifier.updateDeviceRoom(roomId);

    if (mounted) {
      setState(() => _isSaving = false);

      if (!success) {
        final s = AppLocalizations.of(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.deviceRoomUpdateFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final device = widget.state.device;
    final rooms = widget.state.availableRooms;

    return ListView(
      padding: const EdgeInsets.all(spacingBase),
      children: [
        // 設備名稱區塊
        _DeviceNameSection(
          device: device,
          nameController: _nameController,
          isEditing: _isEditing,
          isSaving: _isSaving,
          onEditPressed: () => setState(() => _isEditing = true),
          onCancelPressed: () {
            setState(() => _isEditing = false);
            _nameController.text = device.name;
          },
          onSavePressed: _saveName,
        ),
        const SizedBox(height: spacingExtraLarge),

        // 房間歸屬區塊
        _RoomAssignmentSection(
          device: device,
          availableRooms: rooms,
          isSaving: _isSaving,
          onRoomChanged: _updateRoom,
        ),
        const SizedBox(height: spacingExtraLarge),

        // 設備資訊區塊
        _DeviceInfoSection(device: device),
      ],
    );
  }
}

/// 設備名稱區塊
class _DeviceNameSection extends StatelessWidget {
  final Device device;
  final TextEditingController nameController;
  final bool isEditing;
  final bool isSaving;
  final VoidCallback onEditPressed;
  final VoidCallback onCancelPressed;
  final VoidCallback onSavePressed;

  const _DeviceNameSection({
    required this.device,
    required this.nameController,
    required this.isEditing,
    required this.isSaving,
    required this.onEditPressed,
    required this.onCancelPressed,
    required this.onSavePressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.deviceSettingsName,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: fontWeightSemiBold,
              ),
            ),
            const SizedBox(height: spacingMedium),
            if (isEditing)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        hintText: s.deviceSettingsNameHint,
                        border: const OutlineInputBorder(),
                      ),
                      enabled: !isSaving,
                      autofocus: true,
                      onSubmitted: (_) => onSavePressed(),
                    ),
                  ),
                  const SizedBox(width: spacingSmall),
                  IconButton(
                    icon: isSaving
                        ? const SizedBox(
                            width: iconSmall,
                            height: iconSmall,
                            child: CircularProgressIndicator(
                              strokeWidth: progressIndicatorStrokeWidth,
                            ),
                          )
                        : const Icon(Icons.check),
                    onPressed: isSaving ? null : onSavePressed,
                    color: theme.colorScheme.primary,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: isSaving ? null : onCancelPressed,
                  ),
                ],
              )
            else
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(device.name, style: theme.textTheme.bodyLarge),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: onEditPressed,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 房間歸屬區塊
class _RoomAssignmentSection extends StatelessWidget {
  final Device device;
  final List<Room> availableRooms;
  final bool isSaving;
  final ValueChanged<String?> onRoomChanged;

  const _RoomAssignmentSection({
    required this.device,
    required this.availableRooms,
    required this.isSaving,
    required this.onRoomChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.deviceSettingsRoom,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: fontWeightSemiBold,
              ),
            ),
            const SizedBox(height: spacingMedium),
            DropdownButtonFormField<String?>(
              initialValue: device.roomId,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: spacingBase,
                  vertical: spacingMedium,
                ),
              ),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(s.deviceSettingsRoomUnassigned),
                ),
                ...availableRooms.map(
                  (room) => DropdownMenuItem<String?>(
                    value: room.id,
                    child: Text(room.name),
                  ),
                ),
              ],
              onChanged: isSaving ? null : onRoomChanged,
            ),
          ],
        ),
      ),
    );
  }
}

/// 設備資訊區塊
class _DeviceInfoSection extends StatelessWidget {
  final Device device;

  const _DeviceInfoSection({required this.device});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.deviceSettingsInfo,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: fontWeightSemiBold,
              ),
            ),
            const SizedBox(height: spacingBase),

            // 設備 ID
            _InfoRow(
              icon: Icons.fingerprint,
              label: s.deviceSettingsId,
              value: device.id,
            ),
            const Divider(height: dividerHeightLarge),

            // 設備類型
            _InfoRow(
              icon: _getDeviceTypeIcon(device.type),
              label: s.deviceSettingsType,
              value: device.type.localizedName(context),
            ),
            const Divider(height: dividerHeightLarge),

            // 連線狀態
            _InfoRow(
              icon: Icons.wifi,
              label: s.deviceSettingsStatus,
              value: device.connectionStatus.localizedName(context),
              valueColor: device.connectionStatus.color(context),
            ),

            // 電池電量 (如果有)
            if (device.batteryLevel < batteryLevelFull) ...[
              const Divider(height: dividerHeightLarge),
              _InfoRow(
                icon: _getBatteryIcon(device.batteryLevel),
                label: s.deviceSettingsBattery,
                value: '${device.batteryLevel}%',
                valueColor: _getBatteryColor(context, device.batteryLevel),
              ),
            ],

            // 最後更新時間
            if (device.lastSeen != null) ...[
              const Divider(height: dividerHeightLarge),
              _InfoRow(
                icon: Icons.access_time,
                label: s.deviceSettingsLastSeen,
                value: formatRelativeTime(context, device.lastSeen!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getDeviceTypeIcon(DeviceType type) {
    return switch (type) {
      DeviceType.light => Icons.lightbulb_outline,
      DeviceType.thermostat => Icons.thermostat,
      DeviceType.plug => Icons.power,
      DeviceType.sensor => Icons.sensors,
      DeviceType.camera => Icons.videocam,
    };
  }

  IconData _getBatteryIcon(int level) {
    if (level >= 80) return Icons.battery_full;
    if (level >= 50) return Icons.battery_5_bar;
    if (level >= 20) return Icons.battery_3_bar;
    return Icons.battery_1_bar;
  }

  Color _getBatteryColor(BuildContext context, int level) {
    if (level >= 50) return batteryHigh;
    if (level >= 20) return batteryMedium;
    return Theme.of(context).colorScheme.error;
  }
}

/// 資訊列
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: iconBase, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: spacingMedium),
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: fontWeightMedium,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

/// 設備設定骨架畫面
class _DeviceSettingsSkeleton extends StatelessWidget {
  const _DeviceSettingsSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(spacingBase),
      children: [
        // 名稱區塊骨架
        Card(
          elevation: 0,
          color: theme.colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(spacingBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: skeletonWidthMedium,
                  height: skeletonTextSmall,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(radiusSmall),
                  ),
                ),
                const SizedBox(height: spacingBase),
                Container(
                  width: double.infinity,
                  height: listItemHeightCompact,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(buttonRadius),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: spacingExtraLarge),

        // 房間區塊骨架
        Card(
          elevation: 0,
          color: theme.colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(spacingBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: labelWidth,
                  height: skeletonTextSmall,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(radiusSmall),
                  ),
                ),
                const SizedBox(height: spacingBase),
                Container(
                  width: double.infinity,
                  height: listItemHeightCompact,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(buttonRadius),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: spacingExtraLarge),

        // 資訊區塊骨架
        Card(
          elevation: 0,
          color: theme.colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(spacingBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: skeletonWidthMedium,
                  height: skeletonTextSmall,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(radiusSmall),
                  ),
                ),
                const SizedBox(height: spacingExtraLarge),
                for (int i = 0; i < 4; i++) ...[
                  Row(
                    children: [
                      Container(
                        width: skeletonIconSmall,
                        height: skeletonIconSmall,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: spacingMedium),
                      Expanded(
                        child: Container(
                          height: skeletonTextSmall,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(radiusSmall),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (i < 3) const SizedBox(height: spacingExtraLarge),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
