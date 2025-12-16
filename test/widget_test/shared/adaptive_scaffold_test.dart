/// AdaptiveScaffold Widget 測試
///
/// 測試響應式主框架的渲染行為，包括:
/// - 手機版本 (NavigationBar)
/// - 平板版本 (NavigationRail / NavigationBar)
/// - 桌面版本 (側邊導航抽屜)
/// - 路徑匹配和導航高亮
/// - 導航項點擊
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:home_flow/config/responsive/screen_sizes.dart';
import 'package:home_flow/ui/shared/adaptive_scaffold.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../helpers/test_app.dart';
import 'adaptive_scaffold_test.mocks.dart';

@GenerateMocks([GoRouter])
void main() {
  late MockGoRouter mockRouter;

  setUp(() {
    mockRouter = MockGoRouter();
    // Stub 必要方法
    when(mockRouter.canPop()).thenReturn(false);
  });

  /// 建立測試 Widget
  ///
  /// [screenSize] 螢幕尺寸，用於判斷設備類型和方向
  /// - 方向由寬高比決定：寬 > 高 為橫向，高 > 寬 為直向
  Widget createTestWidget({
    required Size screenSize,
    required String currentPath,
  }) {
    return TestApp(
      screenSize: screenSize,
      child: InheritedGoRouter(
        goRouter: mockRouter,
        child: AdaptiveScaffold(
          currentPath: currentPath,
          child: const Center(child: Text('Content')),
        ),
      ),
    );
  }

  group('手機版本 (_MobileScaffold)', () {
    group('基本渲染', () {
      testWidgets('應顯示 NavigationBar', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsOneWidget);
      });

      testWidgets('應顯示 5 個導航目的地', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationDestination), findsNWidgets(5));
      });

      testWidgets('應顯示本地化標籤', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        expect(find.text('首頁'), findsOneWidget);
        expect(find.text('場景'), findsOneWidget);
        expect(find.text('自動化'), findsOneWidget);
        expect(find.text('分析'), findsOneWidget);
        expect(find.text('設定'), findsOneWidget);
      });

      testWidgets('應顯示子內容', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Content'), findsOneWidget);
      });
    });

    group('導航選中狀態', () {
      testWidgets('首頁路徑應選中首頁', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 0);
      });

      testWidgets('場景路徑應選中場景', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/scenes'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 1);
      });

      testWidgets('設定路徑應選中設定', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/settings'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 4);
      });
    });

    group('導航互動', () {
      testWidgets('點擊場景應導航到 /scenes', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        // Act
        await tester.tap(find.text('場景'));
        await tester.pumpAndSettle();

        verify(mockRouter.go('/scenes')).called(1);
      });

      testWidgets('點擊設定應導航到 /settings', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        // Act
        await tester.tap(find.text('設定'));
        await tester.pumpAndSettle();

        verify(mockRouter.go('/settings')).called(1);
      });
    });
  });

  group('平板版本 (_TabletScaffold)', () {
    group('橫向模式', () {
      testWidgets('橫向應顯示 NavigationRail', (tester) async {
        // 使用 iPad Pro 12.9" 橫向尺寸 (寬 > 高)
        final landscapeSize = Size(iPadPro12_9.height, iPadPro12_9.width);
        await tester.pumpWidget(
          createTestWidget(screenSize: landscapeSize, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
      });

      testWidgets('NavigationRail 應顯示所有 5 個導航目的地', (tester) async {
        // 橫向 (寬 > 高)
        final landscapeSize = Size(iPadPro12_9.height, iPadPro12_9.width);
        await tester.pumpWidget(
          createTestWidget(screenSize: landscapeSize, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        // 檢查 NavigationRail 的 destinations 數量
        final navigationRail = tester.widget<NavigationRail>(
          find.byType(NavigationRail),
        );
        expect(navigationRail.destinations.length, 5);
      });

      testWidgets('NavigationRail 應顯示所有標籤', (tester) async {
        // 橫向 (寬 > 高)
        final landscapeSize = Size(iPadPro12_9.height, iPadPro12_9.width);
        await tester.pumpWidget(
          createTestWidget(screenSize: landscapeSize, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        expect(find.text('首頁'), findsOneWidget);
        expect(find.text('場景'), findsOneWidget);
        expect(find.text('自動化'), findsOneWidget);
        expect(find.text('分析'), findsOneWidget);
        expect(find.text('設定'), findsOneWidget);
      });
    });

    group('直向模式', () {
      testWidgets('直向應顯示 NavigationBar (降級為手機模式)', (tester) async {
        // 使用 iPad Pro 12.9" 直向尺寸 (高 > 寬)
        await tester.pumpWidget(
          createTestWidget(screenSize: iPadPro12_9, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
      });
    });
  });

  group('桌面版本 (_DesktopScaffold)', () {
    group('基本渲染', () {
      testWidgets('應顯示側邊導航抽屜', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: laptop15, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        // 桌面版使用 ListView 而非 NavigationBar/Rail
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(NavigationRail), findsNothing);
        expect(find.byType(ListView), findsOneWidget);
      });

      testWidgets('應顯示應用程式名稱 "HomeFlow"', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: laptop15, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        expect(find.text('HomeFlow'), findsOneWidget);
      });

      testWidgets('應顯示所有導航項標籤', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: laptop15, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        expect(find.text('首頁'), findsOneWidget);
        expect(find.text('場景'), findsOneWidget);
        expect(find.text('自動化'), findsOneWidget);
        expect(find.text('分析'), findsOneWidget);
        expect(find.text('設定'), findsOneWidget);
      });

      testWidgets('應顯示 ListTile 導航項', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: laptop15, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        // 應有 5 個 ListTile
        expect(find.byType(ListTile), findsNWidgets(5));
      });
    });

    group('導航互動', () {
      testWidgets('點擊設定 ListTile 應導航到 /settings', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: laptop15, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        // Act - 找到設定的 ListTile 並點擊
        await tester.tap(find.widgetWithText(ListTile, '設定'));
        await tester.pumpAndSettle();

        verify(mockRouter.go('/settings')).called(1);
      });
    });
  });

  group('路徑匹配測試', () {
    group('精確匹配', () {
      testWidgets('/ 匹配首頁 (index 0)', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 0);
      });

      testWidgets('/scenes 匹配場景 (index 1)', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/scenes'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 1);
      });

      testWidgets('/automations 匹配自動化 (index 2)', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/automations'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 2);
      });

      testWidgets('/analytics 匹配分析 (index 3)', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/analytics'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 3);
      });

      testWidgets('/settings 匹配設定 (index 4)', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/settings'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 4);
      });
    });

    group('前綴匹配', () {
      testWidgets('/settings/profile 前綴匹配設定 (index 4)', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: galaxyS21,
            currentPath: '/settings/profile',
          ),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 4);
      });

      testWidgets('/scenes/123 前綴匹配場景 (index 1)', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/scenes/123'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 1);
      });

      testWidgets('/automations/edit/456 前綴匹配自動化 (index 2)', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            screenSize: galaxyS21,
            currentPath: '/automations/edit/456',
          ),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 2);
      });
    });

    group('預設行為', () {
      testWidgets('/unknown 預設返回首頁 (index 0)', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/unknown'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 0);
      });

      testWidgets('/random/path 預設返回首頁 (index 0)', (tester) async {
        await tester.pumpWidget(
          createTestWidget(screenSize: galaxyS21, currentPath: '/random/path'),
        );
        await tester.pumpAndSettle();

        final navigationBar = tester.widget<NavigationBar>(
          find.byType(NavigationBar),
        );
        expect(navigationBar.selectedIndex, 0);
      });
    });
  });

  group('導航圖示', () {
    testWidgets('首頁選中時應顯示填滿圖示', (tester) async {
      await tester.pumpWidget(
        createTestWidget(screenSize: galaxyS21, currentPath: '/'),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.home), findsOneWidget);
    });

    testWidgets('首頁未選中時應顯示輪廓圖示', (tester) async {
      await tester.pumpWidget(
        createTestWidget(screenSize: galaxyS21, currentPath: '/settings'),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    });
  });
}
