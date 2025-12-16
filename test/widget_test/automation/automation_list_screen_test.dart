/// AutomationListScreen Widget 測試
///
/// 測試自動化列表畫面的渲染行為和自動化卡片顯示。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/ui/automation/view_models/automation_list_view_model.dart';
import 'package:home_flow/ui/automation/widgets/automation_card.dart';
import 'package:home_flow/ui/automation/widgets/automation_list_screen.dart';
import 'package:home_flow/ui/shared/adaptive_scaffold.dart';
import 'package:home_flow/ui/shared/skeletons/skeleton_loader.dart';
import 'package:home_flow/ui/shared/error_view.dart';

// 響應式尺寸常數
import 'package:home_flow/config/responsive/screen_sizes.dart';

// 測試輔助工具
import '../../helpers/test_app.dart';
import '../../helpers/test_data.dart';

void main() {
  group('AutomationListScreen', () {
    late List<Automation> testAutomations;

    setUp(() {
      testAutomations = [
        TestData.fixedAutomation(id: 'auto-1', name: '早安自動化'),
        TestData.fixedAutomation(id: 'auto-2', name: '晚安自動化'),
        TestData.fixedAutomation(id: 'auto-3', name: '離家自動化'),
      ];
    });

    /// 建立測試 Widget
    Widget createTestWidget({
      required AsyncValue<List<Automation>> asyncValue,
      Size screenSize = galaxyS21,
    }) {
      return ProviderScope(
        overrides: [
          automationListViewModelProvider.overrideWith(
            () => _MockAutomationListViewModel(asyncValue),
          ),
        ],
        child: TestApp(
          screenSize: screenSize,
          child: const AutomationListScreen(),
        ),
      );
    }

    group('載入狀態', () {
      testWidgets('應顯示 AutomationListSkeleton', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncLoading()),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
        expect(find.byType(AutomationCard), findsNothing);
      });

      testWidgets('AppBar 應顯示「自動化」標題', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncLoading()),
        );
        await tester.pump();

        // 「自動化」可能出現在 AppBar 和導航元件中
        expect(find.text('自動化'), findsWidgets);
      });
    });

    group('成功載入資料', () {
      testWidgets('應顯示所有自動化名稱', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAutomations)),
        );
        await tester.pumpAndSettle();

        expect(find.text('早安自動化'), findsOneWidget);
        expect(find.text('晚安自動化'), findsOneWidget);
        expect(find.text('離家自動化'), findsOneWidget);
      });

      testWidgets('應顯示 AutomationCard', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAutomations)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AutomationCard), findsNWidgets(3));
      });

      testWidgets('應顯示新增自動化按鈕', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAutomations)),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.add), findsOneWidget);
      });

      testWidgets('應顯示 AdaptiveScaffold', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAutomations)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AdaptiveScaffold), findsOneWidget);
      });

      testWidgets('應顯示 RefreshIndicator', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(testAutomations)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RefreshIndicator), findsOneWidget);
      });
    });

    group('空狀態', () {
      testWidgets('無自動化時應顯示「沒有自動化」', (tester) async {
        await tester.pumpWidget(createTestWidget(asyncValue: AsyncData([])));
        await tester.pumpAndSettle();

        expect(find.text('沒有自動化'), findsOneWidget);
      });

      testWidgets('空狀態應顯示建立自動化按鈕', (tester) async {
        await tester.pumpWidget(createTestWidget(asyncValue: AsyncData([])));
        await tester.pumpAndSettle();

        expect(find.text('建立自動化'), findsOneWidget);
      });

      testWidgets('空狀態應顯示說明文字', (tester) async {
        await tester.pumpWidget(createTestWidget(asyncValue: AsyncData([])));
        await tester.pumpAndSettle();

        expect(find.text('設定自動化規則讓設備自動運作'), findsOneWidget);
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
        final error = Exception('無法載入自動化列表');
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncError(error, StackTrace.current)),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('無法載入自動化列表'), findsOneWidget);
      });
    });
  });
}

/// Mock AutomationListViewModel
class _MockAutomationListViewModel extends AutomationListViewModel {
  final AsyncValue<List<Automation>> _mockState;
  final Completer<List<Automation>> _completer = Completer<List<Automation>>();

  _MockAutomationListViewModel(this._mockState);

  @override
  FutureOr<List<Automation>> build() {
    final mockState = _mockState;
    if (mockState is AsyncData<List<Automation>>) {
      return mockState.value;
    } else if (mockState is AsyncError<List<Automation>>) {
      throw mockState.error;
    } else {
      return _completer.future;
    }
  }

  @override
  Future<bool> toggleEnabled(String automationId) async {
    return true;
  }

  @override
  Future<bool> deleteAutomation(String automationId) async {
    return true;
  }

  @override
  Future<void> refresh() async {}
}
