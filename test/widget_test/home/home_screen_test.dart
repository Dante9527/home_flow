/// HomeScreen Widget 測試
///
/// 測試首頁畫面的渲染行為和響應式佈局。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/constants/app_constants.dart';
// 響應式尺寸常數
import 'package:home_flow/config/responsive/screen_sizes.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/ui/home/view_models/home_view_model.dart';
import 'package:home_flow/ui/home/widgets/device_status_summary.dart';
import 'package:home_flow/ui/home/widgets/home_screen.dart';
import 'package:home_flow/ui/home/widgets/room_card.dart';
import 'package:home_flow/ui/shared/adaptive_scaffold.dart';
import 'package:home_flow/ui/shared/error_view.dart';
import 'package:home_flow/ui/shared/skeletons/skeleton_loader.dart';

// 測試輔助工具
import '../../helpers/test_app.dart';
import '../../helpers/test_data.dart';

void main() {
  group('HomeScreen', () {
    // 測試資料
    late List<Room> testRooms;
    late List<Device> testDevices;
    late HomeState testHomeState;

    setUp(() {
      testRooms = [
        TestData.fixedRoom(id: 'room-1', name: '客廳'),
        TestData.fixedRoom(id: 'room-2', name: '臥室'),
        TestData.fixedRoom(id: 'room-3', name: '廚房'),
      ];

      testDevices = [
        TestData.fixedDevice(
          id: 'device-1',
          name: '客廳燈',
          roomId: 'room-1',
        ).copyWith(isOn: true, connectionStatus: ConnectionStatus.online),
        TestData.fixedDevice(
          id: 'device-2',
          name: '臥室燈',
          roomId: 'room-2',
        ).copyWith(isOn: false, connectionStatus: ConnectionStatus.online),
        TestData.fixedDevice(
          id: 'device-3',
          name: '廚房燈',
          roomId: 'room-3',
        ).copyWith(isOn: true, connectionStatus: ConnectionStatus.offline),
      ];

      testHomeState = HomeState(rooms: testRooms, devices: testDevices);
    });

    /// 建立測試 Widget
    ///
    /// 參數:
    /// - [asyncValue] HomeViewModel 的狀態值
    /// - [screenSize] 螢幕尺寸（預設使用 galaxyS21: 360x800）
    Widget createTestWidget({
      required AsyncValue<HomeState> asyncValue,
      Size screenSize = galaxyS21,
    }) {
      return ProviderScope(
        overrides: [
          homeViewModelProvider.overrideWith(
            () => _MockHomeViewModel(asyncValue),
          ),
        ],
        child: TestApp(screenSize: screenSize, child: const HomeScreen()),
      );
    }

    group('載入狀態', () {
      // 使用 Completer 策略控制 AsyncNotifier 的 loading 狀態
      // build() 返回永不完成的 Future，保持 loading 狀態
      testWidgets('應顯示 HomeSkeleton', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncLoading()),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
        expect(find.byType(DeviceStatusSummary), findsNothing);
      });

      testWidgets('平板應顯示 HomeGridSkeleton', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncLoading(),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
      });
    });

    group('成功載入資料', () {
      testWidgets('應顯示房間列表', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testHomeState)),
        );
        await tester.pumpAndSettle();

        // 應顯示房間名稱
        expect(find.text('客廳'), findsOneWidget);
        expect(find.text('臥室'), findsOneWidget);
        expect(find.text('廚房'), findsOneWidget);
      });

      testWidgets('應顯示設備狀態摘要', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testHomeState)),
        );
        await tester.pumpAndSettle();

        // 應顯示 DeviceStatusSummary
        expect(find.byType(DeviceStatusSummary), findsOneWidget);
      });

      testWidgets('應顯示 AdaptiveScaffold', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testHomeState)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AdaptiveScaffold), findsOneWidget);
      });

      testWidgets('應顯示應用程式名稱', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testHomeState)),
        );
        await tester.pumpAndSettle();

        // 應顯示 App 名稱
        expect(find.text(appName), findsOneWidget);
      });

      testWidgets('應顯示歡迎訊息', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testHomeState)),
        );
        await tester.pumpAndSettle();

        // 應顯示歡迎標語
        expect(find.text('歡迎使用智慧家居控制中心'), findsOneWidget);
      });

      testWidgets('應顯示房間數量標籤', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testHomeState)),
        );
        await tester.pumpAndSettle();

        // 應顯示房間標題
        expect(find.text('房間'), findsOneWidget);
        // 注意: "3" 可能出現在房間數量和設備總數，因此使用 findsWidgets
        expect(find.text('3'), findsWidgets);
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
        final error = Exception('無法連線到伺服器');
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncError(error, StackTrace.current)),
        );
        await tester.pumpAndSettle();

        // 應顯示錯誤訊息
        expect(find.textContaining('無法連線到伺服器'), findsOneWidget);
      });
    });

    group('響應式佈局 - 手機版', () {
      testWidgets('手機版應顯示 RoomListTile', (tester) async {
        // 手機尺寸 (使用 galaxyS21: 360x800)
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(testHomeState),
            screenSize: galaxyS21,
          ),
        );
        await tester.pumpAndSettle();

        // 手機版應顯示 RoomListTile（列表形式）
        expect(find.byType(RoomListTile), findsWidgets);
        expect(find.byType(RoomCard), findsNothing);
      });

      testWidgets('手機版應顯示 SliverAppBar', (tester) async {
        // 手機尺寸 (使用 galaxyS21: 360x800)
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(testHomeState),
            screenSize: galaxyS21,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SliverAppBar), findsOneWidget);
      });

      testWidgets('手機版應顯示設定按鈕', (tester) async {
        // 手機尺寸 (使用 galaxyS21: 360x800)
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(testHomeState),
            screenSize: galaxyS21,
          ),
        );
        await tester.pumpAndSettle();

        // 應顯示帳號/設定按鈕
        expect(find.byIcon(Icons.account_circle), findsOneWidget);
      });
    });

    group('響應式佈局 - 平板版', () {
      testWidgets('平板版應顯示 RoomCard 網格', (tester) async {
        // 平板尺寸 (使用 iPadPro12_9: 1024x1366)
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(testHomeState),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pumpAndSettle();

        // 平板版應顯示 RoomCard（網格形式）
        expect(find.byType(RoomCard), findsWidgets);
      });

      testWidgets('平板版應顯示通知按鈕', (tester) async {
        // 平板尺寸 (使用 iPadPro12_9: 1024x1366)
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(testHomeState),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pumpAndSettle();

        // 平板版有通知按鈕
        expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
      });
    });

    group('響應式佈局 - 桌面版', () {
      testWidgets('桌面版應顯示 RoomCard 多欄網格', (tester) async {
        // 桌面尺寸 (使用 laptop15: 1440x900)
        tester.view.physicalSize = laptop15;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              homeViewModelProvider.overrideWith(
                () => _MockHomeViewModel(AsyncData(testHomeState)),
              ),
            ],
            child: const TestApp(child: HomeScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // 桌面版應顯示 RoomCard
        expect(find.byType(RoomCard), findsWidgets);
      });

      testWidgets('桌面版標題列應顯示歡迎標題和按鈕', (tester) async {
        // 桌面尺寸 (使用 laptop15: 1440x900)
        tester.view.physicalSize = laptop15;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              homeViewModelProvider.overrideWith(
                () => _MockHomeViewModel(AsyncData(testHomeState)),
              ),
            ],
            child: const TestApp(child: HomeScreen()),
          ),
        );
        await tester.pumpAndSettle();

        // 桌面版標題列
        expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
        expect(find.byIcon(Icons.account_circle), findsOneWidget);
      });
    });

    group('設備統計', () {
      testWidgets('應正確顯示總設備數量', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testHomeState)),
        );
        await tester.pumpAndSettle();

        // 總設備數 = 3
        final summary = tester.widget<DeviceStatusSummary>(
          find.byType(DeviceStatusSummary),
        );
        expect(summary.totalCount, 3);
      });

      testWidgets('應正確顯示線上設備數量', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testHomeState)),
        );
        await tester.pumpAndSettle();

        // 線上設備數 = 2 (device-1 和 device-2)
        final summary = tester.widget<DeviceStatusSummary>(
          find.byType(DeviceStatusSummary),
        );
        expect(summary.onlineCount, 2);
      });

      testWidgets('應正確顯示開啟設備數量', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testHomeState)),
        );
        await tester.pumpAndSettle();

        // 開啟設備數 = 2 (device-1 和 device-3)
        final summary = tester.widget<DeviceStatusSummary>(
          find.byType(DeviceStatusSummary),
        );
        expect(summary.activeCount, 2);
      });
    });

    group('空狀態', () {
      testWidgets('無房間時應顯示空房間列表', (tester) async {
        final emptyState = HomeState(rooms: [], devices: []);
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(emptyState)),
        );
        await tester.pumpAndSettle();

        // "0" 出現在設備統計(3個) + 房間數量(1個) = 4 個
        expect(find.text('0'), findsWidgets);
        expect(find.byType(RoomListTile), findsNothing);
        expect(find.byType(RoomCard), findsNothing);
      });
    });
  });
}

/// Mock HomeViewModel
///
/// 用於測試的假 ViewModel，支援精確控制 AsyncNotifier 狀態。
///
/// 使用 [Completer] 策略來控制 loading 狀態：
/// - [AsyncData] 立即返回資料
/// - [AsyncError] 立即拋出錯誤
/// - [AsyncLoading] 返回永不完成的 Future，保持 loading 狀態
class _MockHomeViewModel extends HomeViewModel {
  final AsyncValue<HomeState> _mockState;
  final Completer<HomeState> _completer = Completer<HomeState>();

  _MockHomeViewModel(this._mockState);

  @override
  FutureOr<HomeState> build() {
    final mockState = _mockState;
    if (mockState is AsyncData<HomeState>) {
      return mockState.value;
    } else if (mockState is AsyncError<HomeState>) {
      throw mockState.error;
    } else {
      // AsyncLoading - 返回永不完成的 Future
      return _completer.future;
    }
  }

  /// 完成 loading 狀態並返回資料
  void completeWithData(HomeState data) {
    if (!_completer.isCompleted) {
      _completer.complete(data);
    }
  }

  /// 完成 loading 狀態並拋出錯誤
  void completeWithError(Object error, [StackTrace? stackTrace]) {
    if (!_completer.isCompleted) {
      _completer.completeError(error, stackTrace ?? StackTrace.current);
    }
  }
}
