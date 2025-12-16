/// 燈光控制面板
///
/// 提供燈光設備的控制介面,包含開關和亮度調整
library;

import 'package:flutter/material.dart';

import '../../../config/constants/lighting_constants.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/device.dart';
import '../../../l10n/app_localizations.dart';

/// 燈光控制面板
///
/// 提供燈光設備的控制介面,包含:
/// - 開關按鈕
/// - 亮度滑桿
///
/// 參數:
/// - [device] 燈光設備資料
/// - [onToggle] 切換開關回調
/// - [onBrightnessChanged] 亮度變更回調
///
/// 範例:
/// ```dart
/// LightControl(
///   device: lightDevice,
///   onToggle: () async => await deviceNotifier.toggle(),
///   onBrightnessChanged: (value) async => await deviceNotifier.setBrightness(value),
/// )
/// ```
class LightControl extends StatelessWidget {
  /// 燈光設備
  final Device device;

  /// 切換開關回調
  final Future<void> Function()? onToggle;

  /// 亮度變更回調
  final Future<void> Function(int value)? onBrightnessChanged;

  const LightControl({
    super.key,
    required this.device,
    this.onToggle,
    this.onBrightnessChanged,
  });

  @override
  Widget build(BuildContext context) {
    final brightness =
        (device.properties['brightness'] as num?)?.toInt() ?? maxBrightness;

    return Column(
      children: [
        // 開關按鈕
        _PowerButton(isOn: device.isOn, onPressed: onToggle),
        const SizedBox(height: listItemHeightCompact),

        // 亮度控制
        if (device.isOn)
          _BrightnessSlider(
            brightness: brightness,
            onChanged: onBrightnessChanged,
          ),
      ],
    );
  }
}

/// 電源按鈕
class _PowerButton extends StatelessWidget {
  final bool isOn;
  final Future<void> Function()? onPressed;

  const _PowerButton({required this.isOn, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: animationPowerButton,
        width: powerButtonSize,
        height: powerButtonSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isOn
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          boxShadow: isOn
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(
                      alpha: opacity40,
                    ),
                    blurRadius: glowBlurRadius,
                    spreadRadius: glowSpreadRadius,
                  ),
                ]
              : null,
        ),
        child: Icon(
          Icons.power_settings_new,
          size: icon2xl,
          color: isOn
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// 亮度滑桿
class _BrightnessSlider extends StatefulWidget {
  final int brightness;
  final Future<void> Function(int value)? onChanged;

  const _BrightnessSlider({required this.brightness, this.onChanged});

  @override
  State<_BrightnessSlider> createState() => _BrightnessSliderState();
}

class _BrightnessSliderState extends State<_BrightnessSlider> {
  late double _currentValue;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.brightness.toDouble();
  }

  @override
  void didUpdateWidget(_BrightnessSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging && oldWidget.brightness != widget.brightness) {
      _currentValue = widget.brightness.toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(spacingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.wb_sunny,
                      size: iconBase,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: spacingSmall),
                    Text(
                      s.lightBrightness,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: fontWeightSemiBold,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${_currentValue.round()}%',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: fontWeightBold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: spacingBase),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: sliderTrackHeightLarge,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: sliderThumbRadiusLarge,
                ),
              ),
              child: Slider(
                value: _currentValue,
                min: minBrightness.toDouble(),
                max: maxBrightness.toDouble(),
                onChangeStart: (_) {
                  _isDragging = true;
                },
                onChanged: (value) {
                  setState(() {
                    _currentValue = value;
                  });
                },
                onChangeEnd: (value) async {
                  _isDragging = false;
                  await widget.onChanged?.call(value.round());
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  Icons.brightness_low,
                  size: iconMedium,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                Icon(
                  Icons.brightness_high,
                  size: iconMedium,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 預設亮度按鈕列
///
/// 提供快速設定常用亮度值的按鈕。
class BrightnessPresets extends StatelessWidget {
  /// 當前亮度
  final int currentBrightness;

  /// 亮度變更回調
  final Future<void> Function(int value)? onBrightnessChanged;

  const BrightnessPresets({
    super.key,
    required this.currentBrightness,
    this.onBrightnessChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: brightnessPresets
          .map(
            (preset) => _PresetButton(
              label: '$preset%',
              value: preset,
              isSelected: currentBrightness == preset,
              onPressed: () => onBrightnessChanged?.call(preset),
            ),
          )
          .toList(),
    );
  }
}

/// 預設按鈕
class _PresetButton extends StatelessWidget {
  final String label;
  final int value;
  final bool isSelected;
  final VoidCallback? onPressed;

  const _PresetButton({
    required this.label,
    required this.value,
    required this.isSelected,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onPressed?.call(),
      labelStyle: TextStyle(
        color: isSelected
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurface,
      ),
    );
  }
}
