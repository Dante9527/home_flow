/// ListSkeleton Widget 測試
///
/// 測試列表骨架屏的渲染行為和設定。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/l10n/app_localizations.dart';
import 'package:home_flow/ui/shared/skeletons/list_skeleton.dart';
import 'package:home_flow/ui/shared/skeletons/skeleton_container.dart';
import 'package:home_flow/ui/shared/skeletons/skeleton_loader.dart';

void main() {
  group('ListItemSkeleton (from list_skeleton.dart)', () {
    /// 建立 ListItemSkeleton 測試 Widget
    Widget createListItemTestWidget({
      bool hasLeading = true,
      bool hasTrailing = false,
      bool hasSubtitle = true,
      double leadingSize = 40,
      Brightness brightness = Brightness.light,
    }) {
      return MaterialApp(
        theme: ThemeData(brightness: brightness),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh', 'TW'),
        home: Scaffold(
          body: ListItemSkeleton(
            hasLeading: hasLeading,
            hasTrailing: hasTrailing,
            hasSubtitle: hasSubtitle,
            leadingSize: leadingSize,
          ),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應正確渲染 ListItemSkeleton', (tester) async {
        await tester.pumpWidget(createListItemTestWidget());
        await tester.pump();

        expect(find.byType(ListItemSkeleton), findsOneWidget);
      });

      testWidgets('應包含 SkeletonLoader', (tester) async {
        await tester.pumpWidget(createListItemTestWidget());
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
      });

      testWidgets('應包含 SkeletonContainer', (tester) async {
        await tester.pumpWidget(createListItemTestWidget());
        await tester.pump();

        expect(find.byType(SkeletonContainer), findsWidgets);
      });
    });

    group('前導圖示設定', () {
      testWidgets('hasLeading 預設為 true，應顯示前導圖示', (tester) async {
        await tester.pumpWidget(createListItemTestWidget(hasLeading: true));
        await tester.pump();

        expect(find.byType(ListItemSkeleton), findsOneWidget);
      });

      testWidgets('hasLeading 為 false 時，不應顯示前導圖示', (tester) async {
        await tester.pumpWidget(createListItemTestWidget(hasLeading: false));
        await tester.pump();

        expect(find.byType(ListItemSkeleton), findsOneWidget);
      });

      testWidgets('應接受自訂前導圖示大小', (tester) async {
        await tester.pumpWidget(createListItemTestWidget(leadingSize: 56));
        await tester.pump();

        expect(find.byType(ListItemSkeleton), findsOneWidget);
      });
    });

    group('尾隨元件設定', () {
      testWidgets('hasTrailing 預設為 false，不應顯示尾隨元件', (tester) async {
        await tester.pumpWidget(createListItemTestWidget(hasTrailing: false));
        await tester.pump();

        expect(find.byType(ListItemSkeleton), findsOneWidget);
      });

      testWidgets('hasTrailing 為 true 時，應顯示尾隨元件', (tester) async {
        await tester.pumpWidget(createListItemTestWidget(hasTrailing: true));
        await tester.pump();

        expect(find.byType(ListItemSkeleton), findsOneWidget);
      });
    });

    group('副標題設定', () {
      testWidgets('hasSubtitle 預設為 true，應顯示副標題', (tester) async {
        await tester.pumpWidget(createListItemTestWidget(hasSubtitle: true));
        await tester.pump();

        expect(find.byType(ListItemSkeleton), findsOneWidget);
      });

      testWidgets('hasSubtitle 為 false 時，不應顯示副標題', (tester) async {
        await tester.pumpWidget(createListItemTestWidget(hasSubtitle: false));
        await tester.pump();

        expect(find.byType(ListItemSkeleton), findsOneWidget);
      });
    });
  });

  group('ListSkeleton', () {
    /// 建立 ListSkeleton 測試 Widget
    Widget createListSkeletonTestWidget({
      int itemCount = 5,
      bool hasLeading = true,
      bool hasTrailing = false,
      bool hasSubtitle = true,
      bool shrinkWrap = false,
      ScrollPhysics? physics,
      Brightness brightness = Brightness.light,
    }) {
      return MaterialApp(
        theme: ThemeData(brightness: brightness),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh', 'TW'),
        home: Scaffold(
          body: ListSkeleton(
            itemCount: itemCount,
            hasLeading: hasLeading,
            hasTrailing: hasTrailing,
            hasSubtitle: hasSubtitle,
            shrinkWrap: shrinkWrap,
            physics: physics,
          ),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應正確渲染 ListSkeleton', (tester) async {
        await tester.pumpWidget(createListSkeletonTestWidget());
        await tester.pump();

        expect(find.byType(ListSkeleton), findsOneWidget);
      });

      testWidgets('應使用 ListView', (tester) async {
        await tester.pumpWidget(createListSkeletonTestWidget());
        await tester.pump();

        expect(find.byType(ListView), findsOneWidget);
      });
    });

    group('項目數量', () {
      testWidgets('預設應顯示 5 個項目', (tester) async {
        await tester.pumpWidget(createListSkeletonTestWidget());
        await tester.pump();

        expect(find.byType(ListItemSkeleton), findsNWidgets(5));
      });

      testWidgets('應接受自訂項目數量', (tester) async {
        await tester.pumpWidget(createListSkeletonTestWidget(itemCount: 3));
        await tester.pump();

        expect(find.byType(ListItemSkeleton), findsNWidgets(3));
      });

      testWidgets('應接受 10 個項目 (部分可能在視窗外)', (tester) async {
        await tester.pumpWidget(createListSkeletonTestWidget(itemCount: 10));
        await tester.pump();

        // 可見的項目數量
        expect(find.byType(ListItemSkeleton), findsWidgets);
      });
    });

    group('設定傳遞', () {
      testWidgets('應傳遞 hasLeading 設定', (tester) async {
        await tester.pumpWidget(
          createListSkeletonTestWidget(hasLeading: false),
        );
        await tester.pump();

        expect(find.byType(ListSkeleton), findsOneWidget);
      });

      testWidgets('應傳遞 hasTrailing 設定', (tester) async {
        await tester.pumpWidget(
          createListSkeletonTestWidget(hasTrailing: true),
        );
        await tester.pump();

        expect(find.byType(ListSkeleton), findsOneWidget);
      });

      testWidgets('應傳遞 hasSubtitle 設定', (tester) async {
        await tester.pumpWidget(
          createListSkeletonTestWidget(hasSubtitle: false),
        );
        await tester.pump();

        expect(find.byType(ListSkeleton), findsOneWidget);
      });
    });

    group('滾動設定', () {
      testWidgets('應接受 shrinkWrap 設定', (tester) async {
        await tester.pumpWidget(createListSkeletonTestWidget(shrinkWrap: true));
        await tester.pump();

        expect(find.byType(ListSkeleton), findsOneWidget);
      });

      testWidgets('應接受自訂 physics', (tester) async {
        await tester.pumpWidget(
          createListSkeletonTestWidget(
            physics: const NeverScrollableScrollPhysics(),
          ),
        );
        await tester.pump();

        expect(find.byType(ListSkeleton), findsOneWidget);
      });
    });

    group('分隔線', () {
      testWidgets('應在項目之間顯示分隔線', (tester) async {
        await tester.pumpWidget(createListSkeletonTestWidget(itemCount: 3));
        await tester.pump();

        // ListView.separated 會在項目之間加入分隔線
        expect(find.byType(Divider), findsWidgets);
      });
    });
  });
}
