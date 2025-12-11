/// ValidateSceneUseCase 測試
///
/// 驗證場景驗證用例的成功與錯誤處理邏輯。
///
/// ## 測試涵蓋範圍
/// - 成功驗證回傳 Scene 實例
/// - Repository 拋出 DomainException 轉為 Result.error
/// - 未知例外包裝為 ValidationException
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/repositories/scene_repository.dart';
import 'package:home_flow/domain/use_cases/validate_scene_use_case.dart';
import 'package:home_flow/utils/result.dart';

void main() {
  group('ValidateSceneUseCase', () {
    test('成功應回傳場景', () async {
      final scene = Scene(
        id: 's1',
        name: 'Valid',
        actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
      );
      final repo = _FakeSceneRepository(Result.ok(scene));
      final useCase = ValidateSceneUseCase(repo);

      final result = await useCase.execute('s1');

      result.when(
        onOk: (value) => expect(value, scene),
        onError: (e) => fail('不應失敗: $e'),
      );
    });

    test('Repository 丟 DomainException 應轉為 Result.error', () async {
      final repo = _FakeSceneRepository(null, throwDomain: true);
      final useCase = ValidateSceneUseCase(repo);

      final result = await useCase.execute('s1');

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConflictException>()),
      );
    });

    test('未知例外應包裝成 ValidationException', () async {
      final repo = _FakeSceneRepository(null, throwUnknown: true);
      final useCase = ValidateSceneUseCase(repo);

      final result = await useCase.execute('s1');

      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ValidationException>()),
      );
    });
  });
}

class _FakeSceneRepository implements SceneRepository {
  _FakeSceneRepository(
    this.result, {
    this.throwDomain = false,
    this.throwUnknown = false,
  });

  final Result<Scene>? result;
  final bool throwDomain;
  final bool throwUnknown;

  @override
  Future<Result<void>> executeScene(String sceneId) =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<List<Scene>>> getScenes() =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<Scene>> validateScene(String sceneId) async {
    if (throwDomain) throw const ConflictException('conflict');
    if (throwUnknown) throw Exception('boom');
    if (result == null) throw UnimplementedError();
    return result!;
  }

  @override
  Future<Result<Scene>> getScene(String id) =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<Scene>> createScene(Scene scene) =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<Scene>> updateScene(Scene scene) =>
      throw UnimplementedError('not needed');

  @override
  Future<Result<void>> deleteScene(String id) =>
      throw UnimplementedError('not needed');
}
