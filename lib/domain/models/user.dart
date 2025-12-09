/// 使用者領域模型
///
/// 封裝應用程式內使用者資料的抽象,提供 ID/email/名稱/驗證等欄位供業務邏輯與 UI 使用。
///
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

/// 使用者領域模型
///
/// 代表應用程式中的使用者實體。包含使用者基本資料如 ID、email、名稱、頭像等
///
/// 欄位:
/// - [id] 使用者唯一識別碼,由後端系統生成
/// - [email] 電子郵件地址,用於登入與唯一識別使用者
/// - [name] 使用者顯示名稱
/// - [avatarUrl] 使用者頭像 URL,可選
/// - [emailVerified] 電子郵件是否已驗證
/// - [createdAt] 帳號建立時間
/// - [lastLoginAt] 最後登入時間,可選
///
/// 範例:
/// ```dart
/// const user = User(
///   id: 'user-123',
///   email: 'john@example.com',
///   name: 'John Doe',
///   avatarUrl: 'https://example.com/avatar.jpg',
///   emailVerified: true,
///   createdAt: DateTime(2024, 1, 15),
///   lastLoginAt: DateTime(2024, 1, 20),
/// );
///
/// // 使用 copyWith 更新部分欄位
/// final updatedUser = user.copyWith(
///   name: 'John Smith',
///   lastLoginAt: DateTime.now(),
/// );
///
/// // Freezed 自動提供值相等性比較
/// print(user == updatedUser); // false (name 不同)
/// ```
@freezed
abstract class User with _$User {
  /// 用於自訂方法的私有建構子
  const User._();

  /// 建構 User 實例
  ///
  /// 所有必填欄位不可為空字串,透過 @Assert 驗證。
  ///
  /// 參數:
  /// - [id] 使用者唯一識別碼,不可為空字串
  /// - [email] 電子郵件地址,不可為空字串
  /// - [name] 使用者顯示名稱,不可為空字串
  /// - [avatarUrl] 使用者頭像 URL,可選
  /// - [emailVerified] 電子郵件是否已驗證
  /// - [createdAt] 帳號建立時間
  /// - [lastLoginAt] 最後登入時間,可選
  ///
  /// 拋出:
  /// - [AssertionError] 當 id、email 或 name 為空字串時
  @Assert("id != ''", 'id 不可為空')
  @Assert("email != ''", 'email 不可為空')
  @Assert("name != ''", 'name 不可為空')
  const factory User({
    required String id,
    required String email,
    required String name,
    String? avatarUrl,
    required bool emailVerified,
    required DateTime createdAt,
    DateTime? lastLoginAt,
  }) = _User;
}
