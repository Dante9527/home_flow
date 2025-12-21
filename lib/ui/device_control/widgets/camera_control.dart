/// 攝影機控制面板
///
/// 提供攝影機設備的控制介面，包含預覽畫面和基本控制功能
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/device.dart';
import '../../../l10n/app_localizations.dart';
import 'camera_fullscreen_dialog.dart';

/// 攝影機預覽長寬比 (16:9)
const double _kVideoAspectRatio = 16 / 9;

/// 攝影機控制面板
///
/// 顯示攝影機的預覽畫面和控制選項:
/// - 即時預覽（佔位）
/// - 錄影控制
/// - 截圖功能
/// - 設定選項
///
/// 參數:
/// - [device] 攝影機設備資料
/// - [onToggleRecording] 切換錄影回調
/// - [onSnapshot] 截圖回調
///
/// 範例:
/// ```dart
/// CameraControl(
///   device: cameraDevice,
///   onToggleRecording: () async => await deviceNotifier.toggleRecording(),
///   onSnapshot: () async => await deviceNotifier.takeSnapshot(),
/// )
/// ```
class CameraControl extends StatelessWidget {
  /// 攝影機設備
  final Device device;

  /// 切換錄影回調
  final Future<void> Function()? onToggleRecording;

  /// 截圖回調
  final Future<void> Function()? onSnapshot;

  const CameraControl({
    super.key,
    required this.device,
    this.onToggleRecording,
    this.onSnapshot,
  });

  @override
  Widget build(BuildContext context) {
    final isRecording = device.properties['is_recording'] == true;
    final isOnline = device.connectionStatus.name == 'online';

    return Column(
      children: [
        // 預覽畫面
        _CameraPreview(device: device, isOnline: isOnline),
        const SizedBox(height: spacingExtraLarge),

        // 控制按鈕
        _CameraControls(
          device: device,
          isOnline: isOnline,
          isRecording: isRecording,
          onToggleRecording: onToggleRecording,
          onSnapshot: onSnapshot,
        ),
        const SizedBox(height: spacingExtraLarge),

        // 攝影機資訊
        _CameraInfo(device: device),
      ],
    );
  }
}

/// 攝影機預覽畫面
class _CameraPreview extends StatelessWidget {
  final Device device;
  final bool isOnline;

  const _CameraPreview({required this.device, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return AspectRatio(
      aspectRatio: _kVideoAspectRatio,
      child: Card(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        color: theme.colorScheme.surfaceContainerHighest,
        child: Stack(
          children: [
            // 預覽佔位
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isOnline ? Icons.videocam : Icons.videocam_off,
                    size: icon4xl,
                    color: isOnline
                        ? theme.colorScheme.onSurfaceVariant
                        : theme.colorScheme.error,
                  ),
                  const SizedBox(height: spacingBase),
                  Text(
                    isOnline ? s.cameraLivePreview : s.cameraOffline,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: spacingSmall),
                  Text(
                    isOnline
                        ? s.cameraPreviewDeveloping
                        : s.cameraCheckConnection,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            // 錄影指示器
            if (device.properties['is_recording'] == true)
              Positioned(
                top: spacingMedium,
                left: spacingMedium,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: spacingSmall,
                    vertical: spacingExtraSmall,
                  ),
                  decoration: BoxDecoration(
                    color: app_colors.error,
                    borderRadius: BorderRadius.circular(radiusSmall),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: skeletonStatusIndicatorSize,
                        height: skeletonStatusIndicatorSize,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: fullscreenForeground,
                        ),
                      ),
                      const SizedBox(width: spacingMini),
                      Text(
                        s.cameraRecIndicator,
                        style: TextStyle(
                          color: fullscreenForeground,
                          fontSize: Theme.of(
                            context,
                          ).textTheme.labelSmall?.fontSize,
                          fontWeight: fontWeightBold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // 時間戳（使用 Timer 每秒更新，避免每次 build 重算）
            Positioned(
              bottom: spacingMedium,
              right: spacingMedium,
              child: _LiveTimestamp(
                textStyle: TextStyle(
                  color: fullscreenForeground,
                  fontSize: theme.textTheme.labelSmall?.fontSize,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 攝影機控制按鈕
class _CameraControls extends StatelessWidget {
  final Device device;
  final bool isOnline;
  final bool isRecording;
  final Future<void> Function()? onToggleRecording;
  final Future<void> Function()? onSnapshot;

  const _CameraControls({
    required this.device,
    required this.isOnline,
    required this.isRecording,
    this.onToggleRecording,
    this.onSnapshot,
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // 錄影按鈕
            _ControlButton(
              icon: isRecording ? Icons.stop : Icons.fiber_manual_record,
              label: isRecording
                  ? s.cameraStopRecording
                  : s.cameraStartRecording,
              color: isRecording ? app_colors.error : theme.colorScheme.primary,
              onPressed: isOnline ? onToggleRecording : null,
            ),

            // 截圖按鈕
            _ControlButton(
              icon: Icons.camera_alt,
              label: s.cameraSnapshot,
              color: theme.colorScheme.secondary,
              onPressed: isOnline ? onSnapshot : null,
            ),

            // 全螢幕按鈕
            _ControlButton(
              icon: Icons.fullscreen,
              label: s.cameraFullscreen,
              color: theme.colorScheme.tertiary,
              onPressed: isOnline
                  ? () => showCameraFullscreenDialog(context, device: device)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// 控制按鈕
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = onPressed != null;

    return Column(
      children: [
        IconButton.filled(
          onPressed: onPressed,
          icon: Icon(icon),
          iconSize: iconExtraLarge,
          style: IconButton.styleFrom(
            backgroundColor: isEnabled
                ? color
                : theme.colorScheme.surfaceContainerHighest,
            foregroundColor: isEnabled
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
            padding: const EdgeInsets.all(cardPadding),
          ),
        ),
        const SizedBox(height: spacingSmall),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isEnabled
                ? theme.colorScheme.onSurface
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// 攝影機資訊
class _CameraInfo extends StatelessWidget {
  final Device device;

  const _CameraInfo({required this.device});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);
    final properties = device.properties;

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.cameraInfo,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: fontWeightSemiBold,
              ),
            ),
            const SizedBox(height: spacingBase),

            // 解析度
            _InfoRow(
              icon: Icons.aspect_ratio,
              label: s.cameraResolution,
              value: (properties['resolution'] as String?) ?? '1080p',
            ),
            const Divider(height: dividerHeightLarge),

            // 夜視模式
            _InfoRow(
              icon: Icons.nightlight_round,
              label: s.cameraNightVision,
              value: properties['night_vision'] == true
                  ? s.cameraOn
                  : s.cameraOff,
            ),
            const Divider(height: dividerHeightLarge),

            // 移動偵測
            _InfoRow(
              icon: Icons.motion_photos_on,
              label: s.cameraMotionDetection,
              value: properties['motion_detection'] == true
                  ? s.cameraOn
                  : s.cameraOff,
            ),
            const Divider(height: dividerHeightLarge),

            // 儲存空間
            _InfoRow(
              icon: Icons.sd_storage,
              label: s.cameraStorage,
              value: _formatStorage(properties['storage_used'] as num?),
            ),
          ],
        ),
      ),
    );
  }

  String _formatStorage(num? usedGB) {
    if (usedGB == null) return '-- / $defaultCameraStorageGB GB';
    return '${usedGB.toStringAsFixed(1)} / $defaultCameraStorageGB GB';
  }
}

/// 資訊列
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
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
          ),
        ),
      ],
    );
  }
}

/// 即時時間戳 Widget
///
/// 使用 Timer.periodic 每秒更新時間，避免每次 parent build 時重新計算。
class _LiveTimestamp extends StatefulWidget {
  final TextStyle? textStyle;

  const _LiveTimestamp({this.textStyle});

  @override
  State<_LiveTimestamp> createState() => _LiveTimestampState();
}

class _LiveTimestampState extends State<_LiveTimestamp> {
  late Timer _timer;
  late String _currentTime;

  @override
  void initState() {
    super.initState();
    _currentTime = _formatTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _currentTime = _formatTime());
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatTime() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: spacingSmall,
        vertical: spacingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: fullscreenOverlay,
        borderRadius: BorderRadius.circular(radiusSmall),
      ),
      child: Text(_currentTime, style: widget.textStyle),
    );
  }
}
