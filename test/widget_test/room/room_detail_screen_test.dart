/// RoomDetailScreen Widget 測試
///
/// 測試房間詳情畫面的渲染行為和設備列表顯示。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/ui/room/view_models/room_detail_view_model.dart';
import 'package:home_flow/ui/room/widgets/room_detail_screen.dart';
import 'package:home_flow/ui/room/widgets/room_device_list.dart';
import 'package:home_flow/ui/shared/skeletons/skeleton_loader.dart';
import 'package:home_flow/ui/room/widgets/room_header.dart';
import 'package:home_flow/ui/shared/error_view.dart';
import 'package:home_flow/ui/shared/section_header.dart';

// 響應式尺寸常數
import 'package:home_flow/config/responsive/screen_sizes.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_data.dart';

void main() {
  group('RoomDetailScreen', () {
    late Room testRoom;
    late List<Device> testDevices;
    late RoomDetailState testState;

    setUp(() {
      testRoom = TestData.fixedRoom(id: 'room-1', name: '客廳');

      testDevices = [
        TestData.fixedDevice(
          id: 'device-1',
          name: '客廳燈',
          roomId: 'room-1',
        ).copyWith(isOn: true, connectionStatus: ConnectionStatus.online),
        TestData.fixedDevice(
          id: 'device-2',
          name: '空調',
          roomId: 'room-1',
          type: DeviceType.thermostat,
        ).copyWith(isOn: false, connectionStatus: ConnectionStatus.online),
        TestData.fixedDevice(
          id: 'device-3',
          name: '智慧插座',
          roomId: 'room-1',
          type: DeviceType.plug,
        ).copyWith(isOn: true, connectionStatus: ConnectionStatus.offline),
      ];

      testState = RoomDetailState(room: testRoom, devices: testDevices);
    });

    /// 建立測試 Widget
    Widget createTestWidget({
      required AsyncValue<RoomDetailState> asyncValue,
      String roomId = 'room-1',
      Size screenSize = galaxyS21,
    }) {
      return ProviderScope(
        overrides: [
          roomDetailViewModelProvider(
            roomId,
          ).overrideWith(() => _MockRoomDetailViewModel(asyncValue)),
        ],
        child: TestApp(
          screenSize: screenSize,
          child: RoomDetailScreen(roomId: roomId),
        ),
      );
    }

    group('載入狀態', () {
      testWidgets('手機版應顯示 RoomDetailSkeleton', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncLoading(),
            screenSize: galaxyS21,
          ),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
        expect(find.byType(RoomHeader), findsNothing);
      });

      testWidgets('平板版應顯示 RoomDetailGridSkeleton', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncLoading(),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
      });

      testWidgets('AppBar 應顯示「房間詳情」標題', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncLoading()),
        );
        await tester.pump();

        expect(find.text('房間詳情'), findsOneWidget);
      });
    });

    group('成功載入資料', () {
      testWidgets('應顯示房間名稱', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('客廳'), findsOneWidget);
      });

      testWidgets('應顯示 RoomHeader', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testState)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RoomHeader), findsOneWidget);
      });

      testWidgets('應顯示設備列表', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testState)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RoomDeviceList), findsOneWidget);
      });

      testWidgets('應顯示設備數量標籤', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testState)),
        );
        await tester.pumpAndSettle();

        // 設備數量可能出現在 SectionHeader 和 RoomHeader 中
        expect(find.text('3 個設備'), findsWidgets);
      });

      testWidgets('應顯示「設備」區塊標題', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testState)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SectionHeader), findsOneWidget);
        expect(find.text('設備'), findsOneWidget);
      });

      testWidgets('應顯示返回按鈕', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testState)),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      });

      testWidgets('應顯示所有設備名稱', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('客廳燈'), findsOneWidget);
        expect(find.text('空調'), findsOneWidget);
        expect(find.text('智慧插座'), findsOneWidget);
      });
    });

    group('錯誤狀態', () {
      testWidgets('應顯示 ErrorView', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncError(Exception('房間不存在'), StackTrace.current),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ErrorView), findsOneWidget);
      });

      testWidgets('ErrorView 應顯示錯誤訊息', (tester) async {
        final error = Exception('無法載入房間資料');
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncError(error, StackTrace.current)),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('無法載入房間資料'), findsOneWidget);
      });

      testWidgets('ErrorView 應有重試按鈕', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncError(Exception('錯誤'), StackTrace.current),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('重試'), findsOneWidget);
      });
    });

    group('響應式佈局', () {
      testWidgets('手機版應顯示 RefreshIndicator', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(testState),
            screenSize: galaxyS21,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RefreshIndicator), findsOneWidget);
      });

      testWidgets('平板版應正常顯示房間標題和設備列表', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(testState),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RoomHeader), findsOneWidget);
        expect(find.byType(RoomDeviceList), findsOneWidget);
      });

      testWidgets('桌面版應顯示重新整理按鈕', (tester) async {
        // 使用 createTestWidget 設定桌面尺寸
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(testState),
            roomId: 'room-1',
            screenSize: laptop15,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.refresh), findsOneWidget);
      });
    });

    group('空狀態', () {
      testWidgets('無設備時應顯示「0 個設備」', (tester) async {
        final emptyState = RoomDetailState(room: testRoom, devices: []);

        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(emptyState)),
        );
        await tester.pumpAndSettle();

        expect(find.text('0 個設備'), findsOneWidget);
      });
    });

    group('設備統計', () {
      testWidgets('activeDeviceCount 應正確計算', (tester) async {
        // testState 有 2 個開啟的設備
        expect(testState.activeDeviceCount, 2);
      });

      testWidgets('offlineDeviceCount 應正確計算', (tester) async {
        // testState 有 1 個離線的設備
        expect(testState.offlineDeviceCount, 1);
      });
    });
  });
}

/// Mock RoomDetailViewModel
///
/// 用於測試的假 ViewModel，支援精確控制 AsyncNotifier 狀態。
class _MockRoomDetailViewModel extends RoomDetailViewModel {
  final AsyncValue<RoomDetailState> _mockState;
  final Completer<RoomDetailState> _completer = Completer<RoomDetailState>();

  _MockRoomDetailViewModel(this._mockState);

  @override
  FutureOr<RoomDetailState> build(String roomId) {
    final mockState = _mockState;
    if (mockState is AsyncData<RoomDetailState>) {
      return mockState.value;
    } else if (mockState is AsyncError<RoomDetailState>) {
      throw mockState.error;
    } else {
      // AsyncLoading - 返回永不完成的 Future
      return _completer.future;
    }
  }

  @override
  Future<bool> toggleDevice(String deviceId) async {
    return true;
  }

  @override
  Future<void> refresh() async {}

  @override
  void clearError() {}
}
