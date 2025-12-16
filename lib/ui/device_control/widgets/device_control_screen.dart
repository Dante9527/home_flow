/// 設備控制畫面
///
/// 提供設備控制介面,根據設備類型顯示對應的控制面板
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/responsive/breakpoints.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/device.dart';
import '../../../domain/models/enums.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';
import '../../shared/error_view.dart';
import '../../shared/responsive_builder.dart';
import '../../shared/skeletons/skeleton_container.dart';
import '../../shared/skeletons/skeleton_loader.dart';
import '../../shared/utils/time_formatter.dart';
import '../view_models/device_control_view_model.dart';
import 'camera_control.dart';
import 'device_header.dart';
import 'light_control.dart';
import 'plug_control.dart';
import 'sensor_control.dart';
import 'thermostat_control.dart';

/// 設備控制畫面
///
/// 根據設備類型顯示對應的控制介面:
/// - 燈光: 開關 + 亮度
/// - 溫控器: 開關 + 溫度
/// - 插座: 開關 + 功率資訊
/// - 其他: 僅開關
///
/// 參數:
/// - [deviceId] 設備 ID
///
/// 範例:
/// ```dart
/// GoRoute(
///   path: RoutePaths.deviceControl,
///   builder: (context, state) {
///     final deviceId = state.pathParameters['id']!;
///     return DeviceControlScreen(deviceId: deviceId);
///   },
/// )
/// ```
class DeviceControlScreen extends ConsumerWidget {
  /// 設備 ID
  final String deviceId;

  const DeviceControlScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceAsync = ref.watch(deviceControlViewModelProvider(deviceId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: deviceAsync.whenOrNull(data: (device) => Text(device.name)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () =>
                context.push(RoutePaths.deviceSettingsWithId(deviceId)),
          ),
        ],
      ),
      body: deviceAsync.when(
        data: (device) =>
            _DeviceControlContent(device: device, deviceId: deviceId),
        loading: () => const _DeviceControlSkeletonContent(),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(deviceControlViewModelProvider(deviceId)),
        ),
      ),
    );
  }
}

/// 設備控制內容
class _DeviceControlContent extends ConsumerWidget {
  final Device device;
  final String deviceId;

  const _DeviceControlContent({required this.device, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(
      deviceControlViewModelProvider(deviceId).notifier,
    );

    return ResponsiveBuilder(
      mobile: (context) =>
          _MobileDeviceControl(device: device, notifier: notifier),
      tablet: (context) =>
          _TabletDeviceControl(device: device, notifier: notifier),
    );
  }
}

/// 手機版設備控制
class _MobileDeviceControl extends StatelessWidget {
  final Device device;
  final DeviceControlViewModel notifier;

  const _MobileDeviceControl({required this.device, required this.notifier});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(deviceControlPadding),
      child: Column(
        children: [
          // 設備標題
          DeviceHeader(device: device),
          const SizedBox(height: spacing3xl),

          // 設備控制面板
          _buildControlPanel(),

          // 電池資訊 (如果適用)
          if (device.batteryLevel < batteryLevelFull) ...[
            const SizedBox(height: spacing2xl),
            BatteryIndicator(level: device.batteryLevel),
          ],

          // 最後更新時間
          if (device.lastSeen != null) ...[
            const SizedBox(height: spacingBase),
            _LastSeenInfo(lastSeen: device.lastSeen!),
          ],
        ],
      ),
    );
  }

  Widget _buildControlPanel() {
    return switch (device.type) {
      DeviceType.light => LightControl(
        device: device,
        onToggle: () async => notifier.toggle(),
        onBrightnessChanged: (value) async => notifier.setBrightness(value),
      ),
      DeviceType.thermostat => ThermostatControl(
        device: device,
        onToggle: () async => notifier.toggle(),
        onTemperatureChanged: (value) async => notifier.setTemperature(value),
      ),
      DeviceType.plug => PlugControl(
        device: device,
        onToggle: () async => notifier.toggle(),
      ),
      DeviceType.sensor => SensorControl(device: device),
      DeviceType.camera => CameraControl(device: device),
    };
  }
}

/// 平板版設備控制
class _TabletDeviceControl extends StatelessWidget {
  final Device device;
  final DeviceControlViewModel notifier;

  const _TabletDeviceControl({required this.device, required this.notifier});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: deviceControlMaxWidth),
        child: _MobileDeviceControl(device: device, notifier: notifier),
      ),
    );
  }
}

/// 最後更新時間
class _LastSeenInfo extends StatelessWidget {
  final DateTime lastSeen;

  const _LastSeenInfo({required this.lastSeen});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);
    final timeAgo = _formatTimeAgo(lastSeen, context);

    return Text(
      s.deviceLastSeen(timeAgo),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  String _formatTimeAgo(DateTime dateTime, BuildContext context) {
    return formatRelativeTime(context, dateTime);
  }
}

/// 設備控制骨架屏
class _DeviceControlSkeletonContent extends StatelessWidget {
  const _DeviceControlSkeletonContent();

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(deviceControlPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 設備圖示骨架
              const SkeletonCircle(size: skeletonCircleLarge),
              const SizedBox(height: spacingExtraLarge),

              // 設備名稱骨架
              SkeletonLine(
                width: skeletonWidthExtraLarge,
                height: skeletonTextLarge,
              ),
              const SizedBox(height: spacingSmall),

              // 設備狀態骨架
              SkeletonLine(
                width: skeletonWidthLarge,
                height: skeletonTextSmall,
              ),
              const SizedBox(height: spacing3xl),

              // 主控制按鈕骨架
              const SkeletonCircle(size: skeletonCircleMedium),
              const SizedBox(height: spacing2xl),

              // 滑桿區塊骨架
              Column(
                children: [
                  SkeletonLine(
                    width: skeletonChipWidth,
                    height: skeletonTextTiny,
                  ),
                  const SizedBox(height: spacingSmall),
                  const SkeletonContainer(
                    height: skeletonSliderHeight,
                    borderRadius: radiusSmall,
                  ),
                  const SizedBox(height: spacingSmall),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonLine(
                        width: skeletonWidthSmall,
                        height: skeletonTextTiny,
                      ),
                      SkeletonLine(
                        width: skeletonWidthSmall,
                        height: skeletonTextTiny,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: spacing2xl),

              // 額外控制項骨架
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  3,
                  (_) => Column(
                    children: [
                      const SkeletonCircle(size: skeletonCircleSmall),
                      const SizedBox(height: spacingSmall),
                      SkeletonLine(
                        width: skeletonWidthMedium,
                        height: skeletonTextTiny,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
