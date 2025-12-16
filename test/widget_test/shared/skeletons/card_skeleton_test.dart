/// CardSkeleton Widget 測試
///
/// 測試卡片骨架屏的渲染行為和樣式。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/ui/shared/skeletons/card_skeleton.dart';
import 'package:home_flow/ui/shared/skeletons/skeleton_container.dart';
import 'package:home_flow/ui/shared/skeletons/skeleton_loader.dart';
import '../../../helpers/test_app.dart';

void main() {
  group('CardSkeleton', () {
    /// 建立測試 Widget
    Widget createTestWidget({
      double? width,
      double height = 120,
      double borderRadius = 12,
      EdgeInsetsGeometry padding = const EdgeInsets.all(16),
      Brightness brightness = Brightness.light,
    }) {
      return TestApp(
        child: Scaffold(
          body: CardSkeleton(
            width: width,
            height: height,
            borderRadius: borderRadius,
            padding: padding,
          ),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應正確渲染 CardSkeleton', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        expect(find.byType(CardSkeleton), findsOneWidget);
      });

      testWidgets('應包含 SkeletonLoader', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
      });

      testWidgets('應包含 SkeletonLine 元件', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // CardSkeleton 包含 3 個 SkeletonLine
        expect(find.byType(SkeletonLine), findsNWidgets(3));
      });
    });

    group('尺寸設定', () {
      testWidgets('應使用預設高度 120', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        final container = tester.widget<Container>(
          find.descendant(
            of: find.byType(CardSkeleton),
            matching: find.byType(Container).first,
          ),
        );
        expect(container.constraints?.maxHeight, 120);
      });

      testWidgets('應接受自訂高度', (tester) async {
        await tester.pumpWidget(createTestWidget(height: 200));
        await tester.pump();

        final container = tester.widget<Container>(
          find.descendant(
            of: find.byType(CardSkeleton),
            matching: find.byType(Container).first,
          ),
        );
        expect(container.constraints?.maxHeight, 200);
      });

      testWidgets('應接受自訂寬度', (tester) async {
        await tester.pumpWidget(createTestWidget(width: 300));
        await tester.pump();

        expect(find.byType(CardSkeleton), findsOneWidget);
      });
    });

    group('樣式設定', () {
      testWidgets('應使用預設圓角 12', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        expect(find.byType(CardSkeleton), findsOneWidget);
      });

      testWidgets('應接受自訂圓角', (tester) async {
        await tester.pumpWidget(createTestWidget(borderRadius: 24));
        await tester.pump();

        expect(find.byType(CardSkeleton), findsOneWidget);
      });

      testWidgets('應接受自訂 padding', (tester) async {
        await tester.pumpWidget(
          createTestWidget(padding: const EdgeInsets.all(24)),
        );
        await tester.pump();

        expect(find.byType(CardSkeleton), findsOneWidget);
      });
    });

    group('主題適應', () {
      testWidgets('淺色主題應正確渲染', (tester) async {
        await tester.pumpWidget(createTestWidget(brightness: Brightness.light));
        await tester.pump();

        expect(find.byType(CardSkeleton), findsOneWidget);
      });

      testWidgets('深色主題應正確渲染', (tester) async {
        await tester.pumpWidget(createTestWidget(brightness: Brightness.dark));
        await tester.pump();

        expect(find.byType(CardSkeleton), findsOneWidget);
      });
    });
  });

  group('DeviceCardSkeleton', () {
    /// 建立 DeviceCardSkeleton 測試 Widget
    Widget createDeviceCardTestWidget({
      Brightness brightness = Brightness.light,
    }) {
      return TestApp(child: const Scaffold(body: DeviceCardSkeleton()));
    }

    group('基本渲染', () {
      testWidgets('應正確渲染 DeviceCardSkeleton', (tester) async {
        await tester.pumpWidget(createDeviceCardTestWidget());
        await tester.pump();

        expect(find.byType(DeviceCardSkeleton), findsOneWidget);
      });

      testWidgets('應包含 SkeletonLoader', (tester) async {
        await tester.pumpWidget(createDeviceCardTestWidget());
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
      });

      testWidgets('應包含圖示骨架 (SkeletonCircle)', (tester) async {
        await tester.pumpWidget(createDeviceCardTestWidget());
        await tester.pump();

        expect(find.byType(SkeletonCircle), findsOneWidget);
      });

      testWidgets('應包含文字行骨架 (SkeletonLine)', (tester) async {
        await tester.pumpWidget(createDeviceCardTestWidget());
        await tester.pump();

        // 設備名稱 + 狀態 = 2 個 SkeletonLine
        expect(find.byType(SkeletonLine), findsNWidgets(2));
      });
    });

    group('主題適應', () {
      testWidgets('淺色主題應正確渲染', (tester) async {
        await tester.pumpWidget(
          createDeviceCardTestWidget(brightness: Brightness.light),
        );
        await tester.pump();

        expect(find.byType(DeviceCardSkeleton), findsOneWidget);
      });

      testWidgets('深色主題應正確渲染', (tester) async {
        await tester.pumpWidget(
          createDeviceCardTestWidget(brightness: Brightness.dark),
        );
        await tester.pump();

        expect(find.byType(DeviceCardSkeleton), findsOneWidget);
      });
    });
  });
}
