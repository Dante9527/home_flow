/// 假分析資料提供者
///
/// 生成模擬的分析資料,供無後端環境使用
library;

import 'dart:math';

import 'package:home_flow/config/constants/chart_constants.dart';

import '../models/analytics_data.dart';
import '../models/analytics_enums.dart';

/// 假分析資料提供者
///
/// 生成隨機但合理的分析資料
class FakeAnalyticsProvider {
  final Random _random = Random();

  /// 生成分析資料
  ///
  /// 參數:
  /// - [dateRange] 日期範圍
  ///
  /// 返回完整的分析狀態資料
  Future<AnalyticsState> generateAnalyticsData(DateRange dateRange) async {
    // 模擬網路延遲
    await Future<void>.delayed(
      Duration(milliseconds: FakeAnalyticsConstants.fakeDataLoadDelayMs),
    );

    final energyUsage = _generateEnergyUsage(dateRange);
    final deviceUsage = _generateDeviceUsage();
    final roomActivity = _generateRoomActivity();

    final totalEnergy = energyUsage.fold<double>(
      0,
      (sum, point) => sum + point.usage,
    );
    final avgDaily = totalEnergy / dateRange.days;

    // 隨機變化百分比 (-20% 到 +20%)
    final change =
        (_random.nextDouble() * FakeAnalyticsConstants.changePercentageRange) -
        FakeAnalyticsConstants.changePercentageOffset;

    return AnalyticsState(
      dateRange: dateRange,
      energyUsage: energyUsage,
      deviceUsage: deviceUsage,
      roomActivity: roomActivity,
      totalEnergyUsage: totalEnergy,
      averageDailyUsage: avgDaily,
      changePercentage: change,
      mostActiveDeviceType: deviceUsage.isNotEmpty
          ? deviceUsage.first.deviceType
          : AnalyticsDeviceType.light,
      mostActiveRoomType: roomActivity.isNotEmpty
          ? roomActivity.first.roomType
          : AnalyticsRoomType.livingRoom,
    );
  }

  /// 生成能源使用趨勢資料
  List<EnergyDataPoint> _generateEnergyUsage(DateRange dateRange) {
    final points = <EnergyDataPoint>[];
    final now = DateTime.now();

    for (int i = dateRange.days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      // 基礎使用量 + 隨機波動
      final baseUsage = FakeAnalyticsConstants.energyBaseUsage;
      final variance =
          _random.nextDouble() * FakeAnalyticsConstants.energyVariance;
      final usage = baseUsage + variance;

      points.add(
        EnergyDataPoint(
          date: date,
          usage: double.parse(usage.toStringAsFixed(2)),
        ),
      );
    }

    return points;
  }

  /// 生成設備使用統計
  List<DeviceUsageData> _generateDeviceUsage() {
    final deviceTypes = [
      (AnalyticsDeviceType.light, 35 + _random.nextInt(15)),
      (AnalyticsDeviceType.ac, 25 + _random.nextInt(10)),
      (AnalyticsDeviceType.curtain, 15 + _random.nextInt(10)),
      (AnalyticsDeviceType.socket, 10 + _random.nextInt(5)),
      (AnalyticsDeviceType.sensor, 5 + _random.nextInt(5)),
    ];

    final totalCount = deviceTypes.fold<int>(0, (sum, item) => sum + item.$2);

    return deviceTypes.map((item) {
      final percentage = (item.$2 / totalCount) * 100;
      return DeviceUsageData(
        deviceType: item.$1,
        usageCount: item.$2,
        percentage: double.parse(percentage.toStringAsFixed(1)),
      );
    }).toList()..sort((a, b) => b.usageCount.compareTo(a.usageCount));
  }

  /// 生成房間活動統計
  List<RoomActivityData> _generateRoomActivity() {
    final rooms = [
      (AnalyticsRoomType.livingRoom, 40 + _random.nextInt(20)),
      (AnalyticsRoomType.bedroom, 25 + _random.nextInt(15)),
      (AnalyticsRoomType.kitchen, 15 + _random.nextInt(10)),
      (AnalyticsRoomType.bathroom, 10 + _random.nextInt(5)),
      (AnalyticsRoomType.study, 5 + _random.nextInt(5)),
    ];

    final totalCount = rooms.fold<int>(0, (sum, item) => sum + item.$2);

    return rooms.map((item) {
      final percentage = (item.$2 / totalCount) * 100;
      return RoomActivityData(
        roomType: item.$1,
        activityCount: item.$2,
        percentage: double.parse(percentage.toStringAsFixed(1)),
      );
    }).toList()..sort((a, b) => b.activityCount.compareTo(a.activityCount));
  }
}
