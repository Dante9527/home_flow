/// AutomationListViewModel 測試
///
/// 測試自動化列表頁面的狀態管理邏輯
///
/// ## 測試涵蓋範圍
/// - 初始化: 載入自動化列表、載入失敗處理
/// - toggleEnabled: 啟用/停用自動化切換
/// - deleteAutomation: 刪除並更新列表
/// - refresh: 重新載入
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/automation_repository_impl.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/repositories/automation_repository.dart';
import 'package:home_flow/ui/automation/view_models/automation_list_view_model.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../test/helpers/test_data.dart';
import 'automation_list_view_model_test.mocks.dart';

@GenerateMocks([AutomationRepository])
void main() {
  group('AutomationListViewModel', () {
    late MockAutomationRepository mockAutomationRepository;
    late ProviderContainer container;

    setUpAll(() {
      // 提供 Mockito 需要的預設值
      provideDummy<Result<List<Automation>>>(Result.ok([]));
      provideDummy<Result<Automation>>(Result.ok(TestData.fixedAutomation()));
      provideDummy<Result<void>>(const Result.ok(null));
    });

    setUp(() {
      mockAutomationRepository = MockAutomationRepository();
    });

    tearDown(() {
      container.dispose();
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          automationRepositoryProvider.overrideWith(
            (_) async => mockAutomationRepository,
          ),
        ],
      );
    }

    group('初始化', () {
      test('應該載入自動化列表', () async {
        final automations = TestData.automationList(count: 3);
        when(
          mockAutomationRepository.getAutomations(),
        ).thenAnswer((_) async => Result.ok(automations));

        container = createContainer();

        final state = await container.read(
          automationListViewModelProvider.future,
        );

        expect(state, hasLength(3));
        verify(mockAutomationRepository.getAutomations()).called(1);
      });

      test('載入失敗時應拋出錯誤', () async {
        when(
          mockAutomationRepository.getAutomations(),
        ).thenAnswer((_) async => Result.error(Exception('載入失敗')));

        container = createContainer();

        // 等待異步操作完成
        Object? caughtError;
        try {
          await container.read(automationListViewModelProvider.future);
        } catch (e) {
          caughtError = e;
        }

        // 可能是原始 Exception 或 Riverpod 的 StateError
        expect(caughtError, isNotNull);
        expect(caughtError, anyOf(isA<Exception>(), isA<StateError>()));
      });
    });

    group('toggleEnabled', () {
      test('應能啟用已停用的自動化', () async {
        final automation = Automation(
          id: 'auto-1',
          name: '測試自動化',
          triggers: [
            Trigger.time(timeOfDay: '07:00', weekdays: const [1]),
          ],
          actions: [
            const SceneAction(
              deviceId: 'device-1',
              command: CommandType.toggle,
            ),
          ],
          enabled: false,
        );

        when(
          mockAutomationRepository.getAutomations(),
        ).thenAnswer((_) async => Result.ok([automation]));
        when(mockAutomationRepository.updateAutomation(any)).thenAnswer(
          (invocation) async =>
              Result.ok(invocation.positionalArguments[0] as Automation),
        );

        container = createContainer();
        await container.read(automationListViewModelProvider.future);

        await container
            .read(automationListViewModelProvider.notifier)
            .toggleEnabled('auto-1');

        final captured =
            verify(
                  mockAutomationRepository.updateAutomation(captureAny),
                ).captured.first
                as Automation;
        expect(captured.enabled, isTrue);
      });

      test('應能停用已啟用的自動化', () async {
        final automation = TestData.fixedAutomation();

        when(
          mockAutomationRepository.getAutomations(),
        ).thenAnswer((_) async => Result.ok([automation]));
        when(mockAutomationRepository.updateAutomation(any)).thenAnswer(
          (invocation) async =>
              Result.ok(invocation.positionalArguments[0] as Automation),
        );

        container = createContainer();
        await container.read(automationListViewModelProvider.future);

        await container
            .read(automationListViewModelProvider.notifier)
            .toggleEnabled('test-automation-1');

        final captured =
            verify(
                  mockAutomationRepository.updateAutomation(captureAny),
                ).captured.first
                as Automation;
        expect(captured.enabled, isFalse);
      });
    });

    group('deleteAutomation', () {
      test('成功刪除自動化應更新列表', () async {
        final auto1 = Automation(
          id: 'auto-1',
          name: '自動化 1',
          triggers: [
            Trigger.time(timeOfDay: '07:00', weekdays: const [1]),
          ],
          actions: [
            const SceneAction(
              deviceId: 'device-1',
              command: CommandType.toggle,
            ),
          ],
          enabled: true,
        );
        final auto2 = Automation(
          id: 'auto-2',
          name: '自動化 2',
          triggers: [
            Trigger.time(timeOfDay: '08:00', weekdays: const [2]),
          ],
          actions: [
            const SceneAction(
              deviceId: 'device-2',
              command: CommandType.toggle,
            ),
          ],
          enabled: true,
        );

        when(
          mockAutomationRepository.getAutomations(),
        ).thenAnswer((_) async => Result.ok([auto1, auto2]));
        when(
          mockAutomationRepository.deleteAutomation(any),
        ).thenAnswer((_) async => const Result.ok(null));

        container = createContainer();
        await container.read(automationListViewModelProvider.future);

        await container
            .read(automationListViewModelProvider.notifier)
            .deleteAutomation('auto-1');

        verify(mockAutomationRepository.deleteAutomation('auto-1')).called(1);
        final state = await container.read(
          automationListViewModelProvider.future,
        );
        expect(state, hasLength(1));
        expect(state.first.id, 'auto-2');
      });
    });

    group('refresh', () {
      test('應該重新載入自動化列表', () async {
        final initialList = TestData.automationList(count: 2);
        final updatedList = TestData.automationList(count: 5);

        when(
          mockAutomationRepository.getAutomations(),
        ).thenAnswer((_) async => Result.ok(initialList));

        container = createContainer();
        await container.read(automationListViewModelProvider.future);

        // 更新 mock 返回值
        when(
          mockAutomationRepository.getAutomations(),
        ).thenAnswer((_) async => Result.ok(updatedList));

        await container
            .read(automationListViewModelProvider.notifier)
            .refresh();

        final state = await container.read(
          automationListViewModelProvider.future,
        );
        expect(state, hasLength(5));
        verify(
          mockAutomationRepository.getAutomations(),
        ).called(2); // 初始 + refresh
      });
    });
  });
}
