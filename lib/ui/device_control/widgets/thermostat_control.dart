/// 溫控器控制面板
///
/// 提供溫控器設備的控制介面,包含溫度調整
library;

import 'package:flutter/material.dart';

import '../../../config/constants/temperature_constants.dart';
import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/device.dart';
import '../../../l10n/app_localizations.dart';

/// 溫控器控制面板
///
/// 提供溫控器設備的控制介面,包含:
/// - 開關按鈕
/// - 溫度調整
/// - 當前溫度顯示
///
/// 參數:
/// - [device] 溫控器設備資料
/// - [onToggle] 切換開關回調
/// - [onTemperatureChanged] 溫度變更回調
///
/// 範例:
/// ```dart
/// ThermostatControl(
///   device: thermostatDevice,
///   onToggle: () async => await deviceNotifier.toggle(),
///   onTemperatureChanged: (value) async => await deviceNotifier.setTemperature(value),
/// )
/// ```
class ThermostatControl extends StatelessWidget {
  /// 溫控器設備
  final Device device;

  /// 切換開關回調
  final Future<void> Function()? onToggle;

  /// 溫度變更回調
  final Future<void> Function(double value)? onTemperatureChanged;

  const ThermostatControl({
    super.key,
    required this.device,
    this.onToggle,
    this.onTemperatureChanged,
  });

  @override
  Widget build(BuildContext context) {
    final targetTemperature =
        (device.properties['temperature'] as num?)?.toDouble() ??
        presetTemperatureComfort;
    final currentTemperature =
        (device.properties['current_temperature'] as num?)?.toDouble();

    return Column(
      children: [
        // 溫度顯示
        _TemperatureDisplay(
          targetTemperature: targetTemperature,
          currentTemperature: currentTemperature,
          isOn: device.isOn,
        ),
        const SizedBox(height: spacing2xl),

        // 開關按鈕
        _PowerButton(isOn: device.isOn, onPressed: onToggle),
        const SizedBox(height: listItemHeightCompact),

        // 溫度控制
        if (device.isOn)
          _TemperatureControl(
            temperature: targetTemperature,
            onChanged: onTemperatureChanged,
          ),
      ],
    );
  }
}

/// 溫度顯示
class _TemperatureDisplay extends StatelessWidget {
  final double targetTemperature;
  final double? currentTemperature;
  final bool isOn;

  const _TemperatureDisplay({
    required this.targetTemperature,
    this.currentTemperature,
    required this.isOn,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Column(
      children: [
        // 目標溫度
        Text(
          '${targetTemperature.round()}°',
          style: theme.textTheme.displayLarge?.copyWith(
            fontWeight: fontWeightBold,
            color: isOn
                ? _getTemperatureColor(targetTemperature)
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (currentTemperature != null) ...[
          const SizedBox(height: spacingSmall),
          Text(
            '${s.thermostatCurrent} ${currentTemperature!.toStringAsFixed(1)}°',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Color _getTemperatureColor(double temp) {
    if (temp >= sensorThresholdComfortable) {
      return app_colors.temperatureHot;
    }
    if (temp >= presetTemperatureComfort) return app_colors.temperatureWarm;
    return app_colors.temperatureCold;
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

/// 溫度控制
class _TemperatureControl extends StatefulWidget {
  final double temperature;
  final Future<void> Function(double value)? onChanged;

  const _TemperatureControl({required this.temperature, this.onChanged});

  @override
  State<_TemperatureControl> createState() => _TemperatureControlState();
}

class _TemperatureControlState extends State<_TemperatureControl> {
  late double _currentValue;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.temperature;
  }

  @override
  void didUpdateWidget(_TemperatureControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDragging && oldWidget.temperature != widget.temperature) {
      _currentValue = widget.temperature;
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
                      Icons.thermostat,
                      size: iconBase,
                      color: _getTemperatureColor(_currentValue),
                    ),
                    const SizedBox(width: spacingSmall),
                    Text(
                      s.thermostatTarget,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: fontWeightSemiBold,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${_currentValue.round()}°C',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: fontWeightBold,
                    color: _getTemperatureColor(_currentValue),
                  ),
                ),
              ],
            ),
            const SizedBox(height: spacingBase),
            Row(
              children: [
                // 減少按鈕
                IconButton(
                  onPressed: _currentValue > thermostatMinTemperature
                      ? () async {
                          final newValue = _currentValue - 1;
                          setState(() => _currentValue = newValue);
                          await widget.onChanged?.call(newValue);
                        }
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                  iconSize: iconExtraLarge,
                  color: theme.colorScheme.primary,
                ),

                // 滑桿
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: sliderTrackHeightLarge,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: sliderThumbRadiusLarge,
                      ),
                      activeTrackColor: _getTemperatureColor(_currentValue),
                      thumbColor: _getTemperatureColor(_currentValue),
                    ),
                    child: Slider(
                      value: _currentValue,
                      min: thermostatMinTemperature,
                      max: thermostatMaxTemperature,
                      divisions:
                          (thermostatMaxTemperature - thermostatMinTemperature)
                              .toInt(),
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
                        await widget.onChanged?.call(value);
                      },
                    ),
                  ),
                ),

                // 增加按鈕
                IconButton(
                  onPressed: _currentValue < thermostatMaxTemperature
                      ? () async {
                          final newValue = _currentValue + 1;
                          setState(() => _currentValue = newValue);
                          await widget.onChanged?.call(newValue);
                        }
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                  iconSize: iconExtraLarge,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: spacing3xl),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${thermostatMinTemperature.toInt()}°',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${thermostatMaxTemperature.toInt()}°',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTemperatureColor(double temp) {
    if (temp >= sensorThresholdComfortable) {
      return app_colors.temperatureHot;
    }
    if (temp >= presetTemperatureComfort) return app_colors.temperatureWarm;
    return app_colors.temperatureCold;
  }
}

/// 快速溫度設定
class TemperaturePresets extends StatelessWidget {
  /// 當前溫度
  final double currentTemperature;

  /// 溫度變更回調
  final Future<void> Function(double value)? onTemperatureChanged;

  const TemperaturePresets({
    super.key,
    required this.currentTemperature,
    this.onTemperatureChanged,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _PresetChip(
          label: s.thermostatEco,
          temperature: presetTemperatureEco,
          icon: Icons.eco,
          isSelected: currentTemperature == presetTemperatureEco,
          onPressed: () => onTemperatureChanged?.call(presetTemperatureEco),
        ),
        _PresetChip(
          label: s.thermostatComfort,
          temperature: presetTemperatureComfort,
          icon: Icons.sentiment_satisfied,
          isSelected: currentTemperature == presetTemperatureComfort,
          onPressed: () => onTemperatureChanged?.call(presetTemperatureComfort),
        ),
        _PresetChip(
          label: s.thermostatWarm,
          temperature: presetTemperatureWarm,
          icon: Icons.wb_sunny,
          isSelected: currentTemperature == presetTemperatureWarm,
          onPressed: () => onTemperatureChanged?.call(presetTemperatureWarm),
        ),
      ],
    );
  }
}

/// 預設溫度標籤
class _PresetChip extends StatelessWidget {
  final String label;
  final double temperature;
  final IconData icon;
  final bool isSelected;
  final VoidCallback? onPressed;

  const _PresetChip({
    required this.label,
    required this.temperature,
    required this.icon,
    required this.isSelected,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FilterChip(
      avatar: Icon(
        icon,
        size: iconMedium,
        color: isSelected
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurfaceVariant,
      ),
      label: Text('$label ${temperature.round()}°'),
      selected: isSelected,
      onSelected: (_) => onPressed?.call(),
    );
  }
}
