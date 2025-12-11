/// AuthMapper 測試
///
/// 驗證 TokensDto 與 AuthTokens 的雙向轉換、驗證邏輯與 ISO 8601 日期處理。
///
/// ## 測試涵蓋範圍
/// - tokensToDomain 正常欄位映射、tokenType 預設與各式 ISO 8601 字串
/// - tokensToDomain 面對無效 expiresAt 時拋出 ValidationException
/// - tokensFromDomain 轉回 ISO 8601 文字並保持 UTC 精度
/// - 雙向轉換 (DTO → Domain → DTO 與 Domain → DTO → Domain) 維持資料一致性
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/models/dto/auth_dtos.dart';
import 'package:home_flow/data/models/mappers/auth_mapper.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';

void main() {
  group('AuthMapper', () {
    group('tokensToDomain', () {
      test('應該正確轉換 TokensDto 為 AuthTokens', () {
        // Arrange
        const dto = TokensDto(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: '2024-12-31T23:59:59Z',
          tokenType: 'Bearer',
        );

        // Act
        final tokens = AuthMapper.tokensToDomain(dto);

        // Assert
        expect(tokens.accessToken, 'access_token_123');
        expect(tokens.refreshToken, 'refresh_token_456');
        expect(tokens.expiresAt, DateTime.parse('2024-12-31T23:59:59Z'));
        expect(tokens.tokenType, 'Bearer');
      });

      test('應該使用預設的 tokenType 為 Bearer', () {
        // Arrange
        const dto = TokensDto(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: '2024-12-31T23:59:59Z',
        );

        // Act
        final tokens = AuthMapper.tokensToDomain(dto);

        // Assert
        expect(tokens.tokenType, 'Bearer');
      });

      test('應該在 expiresAt 格式無效時拋出 ValidationException', () {
        // Arrange
        const dto = TokensDto(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: 'invalid-date-format',
          tokenType: 'Bearer',
        );

        // Act & Assert
        expect(
          () => AuthMapper.tokensToDomain(dto),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              contains('無效的過期時間格式'),
            ),
          ),
        );
      });

      test('應該正確解析各種 ISO 8601 日期格式', () {
        // Arrange
        const testCases = [
          '2024-12-31T23:59:59Z',
          '2024-12-31T23:59:59.999Z',
          '2024-12-31T23:59:59+08:00',
        ];

        for (final dateString in testCases) {
          final dto = TokensDto(
            accessToken: 'access_token_123',
            refreshToken: 'refresh_token_456',
            expiresAt: dateString,
          );

          // Act
          final tokens = AuthMapper.tokensToDomain(dto);

          // Assert
          expect(tokens.expiresAt, isA<DateTime>());
        }
      });
    });

    group('tokensFromDomain', () {
      test('應該正確轉換 AuthTokens 為 TokensDto', () {
        // Arrange
        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: DateTime.parse('2024-12-31T23:59:59Z'),
          tokenType: 'Bearer',
        );

        // Act
        final dto = AuthMapper.tokensFromDomain(tokens);

        // Assert
        expect(dto.accessToken, 'access_token_123');
        expect(dto.refreshToken, 'refresh_token_456');
        expect(dto.expiresAt, '2024-12-31T23:59:59.000Z');
        expect(dto.tokenType, 'Bearer');
      });

      test('應該將過期時間轉換為 ISO 8601 格式', () {
        // Arrange
        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: DateTime.utc(2024, 12, 31, 23, 59, 59),
          tokenType: 'Bearer',
        );

        // Act
        final dto = AuthMapper.tokensFromDomain(tokens);

        // Assert
        expect(dto.expiresAt, matches(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}'));
        expect(DateTime.parse(dto.expiresAt), tokens.expiresAt);
      });
    });

    group('雙向轉換', () {
      test('tokensToDomain → tokensFromDomain 應該保持資料一致性', () {
        // Arrange
        const originalDto = TokensDto(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: '2024-12-31T23:59:59.000Z',
          tokenType: 'Bearer',
        );

        // Act
        final tokens = AuthMapper.tokensToDomain(originalDto);
        final resultDto = AuthMapper.tokensFromDomain(tokens);

        // Assert
        expect(resultDto.accessToken, originalDto.accessToken);
        expect(resultDto.refreshToken, originalDto.refreshToken);
        expect(resultDto.tokenType, originalDto.tokenType);
        // 日期比較
        expect(
          DateTime.parse(resultDto.expiresAt),
          DateTime.parse(originalDto.expiresAt),
        );
      });

      test('fromDomain → toDomain 應該保持資料一致性', () {
        // Arrange
        final originalTokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: DateTime.utc(2024, 12, 31, 23, 59, 59),
          tokenType: 'Bearer',
        );

        // Act
        final dto = AuthMapper.tokensFromDomain(originalTokens);
        final resultTokens = AuthMapper.tokensToDomain(dto);

        // Assert
        expect(resultTokens.accessToken, originalTokens.accessToken);
        expect(resultTokens.refreshToken, originalTokens.refreshToken);
        expect(resultTokens.tokenType, originalTokens.tokenType);
        expect(resultTokens.expiresAt, originalTokens.expiresAt);
      });
    });
  });
}
