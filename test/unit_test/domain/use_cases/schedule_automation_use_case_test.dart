/// ScheduleAutomationUseCase 測試
///
/// 驗證自動化排程用例的時間驗證與 ID 衝突檢測。
///
/// ## 測試涵蓋範圍
/// - 過去時間拋出 ValidationException
/// - 重複 ID 拋出 ConflictException
/// - 成功排程回傳 Automation 並呼叫 repository.schedule
/// - Repository 未知例外包裝為 ValidationException
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/repositories/automation_repository.dart';
import 'package:home_flow/domain/use_cases/schedule_automation_use_case.dart';
import 'package:home_flow/utils/result.dart';

void main() {
  group('ScheduleAutomationUseCase', () {
    late _FakeAutomationRepository repository;
    late ScheduleAutomationUseCase useCase;

    setUp(() {
      repository = _FakeAutomationRepository();
      useCase = ScheduleAutomationUseCase(
        repository,
        now: () => DateTime(2024, 1, 1, 8, 0),
      );
    });

    test('過去時間應丟 ValidationException', () async {
      final automation = Automation(
        id: 'a1',
        name: 'Past',
        triggers: [TimeTrigger(timeOfDay: '07:00')],
        actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
      );

      final result = await useCase.execute(automation);

      expect(result, isA<Error>());
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ValidationException>()),
      );
    });

    test('重複 ID 應丟 ConflictException', () async {
      final automation = Automation(
        id: 'a1',
        name: 'Valid',
        triggers: [TimeTrigger(timeOfDay: '09:00')],
        actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
      );

      final result = await useCase.execute(automation, existing: [automation]);

      expect(result, isA<Error>());
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ConflictException>()),
      );
    });

    test('成功路徑應回傳 ok 並呼叫 repository', () async {
      final automation = Automation(
        id: 'a1',
        name: 'Valid',
        triggers: [TimeTrigger(timeOfDay: '09:00')],
        actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
      );

      final result = await useCase.execute(automation);

      result.when(
        onOk: (saved) {
          expect(saved.id, 'a1');
          expect(repository.lastSaved, isNotNull);
        },
        onError: (error) => fail('不應失敗: $error'),
      );
    });

    test('資料層未知例外應包裝為 ValidationException', () async {
      repository.shouldThrow = true;
      final automation = Automation(
        id: 'a1',
        name: 'Valid',
        triggers: [TimeTrigger(timeOfDay: '09:00')],
        actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
      );

      final result = await useCase.execute(automation);

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (error) => expect(error, isA<ValidationException>()),
      );
    });
  });
}

class _FakeAutomationRepository implements AutomationRepository {
  Automation? lastSaved;
  bool shouldThrow = false;

  @override
  Future<Result<List<Automation>>> getAutomations() async => Result.ok([]);

  @override
  Future<Result<Automation>> getAutomation(String id) async {
    throw UnimplementedError('not needed');
  }

  @override
  Future<Result<Automation>> createAutomation(Automation automation) async {
    if (shouldThrow) {
      throw Exception('boom');
    }
    lastSaved = automation;
    return Result.ok(automation);
  }

  @override
  Future<Result<Automation>> updateAutomation(Automation automation) async {
    if (shouldThrow) {
      throw Exception('boom');
    }
    lastSaved = automation;
    return Result.ok(automation);
  }

  @override
  Future<Result<void>> deleteAutomation(String id) async {
    return Result.ok(null);
  }
}
