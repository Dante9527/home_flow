/// SceneListScreen Widget 測試
///
/// 測試場景列表畫面的渲染行為和場景卡片顯示。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/ui/scene/view_models/scene_list_view_model.dart';
import 'package:home_flow/ui/scene/widgets/scene_card.dart';
import 'package:home_flow/ui/scene/widgets/scene_list_screen.dart';
import 'package:home_flow/ui/shared/adaptive_scaffold.dart';
import 'package:home_flow/ui/shared/skeletons/skeleton_loader.dart';
import 'package:home_flow/ui/shared/error_view.dart';

// 響應式尺寸常數
import 'package:home_flow/config/responsive/screen_sizes.dart';

// 測試輔助工具
import '../../helpers/test_app.dart';
import '../../helpers/test_data.dart';

void main() {
  group('SceneListScreen', () {
    late List<Scene> testScenes;

    setUp(() {
      testScenes = [
        TestData.fixedScene(id: 'scene-1', name: '回家模式'),
        TestData.fixedScene(id: 'scene-2', name: '離家模式'),
        TestData.fixedScene(id: 'scene-3', name: '睡眠模式'),
      ];
    });

    /// 建立測試 Widget
    Widget createTestWidget({
      required AsyncValue<SceneListState> asyncValue,
      Size screenSize = galaxyS21,
    }) {
      return ProviderScope(
        overrides: [
          sceneListViewModelProvider.overrideWith(
            () => _MockSceneListViewModel(asyncValue),
          ),
        ],
        child: TestApp(screenSize: screenSize, child: const SceneListScreen()),
      );
    }

    group('載入狀態', () {
      testWidgets('手機版應顯示 SceneListSkeleton', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncLoading(),
            screenSize: galaxyS21,
          ),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
        expect(find.byType(SceneCard), findsNothing);
      });

      testWidgets('平板版應顯示 SceneGridSkeleton', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: const AsyncLoading(),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
      });

      testWidgets('AppBar 應顯示「場景」標題', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncLoading()),
        );
        await tester.pump();

        // 「場景」可能出現在 AppBar 和導航元件中
        expect(find.text('場景'), findsWidgets);
      });
    });

    group('成功載入資料', () {
      testWidgets('應顯示所有場景名稱', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(SceneListState(scenes: testScenes)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('回家模式'), findsOneWidget);
        expect(find.text('離家模式'), findsOneWidget);
        expect(find.text('睡眠模式'), findsOneWidget);
      });

      testWidgets('應顯示 SceneCard', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(SceneListState(scenes: testScenes)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SceneCard), findsNWidgets(3));
      });

      testWidgets('應顯示新增場景按鈕', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(SceneListState(scenes: testScenes)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.add), findsOneWidget);
      });

      testWidgets('應顯示 AdaptiveScaffold', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(SceneListState(scenes: testScenes)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AdaptiveScaffold), findsOneWidget);
      });
    });

    group('空狀態', () {
      testWidgets('無場景時應顯示「沒有場景」', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(const SceneListState())),
        );
        await tester.pumpAndSettle();

        expect(find.text('沒有場景'), findsOneWidget);
      });

      testWidgets('空狀態應顯示新增場景按鈕', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(const SceneListState())),
        );
        await tester.pumpAndSettle();

        expect(find.text('建立場景'), findsOneWidget);
      });

      testWidgets('空狀態應顯示說明文字', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(const SceneListState())),
        );
        await tester.pumpAndSettle();

        expect(find.text('建立場景來自動執行一系列動作'), findsOneWidget);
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
        final error = Exception('無法載入場景列表');
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncError(error, StackTrace.current)),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('無法載入場景列表'), findsOneWidget);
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
            asyncValue: AsyncData(SceneListState(scenes: testScenes)),
            screenSize: galaxyS21,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RefreshIndicator), findsOneWidget);
      });

      testWidgets('平板版應顯示場景數量', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(SceneListState(scenes: testScenes)),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('3 個場景'), findsOneWidget);
      });

      testWidgets('平板版應顯示「所有場景」標題', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(SceneListState(scenes: testScenes)),
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('所有場景'), findsOneWidget);
      });
    });
  });
}

/// Mock SceneListViewModel
///
/// 用於測試的假 ViewModel，支援精確控制 AsyncNotifier 狀態。
class _MockSceneListViewModel extends SceneListViewModel {
  final AsyncValue<SceneListState> _mockState;
  final Completer<SceneListState> _completer = Completer<SceneListState>();

  _MockSceneListViewModel(this._mockState);

  @override
  FutureOr<SceneListState> build() {
    final mockState = _mockState;
    if (mockState is AsyncData<SceneListState>) {
      return mockState.value;
    } else if (mockState is AsyncError<SceneListState>) {
      throw mockState.error;
    } else {
      // AsyncLoading - 返回永不完成的 Future
      return _completer.future;
    }
  }

  @override
  Future<bool> executeScene(String sceneId) async {
    return true;
  }

  @override
  Future<bool> deleteScene(String sceneId) async {
    return true;
  }

  @override
  Future<void> refresh() async {}
}
