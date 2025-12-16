/// DeviceStatusSummary Widget 測試
///
/// 測試設備狀態摘要元件的渲染行為。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/ui/home/widgets/device_status_summary.dart';

import '../../helpers/test_app.dart';

void main() {
  group('DeviceStatusSummary', () {
    /// 建立測試 Widget
    Widget createTestWidget({
      required int totalCount,
      required int onlineCount,
      required int activeCount,
    }) {
      return TestApp(
        child: Scaffold(
          body: DeviceStatusSummary(
            totalCount: totalCount,
            onlineCount: onlineCount,
            activeCount: activeCount,
          ),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應顯示三張狀態卡片', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        // 應有三張 Card
        expect(find.byType(Card), findsNWidgets(3));
      });

      testWidgets('應顯示總設備標籤', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        expect(find.text('總設備'), findsOneWidget);
      });

      testWidgets('應顯示線上標籤', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        expect(find.text('線上'), findsOneWidget);
      });

      testWidgets('應顯示啟用中標籤', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        expect(find.text('啟用中'), findsOneWidget);
      });
    });

    group('數值顯示', () {
      testWidgets('應顯示總設備數量', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 15, onlineCount: 10, activeCount: 6),
        );
        await tester.pumpAndSettle();

        expect(find.text('15'), findsOneWidget);
      });

      testWidgets('應顯示線上設備數量', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 15, onlineCount: 10, activeCount: 6),
        );
        await tester.pumpAndSettle();

        expect(find.text('10'), findsOneWidget);
      });

      testWidgets('應顯示啟用中設備數量', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 15, onlineCount: 10, activeCount: 6),
        );
        await tester.pumpAndSettle();

        expect(find.text('6'), findsOneWidget);
      });

      testWidgets('零值應正確顯示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 0, onlineCount: 0, activeCount: 0),
        );
        await tester.pumpAndSettle();

        // 三個 0
        expect(find.text('0'), findsNWidgets(3));
      });

      testWidgets('大數值應正確顯示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 999, onlineCount: 500, activeCount: 250),
        );
        await tester.pumpAndSettle();

        expect(find.text('999'), findsOneWidget);
        expect(find.text('500'), findsOneWidget);
        expect(find.text('250'), findsOneWidget);
      });
    });

    group('圖示', () {
      testWidgets('應顯示設備圖示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.devices), findsOneWidget);
      });

      testWidgets('應顯示雲端連線圖示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.cloud_done), findsOneWidget);
      });

      testWidgets('應顯示電源圖示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.power_settings_new), findsOneWidget);
      });
    });

    group('屬性存取', () {
      testWidgets('totalCount 屬性應可存取', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 42, onlineCount: 30, activeCount: 20),
        );
        await tester.pumpAndSettle();

        final widget = tester.widget<DeviceStatusSummary>(
          find.byType(DeviceStatusSummary),
        );
        expect(widget.totalCount, 42);
      });

      testWidgets('onlineCount 屬性應可存取', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 42, onlineCount: 30, activeCount: 20),
        );
        await tester.pumpAndSettle();

        final widget = tester.widget<DeviceStatusSummary>(
          find.byType(DeviceStatusSummary),
        );
        expect(widget.onlineCount, 30);
      });

      testWidgets('activeCount 屬性應可存取', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 42, onlineCount: 30, activeCount: 20),
        );
        await tester.pumpAndSettle();

        final widget = tester.widget<DeviceStatusSummary>(
          find.byType(DeviceStatusSummary),
        );
        expect(widget.activeCount, 20);
      });
    });
  });

  group('CompactDeviceStatusSummary', () {
    /// 建立測試 Widget
    Widget createTestWidget({
      required int totalCount,
      required int onlineCount,
      required int activeCount,
    }) {
      return TestApp(
        child: Scaffold(
          body: CompactDeviceStatusSummary(
            totalCount: totalCount,
            onlineCount: onlineCount,
            activeCount: activeCount,
          ),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應顯示設備標籤', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        expect(find.text('設備'), findsOneWidget);
      });

      testWidgets('應顯示線上標籤', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        expect(find.text('線上'), findsOneWidget);
      });

      testWidgets('應顯示啟用標籤', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        expect(find.text('啟用'), findsOneWidget);
      });
    });

    group('數值顯示', () {
      testWidgets('應顯示所有數值', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 12, onlineCount: 9, activeCount: 4),
        );
        await tester.pumpAndSettle();

        expect(find.text('12'), findsOneWidget);
        expect(find.text('9'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
      });
    });

    group('圖示', () {
      testWidgets('應顯示三個圖示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(totalCount: 10, onlineCount: 8, activeCount: 5),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.devices), findsOneWidget);
        expect(find.byIcon(Icons.cloud_done), findsOneWidget);
        expect(find.byIcon(Icons.power_settings_new), findsOneWidget);
      });
    });
  });
}
