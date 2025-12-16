/// ErrorView Widget 測試
///
/// 測試錯誤視圖和空狀態視圖的渲染行為。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/ui/shared/error_view.dart';
import '../../helpers/test_app.dart';

void main() {
  group('ErrorView', () {
    /// 建立測試 Widget
    Widget createTestWidget({
      required String message,
      IconData icon = Icons.error_outline,
      VoidCallback? onRetry,
    }) {
      return TestApp(
        child: Scaffold(
          body: ErrorView(message: message, icon: icon, onRetry: onRetry),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應顯示錯誤訊息', (tester) async {
        // Arrange
        const errorMessage = '網路連線失敗,請稍後再試';
        await tester.pumpWidget(createTestWidget(message: errorMessage));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text(errorMessage), findsOneWidget);
      });

      testWidgets('應顯示「發生錯誤」標題', (tester) async {
        // Arrange
        await tester.pumpWidget(createTestWidget(message: '測試錯誤'));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('發生錯誤'), findsOneWidget);
      });

      testWidgets('應顯示預設錯誤圖示', (tester) async {
        // Arrange
        await tester.pumpWidget(createTestWidget(message: '測試錯誤'));
        await tester.pumpAndSettle();

        // Assert
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });

      testWidgets('應顯示自訂圖示', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(message: '網路錯誤', icon: Icons.wifi_off),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.byIcon(Icons.wifi_off), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsNothing);
      });
    });

    group('重試按鈕', () {
      testWidgets('有 onRetry 時應顯示重試按鈕', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(message: '載入失敗', onRetry: () {}),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('重試'), findsOneWidget);
        expect(find.byIcon(Icons.refresh), findsOneWidget);
      });

      testWidgets('無 onRetry 時不應顯示重試按鈕', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(message: '載入失敗', onRetry: null),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('重試'), findsNothing);
        expect(find.byIcon(Icons.refresh), findsNothing);
      });

      testWidgets('點擊重試按鈕應觸發 onRetry 回調', (tester) async {
        // Arrange
        var retried = false;
        await tester.pumpWidget(
          createTestWidget(message: '載入失敗', onRetry: () => retried = true),
        );
        await tester.pumpAndSettle();

        // Act
        await tester.tap(find.text('重試'));
        await tester.pumpAndSettle();

        // Assert
        expect(retried, isTrue);
      });
    });

    group('長訊息', () {
      testWidgets('長錯誤訊息應可滾動顯示', (tester) async {
        // Arrange
        final longMessage = '錯誤訊息 ' * 50;
        await tester.pumpWidget(createTestWidget(message: longMessage));
        await tester.pumpAndSettle();

        // Assert - 應有 SingleChildScrollView
        expect(find.byType(SingleChildScrollView), findsOneWidget);
        expect(find.textContaining('錯誤訊息'), findsOneWidget);
      });
    });

    group('屬性存取', () {
      testWidgets('message 屬性應可存取', (tester) async {
        // Arrange
        const expectedMessage = '測試錯誤訊息';
        await tester.pumpWidget(createTestWidget(message: expectedMessage));
        await tester.pumpAndSettle();

        // Assert
        final widget = tester.widget<ErrorView>(find.byType(ErrorView));
        expect(widget.message, expectedMessage);
      });

      testWidgets('icon 屬性應可存取', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(message: '錯誤', icon: Icons.cloud_off),
        );
        await tester.pumpAndSettle();

        // Assert
        final widget = tester.widget<ErrorView>(find.byType(ErrorView));
        expect(widget.icon, Icons.cloud_off);
      });
    });
  });

  group('EmptyStateView', () {
    /// 建立測試 Widget
    Widget createTestWidget({
      required String message,
      IconData icon = Icons.inbox_outlined,
      Widget? action,
    }) {
      return TestApp(
        child: Scaffold(
          body: EmptyStateView(message: message, icon: icon, action: action),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應顯示空狀態訊息', (tester) async {
        // Arrange
        const emptyMessage = '目前沒有任何設備';
        await tester.pumpWidget(createTestWidget(message: emptyMessage));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text(emptyMessage), findsOneWidget);
      });

      testWidgets('應顯示預設空狀態圖示', (tester) async {
        // Arrange
        await tester.pumpWidget(createTestWidget(message: '沒有資料'));
        await tester.pumpAndSettle();

        // Assert
        expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
      });

      testWidgets('應顯示自訂圖示', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(message: '沒有房間', icon: Icons.home_outlined),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.byIcon(Icons.home_outlined), findsOneWidget);
        expect(find.byIcon(Icons.inbox_outlined), findsNothing);
      });
    });

    group('動作按鈕', () {
      testWidgets('有 action 時應顯示動作按鈕', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(
            message: '目前沒有設備',
            action: FilledButton(onPressed: () {}, child: const Text('新增設備')),
          ),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('新增設備'), findsOneWidget);
        expect(find.byType(FilledButton), findsOneWidget);
      });

      testWidgets('無 action 時不應顯示動作按鈕', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(message: '沒有資料', action: null),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.byType(FilledButton), findsNothing);
      });

      testWidgets('點擊動作按鈕應觸發回調', (tester) async {
        // Arrange
        var tapped = false;
        await tester.pumpWidget(
          createTestWidget(
            message: '沒有設備',
            action: FilledButton(
              onPressed: () => tapped = true,
              child: const Text('新增'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Act
        await tester.tap(find.text('新增'));
        await tester.pumpAndSettle();

        // Assert
        expect(tapped, isTrue);
      });
    });

    group('屬性存取', () {
      testWidgets('message 屬性應可存取', (tester) async {
        // Arrange
        const expectedMessage = '空狀態測試';
        await tester.pumpWidget(createTestWidget(message: expectedMessage));
        await tester.pumpAndSettle();

        // Assert
        final widget = tester.widget<EmptyStateView>(
          find.byType(EmptyStateView),
        );
        expect(widget.message, expectedMessage);
      });

      testWidgets('icon 屬性應可存取', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(message: '空', icon: Icons.folder_outlined),
        );
        await tester.pumpAndSettle();

        // Assert
        final widget = tester.widget<EmptyStateView>(
          find.byType(EmptyStateView),
        );
        expect(widget.icon, Icons.folder_outlined);
      });
    });
  });
}
