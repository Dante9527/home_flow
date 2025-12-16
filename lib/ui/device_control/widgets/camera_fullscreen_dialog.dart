/// 攝影機全螢幕預覽對話框
///
/// 提供全螢幕的攝影機預覽畫面，支援關閉手勢和控制按鈕
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/device.dart';
import '../../../l10n/app_localizations.dart';

/// 顯示攝影機全螢幕預覽
///
/// 進入沉浸模式並以橫向顯示攝影機預覽畫面。
/// 關閉時自動恢復正常螢幕模式。
///
/// 參數:
/// - [context] BuildContext
/// - [device] 攝影機設備
///
/// 範例:
/// ```dart
/// showCameraFullscreenDialog(context, device: cameraDevice);
/// ```
Future<void> showCameraFullscreenDialog(
  BuildContext context, {
  required Device device,
}) async {
  // 進入全螢幕沉浸模式
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  if (context.mounted) {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: fullscreenBackground,
      useSafeArea: false,
      builder: (context) => _CameraFullscreenDialog(device: device),
    );
  }

  // 恢復正常螢幕模式
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
}

/// 全螢幕預覽對話框
class _CameraFullscreenDialog extends StatefulWidget {
  final Device device;

  const _CameraFullscreenDialog({required this.device});

  @override
  State<_CameraFullscreenDialog> createState() =>
      _CameraFullscreenDialogState();
}

class _CameraFullscreenDialogState extends State<_CameraFullscreenDialog> {
  bool _showControls = true;

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: fullscreenBackground,
      child: GestureDetector(
        onTap: () => setState(() => _showControls = !_showControls),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 預覽畫面 (佔位)
            _CameraPreviewPlaceholder(device: widget.device),

            // 控制層
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: animationControlFade,
              child: IgnorePointer(
                ignoring: !_showControls,
                child: _ControlOverlay(
                  device: widget.device,
                  onClose: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 預覽佔位畫面
class _CameraPreviewPlaceholder extends StatelessWidget {
  final Device device;

  const _CameraPreviewPlaceholder({required this.device});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.videocam,
            size: iconPreviewPlaceholder,
            color: fullscreenForegroundSecondary,
          ),
          SizedBox(height: spacingExtraLarge),
          Text(
            device.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: fullscreenForeground,
              fontWeight: fontWeightMedium,
            ),
          ),
          SizedBox(height: spacingSmall),
          Text(
            s.cameraPreviewDeveloping,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: fullscreenForegroundSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 控制層
class _ControlOverlay extends StatelessWidget {
  final Device device;
  final VoidCallback onClose;

  const _ControlOverlay({required this.device, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).padding;

    return Stack(
      children: [
        // 頂部漸層
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: fullscreenOverlayHeight,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  fullscreenBackground.withValues(alpha: opacityVeryHeavy),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // 關閉按鈕 (右上角)
        Positioned(
          top: padding.top + fullscreenButtonPadding,
          right: fullscreenButtonPadding,
          child: IconButton(
            icon: Icon(
              Icons.close,
              color: fullscreenForeground,
              size: iconCloseButton,
            ),
            onPressed: onClose,
            style: IconButton.styleFrom(
              backgroundColor: fullscreenButtonBackground,
            ),
          ),
        ),

        // 攝影機名稱 (左上角)
        Positioned(
          top: padding.top + fullscreenPadding,
          left: fullscreenPadding,
          child: Text(
            device.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: fullscreenForeground,
              fontWeight: fontWeightMedium,
            ),
          ),
        ),

        // 時間戳 (右下角)
        Positioned(
          bottom: padding.bottom + fullscreenPadding,
          right: fullscreenPadding,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: tooltipPaddingHorizontal,
              vertical: spacingMini,
            ),
            decoration: BoxDecoration(
              color: fullscreenOverlay,
              borderRadius: BorderRadius.circular(radiusSmall),
            ),
            child: const _LiveTimestamp(),
          ),
        ),

        // 錄影指示器 (左下角，如果正在錄影)
        if (device.properties['is_recording'] == true)
          Positioned(
            bottom: padding.bottom + fullscreenPadding,
            left: fullscreenPadding,
            child: const _RecordingIndicator(),
          ),
      ],
    );
  }
}

/// 即時時間戳
class _LiveTimestamp extends StatefulWidget {
  const _LiveTimestamp();

  @override
  State<_LiveTimestamp> createState() => _LiveTimestampState();
}

class _LiveTimestampState extends State<_LiveTimestamp> {
  late String _time;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _scheduleTick();
  }

  void _scheduleTick() {
    Future.delayed(intervalTimestamp, () {
      if (mounted) {
        _updateTime();
        _scheduleTick();
      }
    });
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _time =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _time,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: fullscreenForeground,
        fontFamily: 'monospace',
      ),
    );
  }
}

/// 錄影指示器
class _RecordingIndicator extends StatelessWidget {
  const _RecordingIndicator();

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tooltipPaddingHorizontal,
        vertical: spacingMini,
      ),
      decoration: BoxDecoration(
        color: recordingIndicatorBackground,
        borderRadius: BorderRadius.circular(radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _PulsingDot(),
          SizedBox(width: spacingSmall),
          Text(
            s.cameraRecIndicator,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: fullscreenForeground,
              fontWeight: fontWeightBold,
            ),
          ),
        ],
      ),
    );
  }
}

/// 閃爍的錄影圓點
class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: animationPulse, vsync: this)
      ..repeat(reverse: true);
    _animation = Tween<double>(
      begin: opacityMedium,
      end: 1.0,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Container(
            width: iconRecordingDot,
            height: iconRecordingDot,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: fullscreenForeground,
            ),
          ),
        );
      },
    );
  }
}
