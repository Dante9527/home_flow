/// 認證異常
///
/// 定義認證流程中可能發生的異常類型
library;

/// 認證異常類型
///
/// 定義所有可能的認證錯誤類型
enum AuthExceptionType {
  /// Email 格式無效
  invalidEmail,

  /// 密碼未輸入或為空
  passwordRequired,

  /// Email 或密碼錯誤
  invalidCredentials,

  /// 網路連線失敗
  networkError,

  /// 其他未分類的錯誤
  unknown;

  /// 取得預設錯誤訊息
  ///
  /// 返回對應的中文錯誤訊息字串。
  String get message {
    return switch (this) {
      AuthExceptionType.invalidEmail => '請輸入有效的 Email',
      AuthExceptionType.passwordRequired => '請輸入密碼',
      AuthExceptionType.invalidCredentials => 'Email 或密碼錯誤',
      AuthExceptionType.networkError => '網路連線失敗',
      AuthExceptionType.unknown => '登入失敗，請稍後再試',
    };
  }
}

/// 認證異常
///
/// 在認證流程中拋出的異常，包含錯誤類型和可選的詳細訊息
///
/// 參數:
/// - [type] 異常類型
/// - [message] 可選的詳細錯誤訊息
class AuthException implements Exception {
  /// 異常類型
  final AuthExceptionType type;

  /// 詳細錯誤訊息
  final String? message;

  /// 建構子
  ///
  /// 參數:
  /// - [type] 異常類型 (必需)
  /// - [message] 詳細訊息 (可選)
  const AuthException(this.type, [this.message]);

  @override
  String toString() => message ?? type.message;
}
