/// Domain 例外測試
///
/// 驗證 domain_exception.dart 中定義的例外類型繼承體系與錯誤訊息。
///
/// ## 測試涵蓋範圍
/// - 所有例外類型繼承自 DomainException
/// - ValidationException、NotFoundException、ConflictException、ConnectivityException
/// - 例外訊息包含在 toString() 中
/// - cause 欄位正確追蹤原始錯誤
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';

void main() {
  test('各例外應繼承 DomainException 並包含訊息/原因', () {
    final cause = Exception('root cause');
    final validation = ValidationException('invalid', cause: cause);
    final notFound = NotFoundException('missing');
    final conflict = ConflictException('conflict');
    final connectivity = ConnectivityException('offline');

    final exceptions = [validation, notFound, conflict, connectivity];

    for (final exception in exceptions) {
      expect(exception, isA<DomainException>());
      expect(exception.toString(), contains(exception.message));
    }

    expect(validation.cause, cause);
  });
}
