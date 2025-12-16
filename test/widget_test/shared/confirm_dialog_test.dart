/// ConfirmDialog Widget 測試
///
/// 測試確認對話框元件的渲染行為和互動。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/ui/shared/confirm_dialog.dart';
import '../../helpers/test_app.dart';

void main() {
  group('ConfirmDialog', () {
    /// 建立測試 Widget
    Widget createTestWidget({
      required String title,
      required String message,
      String confirmText = '確認',
      String cancelText = '取消',
      bool isDangerous = false,
    }) {
      return TestApp(
        child: Scaffold(
          body: ConfirmDialog(
            title: title,
            message: message,
            confirmText: confirmText,
            cancelText: cancelText,
            isDangerous: isDangerous,
          ),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應顯示標題', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(title: '刪除場景', message: '確定要刪除此場景嗎？'),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('刪除場景'), findsOneWidget);
      });

      testWidgets('應顯示訊息', (tester) async {
        // Arrange
        const dialogMessage = '確定要刪除此場景嗎？此操作無法復原。';
        await tester.pumpWidget(
          createTestWidget(title: '刪除場景', message: dialogMessage),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.text(dialogMessage), findsOneWidget);
      });

      testWidgets('應顯示 AlertDialog', (tester) async {
        // Arrange
        await tester.pumpWidget(createTestWidget(title: '標題', message: '訊息'));
        await tester.pumpAndSettle();

        // Assert
        expect(find.byType(AlertDialog), findsOneWidget);
      });
    });

    group('按鈕', () {
      testWidgets('應顯示預設確認按鈕文字', (tester) async {
        // Arrange
        await tester.pumpWidget(createTestWidget(title: '標題', message: '訊息'));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('確認'), findsOneWidget);
      });

      testWidgets('應顯示預設取消按鈕文字', (tester) async {
        // Arrange
        await tester.pumpWidget(createTestWidget(title: '標題', message: '訊息'));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('取消'), findsOneWidget);
      });

      testWidgets('應顯示自訂確認按鈕文字', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(title: '標題', message: '訊息', confirmText: '刪除'),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('刪除'), findsOneWidget);
        expect(find.text('確認'), findsNothing);
      });

      testWidgets('應顯示自訂取消按鈕文字', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(title: '標題', message: '訊息', cancelText: '返回'),
        );
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('返回'), findsOneWidget);
        expect(find.text('取消'), findsNothing);
      });

      testWidgets('應顯示 TextButton 和 FilledButton', (tester) async {
        // Arrange
        await tester.pumpWidget(createTestWidget(title: '標題', message: '訊息'));
        await tester.pumpAndSettle();

        // Assert
        expect(find.byType(TextButton), findsOneWidget);
        expect(find.byType(FilledButton), findsOneWidget);
      });
    });

    group('危險操作樣式', () {
      testWidgets('isDangerous 為 true 時確認按鈕應使用紅色', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(title: '刪除', message: '確定要刪除嗎？', isDangerous: true),
        );
        await tester.pumpAndSettle();

        // Assert - 檢查按鈕存在
        final filledButton = find.byType(FilledButton);
        expect(filledButton, findsOneWidget);

        // 檢查 FilledButton 的 style 是否有設定
        final button = tester.widget<FilledButton>(filledButton);
        expect(button.style, isNotNull);
      });

      testWidgets('isDangerous 為 false 時確認按鈕應使用預設樣式', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(title: '確認', message: '確定要執行嗎？', isDangerous: false),
        );
        await tester.pumpAndSettle();

        // Assert
        final filledButton = find.byType(FilledButton);
        expect(filledButton, findsOneWidget);

        final button = tester.widget<FilledButton>(filledButton);
        expect(button.style, isNull);
      });
    });

    group('屬性存取', () {
      testWidgets('title 屬性應可存取', (tester) async {
        // Arrange
        const expectedTitle = '測試標題';
        await tester.pumpWidget(
          createTestWidget(title: expectedTitle, message: '訊息'),
        );
        await tester.pumpAndSettle();

        // Assert
        final widget = tester.widget<ConfirmDialog>(find.byType(ConfirmDialog));
        expect(widget.title, expectedTitle);
      });

      testWidgets('message 屬性應可存取', (tester) async {
        // Arrange
        const expectedMessage = '測試訊息內容';
        await tester.pumpWidget(
          createTestWidget(title: '標題', message: expectedMessage),
        );
        await tester.pumpAndSettle();

        // Assert
        final widget = tester.widget<ConfirmDialog>(find.byType(ConfirmDialog));
        expect(widget.message, expectedMessage);
      });

      testWidgets('isDangerous 屬性應可存取', (tester) async {
        // Arrange
        await tester.pumpWidget(
          createTestWidget(title: '標題', message: '訊息', isDangerous: true),
        );
        await tester.pumpAndSettle();

        // Assert
        final widget = tester.widget<ConfirmDialog>(find.byType(ConfirmDialog));
        expect(widget.isDangerous, isTrue);
      });
    });
  });

  group('showConfirmDialog', () {
    testWidgets('應顯示對話框', (tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  onPressed: () =>
                      showConfirmDialog(context, title: '測試', message: '測試訊息'),
                  child: const Text('顯示對話框'),
                ),
              );
            },
          ),
        ),
      );

      // Act
      await tester.tap(find.text('顯示對話框'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('測試'), findsOneWidget);
      expect(find.text('測試訊息'), findsOneWidget);
    });

    testWidgets('點擊確認應返回 true', (tester) async {
      // Arrange
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    result = await showConfirmDialog(
                      context,
                      title: '確認操作',
                      message: '確定嗎？',
                    );
                  },
                  child: const Text('顯示'),
                ),
              );
            },
          ),
        ),
      );

      // Act
      await tester.tap(find.text('顯示'));
      await tester.pumpAndSettle();
      // 找 FilledButton 內的確認文字
      await tester.tap(find.widgetWithText(FilledButton, '確認'));
      await tester.pumpAndSettle();

      // Assert
      expect(result, isTrue);
    });

    testWidgets('點擊取消應返回 false', (tester) async {
      // Arrange
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    result = await showConfirmDialog(
                      context,
                      title: '確認',
                      message: '確定嗎？',
                    );
                  },
                  child: const Text('顯示'),
                ),
              );
            },
          ),
        ),
      );

      // Act
      await tester.tap(find.text('顯示'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();

      // Assert
      expect(result, isFalse);
    });

    testWidgets('應支援 isDangerous 參數', (tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  onPressed: () => showConfirmDialog(
                    context,
                    title: '刪除',
                    message: '確定刪除？',
                    confirmText: '刪除',
                    isDangerous: true,
                  ),
                  child: const Text('顯示'),
                ),
              );
            },
          ),
        ),
      );

      // Act
      await tester.tap(find.text('顯示'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('刪除'), findsNWidgets(2)); // 按鈕和標題
      final dialog = tester.widget<ConfirmDialog>(find.byType(ConfirmDialog));
      expect(dialog.isDangerous, isTrue);
    });
  });
}
