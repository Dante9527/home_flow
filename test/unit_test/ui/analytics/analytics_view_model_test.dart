/// AnalyticsViewModel 測試
///
/// 測試資料分析頁面的狀態管理邏輯
///
/// ## 測試涵蓋範圍
/// - 初始化: 預設 7 天資料載入、日期範圍
/// - setDateRange: 切換日期範圍
/// - refresh: 重新載入
/// - DateRange: 天數常數
/// - AnalyticsState: 狀態創建
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/ui/analytics/models/analytics_data.dart';
import 'package:home_flow/ui/analytics/models/analytics_enums.dart';
import 'package:home_flow/ui/analytics/view_models/analytics_view_model.dart';

void main() {
  group('AnalyticsViewModel', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    group('初始化', () {
      test('應該載入預設的 7 天資料', () async {
        // 等待載入完成
        final state = await container.read(analyticsViewModelProvider.future);

        expect(state.dateRange, DateRange.last7Days);
        expect(state.energyUsage, isNotEmpty);
        expect(state.deviceUsage, isNotEmpty);
        expect(state.roomActivity, isNotEmpty);
      });

      test('能源使用資料應有正確的日期範圍', () async {
        final state = await container.read(analyticsViewModelProvider.future);

        // 7 天應該有 7 筆能源資料
        expect(state.energyUsage.length, 7);
      });
    });

    group('setDateRange', () {
      test('應能切換日期範圍', () async {
        // 保持 provider 活躍以避免 autoDispose
        final subscription = container.listen(
          analyticsViewModelProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);

        // 等待初始載入完成
        await container.read(analyticsViewModelProvider.future);

        // 切換到 30 天
        final notifier = container.read(analyticsViewModelProvider.notifier);
        await notifier.setDateRange(DateRange.last30Days);

        // 驗證狀態已更新為 30 天
        final state = await container.read(analyticsViewModelProvider.future);
        expect(state.dateRange, DateRange.last30Days);
        expect(state.energyUsage.length, 30);
      });
    });

    group('refresh', () {
      test('應能執行重新載入', () async {
        // 保持 provider 活躍以避免 autoDispose
        final subscription = container.listen(
          analyticsViewModelProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);

        await container.read(analyticsViewModelProvider.future);

        final notifier = container.read(analyticsViewModelProvider.notifier);
        await notifier.refresh();

        // 驗證刷新後仍能取得資料
        final state = await container.read(analyticsViewModelProvider.future);
        expect(state.dateRange, DateRange.last7Days);
        expect(state.energyUsage, isNotEmpty);
      });
    });
  });

  group('DateRange', () {
    test('應有正確的天數', () {
      expect(DateRange.last7Days.days, 7);
      expect(DateRange.last30Days.days, 30);
      expect(DateRange.last90Days.days, 90);
    });
  });

  group('AnalyticsState', () {
    test('應能正確創建狀態', () {
      final energyUsage = [EnergyDataPoint(date: DateTime.now(), usage: 10.5)];
      final deviceUsage = [
        const DeviceUsageData(
          deviceType: AnalyticsDeviceType.light,
          usageCount: 50,
          percentage: 40.0,
        ),
      ];
      final roomActivity = [
        const RoomActivityData(
          roomType: AnalyticsRoomType.livingRoom,
          activityCount: 100,
          percentage: 50.0,
        ),
      ];

      final state = AnalyticsState(
        dateRange: DateRange.last7Days,
        energyUsage: energyUsage,
        deviceUsage: deviceUsage,
        roomActivity: roomActivity,
        totalEnergyUsage: 73.5,
        averageDailyUsage: 10.5,
        changePercentage: 5.2,
        mostActiveDeviceType: AnalyticsDeviceType.light,
        mostActiveRoomType: AnalyticsRoomType.livingRoom,
      );

      expect(state.dateRange, DateRange.last7Days);
      expect(state.energyUsage, energyUsage);
      expect(state.deviceUsage, deviceUsage);
      expect(state.roomActivity, roomActivity);
      expect(state.totalEnergyUsage, 73.5);
      expect(state.averageDailyUsage, 10.5);
      expect(state.changePercentage, 5.2);
      expect(state.mostActiveDeviceType, AnalyticsDeviceType.light);
      expect(state.mostActiveRoomType, AnalyticsRoomType.livingRoom);
    });
  });
}
