/// AnalyticsScreen Widget 測試
///
/// 測試資料分析畫面的渲染行為和圖表顯示。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// 響應式尺寸常數
import 'package:home_flow/config/responsive/screen_sizes.dart';
import 'package:home_flow/ui/analytics/models/analytics_data.dart';
import 'package:home_flow/ui/analytics/models/analytics_enums.dart';
import 'package:home_flow/ui/analytics/view_models/analytics_view_model.dart';
import 'package:home_flow/ui/analytics/widgets/analytics_screen.dart';
import 'package:home_flow/ui/analytics/widgets/device_usage_chart.dart';
import 'package:home_flow/ui/shared/skeletons/skeleton_loader.dart';
import 'package:home_flow/ui/analytics/widgets/energy_usage_chart.dart';
import 'package:home_flow/ui/analytics/widgets/room_activity_chart.dart';
import 'package:home_flow/ui/shared/adaptive_scaffold.dart';
import 'package:home_flow/ui/shared/error_view.dart';

// 測試輔助工具
import '../../helpers/test_app.dart';

void main() {
  group('AnalyticsScreen', () {
    late AnalyticsState testAnalyticsState;

    setUp(() {
      testAnalyticsState = AnalyticsState(
        dateRange: DateRange.last7Days,
        energyUsage: [
          EnergyDataPoint(date: DateTime(2024, 1, 1), usage: 10.5),
          EnergyDataPoint(date: DateTime(2024, 1, 2), usage: 12.3),
          EnergyDataPoint(date: DateTime(2024, 1, 3), usage: 9.8),
        ],
        deviceUsage: [
          const DeviceUsageData(
            deviceType: AnalyticsDeviceType.light,
            usageCount: 150,
            percentage: 45.0,
          ),
          const DeviceUsageData(
            deviceType: AnalyticsDeviceType.ac,
            usageCount: 80,
            percentage: 24.0,
          ),
          const DeviceUsageData(
            deviceType: AnalyticsDeviceType.socket,
            usageCount: 100,
            percentage: 31.0,
          ),
        ],
        roomActivity: [
          const RoomActivityData(
            roomType: AnalyticsRoomType.livingRoom,
            activityCount: 200,
            percentage: 40.0,
          ),
          const RoomActivityData(
            roomType: AnalyticsRoomType.bedroom,
            activityCount: 150,
            percentage: 30.0,
          ),
          const RoomActivityData(
            roomType: AnalyticsRoomType.kitchen,
            activityCount: 150,
            percentage: 30.0,
          ),
        ],
        totalEnergyUsage: 32.6,
        averageDailyUsage: 10.87,
        changePercentage: 5.2,
        mostActiveDeviceType: AnalyticsDeviceType.light,
        mostActiveRoomType: AnalyticsRoomType.livingRoom,
      );
    });

    /// 建立測試 Widget
    Widget createTestWidget({
      required AsyncValue<AnalyticsState> asyncValue,
      Size screenSize = galaxyS21,
    }) {
      return ProviderScope(
        overrides: [
          analyticsViewModelProvider.overrideWith(
            () => _MockAnalyticsViewModel(asyncValue),
          ),
        ],
        child: TestApp(screenSize: screenSize, child: const AnalyticsScreen()),
      );
    }

    group('載入狀態', () {
      testWidgets('應顯示 AnalyticsSkeleton', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncLoading()),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
        expect(find.byType(EnergyUsageChart), findsNothing);
      });

      testWidgets('AppBar 應顯示「資料分析」標題', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncLoading()),
        );
        await tester.pump();

        expect(
          find.descendant(of: find.byType(AppBar), matching: find.text('分析')),
          findsOneWidget,
        );
      });
    });

    group('成功載入資料', () {
      testWidgets('應顯示「資料分析」標題', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        // 「分析」可能在 AppBar 和其他地方都有
        expect(find.text('分析'), findsWidgets);
      });

      testWidgets('應顯示能源使用趨勢區塊', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('能源使用趨勢'), findsOneWidget);
        expect(find.byType(EnergyUsageChart), findsOneWidget);
      });

      testWidgets('應顯示設備使用統計區塊', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('設備使用統計'), findsOneWidget);
        expect(find.byType(DeviceUsageChart), findsOneWidget);
      });

      testWidgets('應顯示房間活動統計區塊', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('房間活動統計'), findsOneWidget);
        expect(find.byType(RoomActivityChart), findsOneWidget);
      });

      testWidgets('應顯示總耗電量', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('總耗電量'), findsOneWidget);
        expect(find.text('32.6 kWh'), findsOneWidget);
      });

      testWidgets('應顯示日均用電', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('日均用電'), findsOneWidget);
        expect(find.text('10.9 kWh'), findsOneWidget);
      });

      testWidgets('應顯示最活躍設備', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('最活躍設備'), findsOneWidget);
        // mostActiveDeviceType 是 AnalyticsDeviceType.light，翻譯後為「燈光」
        expect(find.text('燈光'), findsWidgets);
      });

      testWidgets('應顯示最活躍房間', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('最活躍房間'), findsOneWidget);
        // 「客廳」可能在最活躍設備(客廳燈)和最活躍房間中都有
        expect(find.text('客廳'), findsWidgets);
      });

      testWidgets('應顯示 AdaptiveScaffold', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AdaptiveScaffold), findsOneWidget);
      });

      testWidgets('應顯示重新整理按鈕', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.refresh), findsOneWidget);
      });

      testWidgets('應顯示 RefreshIndicator', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RefreshIndicator), findsOneWidget);
      });
    });

    group('日期範圍選擇器', () {
      testWidgets('應顯示所有日期範圍選項', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('過去 7 天'), findsOneWidget);
        expect(find.text('過去 30 天'), findsOneWidget);
        expect(find.text('過去 90 天'), findsOneWidget);
      });

      testWidgets('應使用 ChoiceChip 顯示選項', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAnalyticsState)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ChoiceChip), findsNWidgets(3));
      });
    });

    group('錯誤狀態', () {
      testWidgets('應顯示 ErrorView', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncError(Exception('載入失敗'), StackTrace.current),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ErrorView), findsOneWidget);
      });

      testWidgets('ErrorView 應顯示錯誤訊息', (tester) async {
        final error = Exception('無法載入分析資料');
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncError(error, StackTrace.current)),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('無法載入分析資料'), findsOneWidget);
      });
    });

    group('響應式佈局', () {
      testWidgets('平板版應正常顯示所有圖表', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(testAnalyticsState),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(EnergyUsageChart), findsOneWidget);
        expect(find.byType(DeviceUsageChart), findsOneWidget);
        expect(find.byType(RoomActivityChart), findsOneWidget);
      });
    });
  });
}

/// Mock AnalyticsViewModel
///
/// 用於測試的假 ViewModel，支援精確控制 AsyncNotifier 狀態。
class _MockAnalyticsViewModel extends AnalyticsViewModel {
  final AsyncValue<AnalyticsState> _mockState;
  final Completer<AnalyticsState> _completer = Completer<AnalyticsState>();

  _MockAnalyticsViewModel(this._mockState);

  @override
  FutureOr<AnalyticsState> build() {
    final mockState = _mockState;
    if (mockState is AsyncData<AnalyticsState>) {
      return mockState.value;
    } else if (mockState is AsyncError<AnalyticsState>) {
      throw mockState.error;
    } else {
      // AsyncLoading - 返回永不完成的 Future
      return _completer.future;
    }
  }

  @override
  Future<void> setDateRange(DateRange dateRange) async {}

  @override
  Future<void> refresh() async {}
}
