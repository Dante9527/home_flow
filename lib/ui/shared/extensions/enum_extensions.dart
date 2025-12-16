/// Enum 本地化擴展
///
/// 提供設備類型、連線狀態和分析統計的本地化支援
library;

import 'package:flutter/material.dart';

import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/enums.dart';
import '../../../l10n/app_localizations.dart';
import '../../analytics/models/analytics_enums.dart';

/// DeviceType 本地化擴展
extension DeviceTypeL10n on DeviceType {
  /// 獲取本地化的設備類型名稱
  ///
  /// 參數:
  /// - [context] BuildContext,用於取得 AppLocalizations
  ///
  /// 返回:
  /// - 本地化的設備類型名稱
  ///
  /// 範例:
  /// ```dart
  /// final typeName = DeviceType.light.localizedName(context);
  /// // 中文: "燈泡"
  /// // 英文: "Light Bulb"
  /// ```
  String localizedName(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (this) {
      DeviceType.light => l10n.deviceTypeLightBulb,
      DeviceType.thermostat => l10n.deviceTypeThermostat,
      DeviceType.sensor => l10n.deviceTypeSensor,
      DeviceType.camera => l10n.deviceTypeCamera,
      DeviceType.plug => l10n.deviceTypePlug,
    };
  }
}

/// ConnectionStatus 本地化擴展
extension ConnectionStatusL10n on ConnectionStatus {
  /// 獲取本地化的連線狀態名稱
  String localizedName(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (this) {
      ConnectionStatus.online => l10n.deviceOnline,
      ConnectionStatus.offline => l10n.deviceOffline,
      ConnectionStatus.error => l10n.deviceError,
    };
  }

  /// 獲取連線狀態對應的顏色
  Color color(BuildContext context) {
    return switch (this) {
      ConnectionStatus.online => statusOnline,
      ConnectionStatus.offline => statusOffline,
      ConnectionStatus.error => Theme.of(context).colorScheme.error,
    };
  }
}

/// AnalyticsDeviceType 本地化擴展
///
/// 提供分析統計頁面設備類型的本地化支援。
extension AnalyticsDeviceTypeL10n on AnalyticsDeviceType {
  /// 獲取本地化的設備類型名稱
  ///
  /// 參數:
  /// - [context] BuildContext，用於取得 AppLocalizations
  ///
  /// 返回:
  /// - 本地化的設備類型名稱
  ///
  /// 範例:
  /// ```dart
  /// final typeName = AnalyticsDeviceType.light.localizedName(context);
  /// // 中文: "燈光"
  /// // 英文: "Light"
  /// ```
  String localizedName(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (this) {
      AnalyticsDeviceType.light => l10n.analytics_deviceType_light,
      AnalyticsDeviceType.ac => l10n.analytics_deviceType_ac,
      AnalyticsDeviceType.curtain => l10n.analytics_deviceType_curtain,
      AnalyticsDeviceType.socket => l10n.analytics_deviceType_socket,
      AnalyticsDeviceType.sensor => l10n.analytics_deviceType_sensor,
    };
  }
}

/// AnalyticsRoomType 本地化擴展
///
/// 提供分析統計頁面房間類型的本地化支援。
extension AnalyticsRoomTypeL10n on AnalyticsRoomType {
  /// 獲取本地化的房間類型名稱
  ///
  /// 參數:
  /// - [context] BuildContext，用於取得 AppLocalizations
  ///
  /// 返回:
  /// - 本地化的房間類型名稱
  ///
  /// 範例:
  /// ```dart
  /// final roomName = AnalyticsRoomType.livingRoom.localizedName(context);
  /// // 中文: "客廳"
  /// // 英文: "Living Room"
  /// ```
  String localizedName(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (this) {
      AnalyticsRoomType.livingRoom => l10n.analytics_room_livingRoom,
      AnalyticsRoomType.bedroom => l10n.analytics_room_bedroom,
      AnalyticsRoomType.kitchen => l10n.analytics_room_kitchen,
      AnalyticsRoomType.bathroom => l10n.analytics_room_bathroom,
      AnalyticsRoomType.study => l10n.analytics_room_study,
    };
  }
}
