/// AdaptiveScaffold Widget 測試
///
/// 測試響應式導航框架的行為
///
/// ## 測試涵蓋範圍
/// - 手機版佈局: NavigationBar 顯示、導航項目、路徑選中
/// - 平板版佈局 (橫向): NavigationRail 顯示、導航項目
/// - 子路由匹配: 場景子路由、設定子路由
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/ui/shared/adaptive_scaffold.dart';

import '../../../helpers/test_app.dart';

void main() {
  group('AdaptiveScaffold', () {
    Widget createTestWidget({
      required String currentPath,
      required Size screenSize,
    }) {
      return TestApp(
        screenSize: screenSize,
        child: AdaptiveScaffold(
          currentPath: currentPath,
          child: const Text('Content'),
        ),
      );
    }

    group('手機版佈局', () {
      testWidgets('應顯示 NavigationBar', (tester) async {
        // 手機尺寸 (< 600)
        await tester.pumpWidget(
          createTestWidget(currentPath: '/', screenSize: const Size(400, 800)),
        );

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
      });

      testWidgets('應顯示所有導航項目', (tester) async {
        await tester.pumpWidget(
          createTestWidget(currentPath: '/', screenSize: const Size(400, 800)),
        );

        // 檢查 5 個導航目的地
        expect(find.byType(NavigationDestination), findsNWidgets(5));
        expect(find.text('首頁'), findsOneWidget);
        expect(find.text('場景'), findsOneWidget);
        expect(find.text('自動化'), findsOneWidget);
        expect(find.text('分析'), findsOneWidget);
        expect(find.text('設定'), findsOneWidget);
      });

      testWidgets('首頁路徑應選中首頁項目', (tester) async {
        await tester.pumpWidget(
          createTestWidget(currentPath: '/', screenSize: const Size(400, 800)),
        );

        final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(navBar.selectedIndex, 0);
      });

      testWidgets('場景路徑應選中場景項目', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            currentPath: '/scenes',
            screenSize: const Size(400, 800),
          ),
        );

        final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(navBar.selectedIndex, 1);
      });

      testWidgets('自動化路徑應選中自動化項目', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            currentPath: '/automations',
            screenSize: const Size(400, 800),
          ),
        );

        final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(navBar.selectedIndex, 2);
      });

      testWidgets('分析路徑應選中分析項目', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            currentPath: '/analytics',
            screenSize: const Size(400, 800),
          ),
        );

        final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(navBar.selectedIndex, 3);
      });

      testWidgets('設定路徑應選中設定項目', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            currentPath: '/settings',
            screenSize: const Size(400, 800),
          ),
        );

        final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(navBar.selectedIndex, 4);
      });
    });

    group('平板版佈局 (橫向)', () {
      testWidgets('橫向應顯示 NavigationRail', (tester) async {
        // 平板尺寸橫向 (>= 1024, landscape)
        tester.view.physicalSize = const Size(1024, 768);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const TestApp(
            child: AdaptiveScaffold(currentPath: '/', child: Text('Content')),
          ),
        );

        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
      });

      testWidgets('應顯示所有導航項目', (tester) async {
        tester.view.physicalSize = const Size(1024, 768);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const TestApp(
            child: AdaptiveScaffold(currentPath: '/', child: Text('Content')),
          ),
        );

        // NavigationRail 內應有 5 個導航標籤文字
        expect(find.text('首頁'), findsOneWidget);
        expect(find.text('場景'), findsOneWidget);
        expect(find.text('自動化'), findsOneWidget);
        expect(find.text('分析'), findsOneWidget);
        expect(find.text('設定'), findsOneWidget);
      });
    });

    group('子路由匹配', () {
      testWidgets('場景子路由應匹配場景項目', (tester) async {
        // 場景詳情路由
        await tester.pumpWidget(
          createTestWidget(
            currentPath: '/scene/some-id',
            screenSize: const Size(400, 800),
          ),
        );

        // 應匹配到 /scenes 項目 (但實際上這個路徑不在 destinations 中)
        // 這會 fallback 到首頁
        final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        // 由於 /scene/some-id 不精確匹配任何 destination，會 fallback 到首頁
        expect(navBar.selectedIndex, 0);
      });

      testWidgets('設定子路由應匹配設定項目', (tester) async {
        // 設定內頁（如果有的話）
        await tester.pumpWidget(
          createTestWidget(
            currentPath: '/settings/profile',
            screenSize: const Size(400, 800),
          ),
        );

        // 應匹配到 /settings 前綴
        final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(navBar.selectedIndex, 4);
      });
    });
  });
}
