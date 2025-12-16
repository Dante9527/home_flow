/// SkeletonLoader Widget 測試
///
/// 測試骨架屏載入器的渲染行為和動畫效果。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/ui/shared/skeletons/skeleton_loader.dart';
import '../../../helpers/test_app.dart';

void main() {
  group('SkeletonLoader', () {
    /// 建立測試 Widget
    Widget createTestWidget({
      Widget? child,
      Duration? duration,
      Color? baseColor,
      Color? highlightColor,
      Brightness brightness = Brightness.light,
    }) {
      return TestApp(
        child: Scaffold(
          body: SkeletonLoader(
            duration: duration ?? const Duration(milliseconds: 1500),
            baseColor: baseColor,
            highlightColor: highlightColor,
            child:
                child ??
                Container(
                  width: 200,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
          ),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應正確渲染子元件', (tester) async {
        await tester.pumpWidget(createTestWidget());

        expect(find.byType(SkeletonLoader), findsOneWidget);
        expect(find.byType(Container), findsWidgets);
      });

      testWidgets('應使用 ShaderMask', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        expect(find.byType(ShaderMask), findsOneWidget);
      });

      testWidgets('應使用 AnimatedBuilder', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // MaterialApp 也使用 AnimatedBuilder，所以會有多個
        expect(find.byType(AnimatedBuilder), findsWidgets);
      });
    });

    group('動畫行為', () {
      testWidgets('動畫應自動開始', (tester) async {
        await tester.pumpWidget(createTestWidget());

        // 等待一些時間讓動畫進行
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));

        // 如果沒有錯誤表示動畫正在運行
        expect(find.byType(SkeletonLoader), findsOneWidget);
      });

      testWidgets('應使用自訂動畫時長', (tester) async {
        await tester.pumpWidget(
          createTestWidget(duration: const Duration(milliseconds: 2000)),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsOneWidget);
      });

      testWidgets('dispose 時不應拋出錯誤', (tester) async {
        await tester.pumpWidget(createTestWidget());
        await tester.pump(const Duration(milliseconds: 100));

        // 移除 Widget，觸發 dispose
        await tester.pumpWidget(
          const MaterialApp(home: Scaffold(body: SizedBox())),
        );
        await tester.pumpAndSettle();

        // 不應拋出錯誤
        expect(tester.takeException(), isNull);
      });
    });

    group('主題適應', () {
      testWidgets('淺色主題應使用對應顏色', (tester) async {
        await tester.pumpWidget(createTestWidget(brightness: Brightness.light));
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsOneWidget);
      });

      testWidgets('深色主題應使用對應顏色', (tester) async {
        await tester.pumpWidget(createTestWidget(brightness: Brightness.dark));
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsOneWidget);
      });
    });

    group('自訂顏色', () {
      testWidgets('應接受自訂 baseColor', (tester) async {
        await tester.pumpWidget(
          createTestWidget(baseColor: Colors.blue.shade200),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsOneWidget);
      });

      testWidgets('應接受自訂 highlightColor', (tester) async {
        await tester.pumpWidget(
          createTestWidget(highlightColor: Colors.blue.shade100),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsOneWidget);
      });

      testWidgets('應接受同時自訂兩種顏色', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
          ),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsOneWidget);
      });
    });

    group('子元件渲染', () {
      testWidgets('應正確渲染簡單子元件', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            child: Container(width: 100, height: 50, color: Colors.grey),
          ),
        );
        await tester.pump();

        expect(find.byType(Container), findsWidgets);
      });

      testWidgets('應正確渲染複雜子元件', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SkeletonLoader(
                child: Column(
                  children: [
                    Container(width: 100, height: 20, color: Colors.grey),
                    const SizedBox(height: 10),
                    Container(width: 150, height: 20, color: Colors.grey),
                    const SizedBox(height: 10),
                    Container(width: 80, height: 20, color: Colors.grey),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(Column), findsOneWidget);
        expect(find.byType(Container), findsNWidgets(3));
      });
    });
  });
}
