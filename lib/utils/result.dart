/// Result 型態定義
///
/// 定義函數式錯誤處理的 Result 型態,支援 Success 與 Error 狀態封裝。
///
library;

/// 一個型別安全的包裝器,用於表示可能成功(帶有值)或失敗(帶有例外)的操作。
///
/// 此類別提供函數式錯誤處理方法,在型別系統中明確表達成功和失敗狀態。
/// 適用於可預期失敗的操作,例如 API 呼叫、檔案 I/O、驗證或資料庫操作。
///
/// ## 為什麼使用 Result?
///
/// - **型別安全**: 在方法簽章中明確表達錯誤處理
/// - **避免靜默失敗**: 強制呼叫者處理成功和錯誤兩種情況
/// - **函數式風格**: 啟用 `map`、`fold` 等函數式程式設計模式
///
/// ## 為什麼只接受 Exception?
///
/// 此實作將錯誤限制為 [Exception] 型別(而非 [Error]),原因如下:
/// - 遵循 Dart 的錯誤處理慣例 (rules.md #108-110)
/// - [Exception] 代表可恢復的錯誤(API 失敗、驗證錯誤)
/// - [Error] 代表程式設計錯誤(空值檢查、型別錯誤),應該讓程式崩潰
/// - 可使用自訂 [Exception] 子類別來表示領域特定的例外
///
/// ## 使用範例
///
/// ```dart
/// // 回傳 Result 的 API 呼叫
/// Future<Result<User>> fetchUser(String id) async {
///   try {
///     final response = await api.get('/users/$id');
///     final user = User.fromJson(response.data);
///     return Result.ok(user);
///   } on ApiException catch (e) {
///     return Result.error(e);
///   } on ValidationException catch (e) {
///     return Result.error(e);
///   }
/// }
///
/// // 使用模式匹配處理結果
/// final result = await fetchUser('123');
/// switch (result) {
///   case Ok(:final value):
///     print('使用者已載入: ${value.name}');
///   case Error(:final error):
///     print('載入使用者失敗: $error');
/// }
///
/// // 或使用函數式方法
/// result
///   .map((user) => user.name)
///   .fold(
///     onOk: (name) => print('歡迎 $name'),
///     onError: (error) => print('錯誤: $error'),
///   );
/// ```
///
/// 另請參閱:
/// - [Ok] 表示成功的結果
/// - [Error] 表示失敗的情況
sealed class Result<T> {
  const Result();

  /// 建立包含 [value] 的成功結果。
  const factory Result.ok(T value) = Ok._;

  /// 建立包含 [error] 的失敗結果。
  const factory Result.error(Exception error) = Error._;

  /// 透過執行 [computation] 並捕捉例外來建立 Result。
  ///
  /// 如果計算成功,回傳包含結果的 [Ok]。
  /// 如果拋出 [Exception],回傳包含該例外的 [Error]。
  ///
  /// 範例:
  /// ```dart
  /// final result = Result.from(() {
  ///   if (someCondition) {
  ///     return 42;
  ///   } else {
  ///     throw Exception('無效條件');
  ///   }
  /// });
  /// ```
  factory Result.from(T Function() computation) {
    try {
      return Result.ok(computation());
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  /// 從 Future 建立 Result,並捕捉例外。
  ///
  /// 如果非同步計算成功,回傳包含結果的 [Ok]。
  /// 如果拋出 [Exception],回傳包含該例外的 [Error]。
  ///
  /// 範例:
  /// ```dart
  /// final result = await Result.fromAsync(() async {
  ///   final response = await http.get(url);
  ///   return response.body;
  /// });
  /// ```
  static Future<Result<T>> fromAsync<T>(
    Future<T> Function() computation,
  ) async {
    try {
      final value = await computation();
      return Result.ok(value);
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  /// 如果是 [Ok],則轉換其值;否則回傳未改變的 [Error]。
  ///
  /// 範例:
  /// ```dart
  /// final result = Result.ok(5);
  /// final doubled = result.map((n) => n * 2); // Ok(10)
  ///
  /// final error = Result<int>.error(Exception('失敗'));
  /// final mapped = error.map((n) => n * 2); // Error(Exception('失敗'))
  /// ```
  Result<R> map<R>(R Function(T value) transform);

  /// 根據成功或失敗執行兩個回呼之一。
  ///
  /// 此方法強制你處理兩種情況並回傳一個值。
  ///
  /// 範例:
  /// ```dart
  /// final result = Result.ok(42);
  /// final message = result.fold(
  ///   onOk: (value) => '取得: $value',
  ///   onError: (error) => '失敗: $error',
  /// );
  /// print(message); // '取得: 42'
  /// ```
  R fold<R>({
    required R Function(T value) onOk,
    required R Function(Exception error) onError,
  });

  /// 根據結果狀態執行回呼。
  ///
  /// 類似 [fold],但用於副作用(回傳 void)。
  ///
  /// 範例:
  /// ```dart
  /// result.when(
  ///   onOk: (value) => print('成功: $value'),
  ///   onError: (error) => print('錯誤: $error'),
  /// );
  /// ```
  void when({
    required void Function(T value) onOk,
    required void Function(Exception error) onError,
  });

  /// 如果是 [Ok] 則回傳值,否則回傳 [defaultValue]。
  ///
  /// 範例:
  /// ```dart
  /// final result = Result<int>.error(Exception('失敗'));
  /// final value = result.getOrElse(0); // 0
  /// ```
  T getOrElse(T defaultValue);

  /// 如果是 [Ok] 則回傳值,否則拋出例外。
  ///
  /// 範例:
  /// ```dart
  /// final result = Result.ok(42);
  /// final value = result.getOrThrow(); // 42
  ///
  /// final error = Result<int>.error(Exception('失敗'));
  /// error.getOrThrow(); // 拋出例外
  /// ```
  T getOrThrow();

  /// 判斷是否為成功結果。
  bool get isOk => this is Ok<T>;

  /// 判斷是否為失敗結果。
  bool get isError => this is Error<T>;
}

/// 表示包含值的成功 [Result]。
///
/// 使用模式匹配來提取值:
/// ```dart
/// if (result case Ok(:final value)) {
///   print('成功: $value');
/// }
/// ```
final class Ok<T> extends Result<T> {
  const Ok._(this.value);

  /// 成功計算出的值。
  final T value;

  @override
  Result<R> map<R>(R Function(T value) transform) {
    return Result.ok(transform(value));
  }

  @override
  R fold<R>({
    required R Function(T value) onOk,
    required R Function(Exception error) onError,
  }) {
    return onOk(value);
  }

  @override
  void when({
    required void Function(T value) onOk,
    required void Function(Exception error) onError,
  }) {
    onOk(value);
  }

  @override
  T getOrElse(T defaultValue) => value;

  @override
  T getOrThrow() => value;

  @override
  String toString() => 'Result<$T>.ok($value)';
}

/// 表示包含例外的失敗 [Result]。
///
/// 使用模式匹配來提取錯誤:
/// ```dart
/// if (result case Error(:final error)) {
///   print('失敗: $error');
/// }
/// ```
final class Error<T> extends Result<T> {
  const Error._(this.error);

  /// 導致操作失敗的例外。
  final Exception error;

  @override
  Result<R> map<R>(R Function(T value) transform) {
    return Result.error(error);
  }

  @override
  R fold<R>({
    required R Function(T value) onOk,
    required R Function(Exception error) onError,
  }) {
    return onError(error);
  }

  @override
  void when({
    required void Function(T value) onOk,
    required void Function(Exception error) onError,
  }) {
    onError(error);
  }

  @override
  T getOrElse(T defaultValue) => defaultValue;

  @override
  T getOrThrow() => throw error;

  @override
  String toString() => 'Result<$T>.error($error)';
}

/// Result 型態的非同步擴展方法
///
/// 提供額外的工具方法,用於處理非同步的 Result 操作,特別是在鏈式呼叫場景中。
extension ResultAsyncExtension<T> on Result<T> {
  /// 非同步版本的 fold
  ///
  /// 與 [fold] 類似,但支援非同步的處理函數。根據 Result 狀態執行對應的
  /// 非同步回呼,並等待結果。
  ///
  /// 參數:
  /// - [onOk] 當 Result 為 [Ok] 時執行的非同步回呼
  /// - [onError] 當 Result 為 [Error] 時執行的非同步回呼
  ///
  /// 返回兩個回呼之一的結果。
  ///
  /// 範例:
  /// ```dart
  /// final result = Result.ok(42);
  /// final message = await result.foldAsync(
  ///   onOk: (value) async {
  ///     await saveToDatabase(value);
  ///     return '儲存成功: $value';
  ///   },
  ///   onError: (error) async {
  ///     await logError(error);
  ///     return '錯誤: $error';
  ///   },
  /// );
  /// ```
  Future<R> foldAsync<R>({
    required Future<R> Function(T value) onOk,
    required Future<R> Function(Exception error) onError,
  }) async {
    return switch (this) {
      Ok(:final value) => await onOk(value),
      Error(:final error) => await onError(error),
    };
  }

  /// 將 Result 轉換為另一個可能失敗的 Result
  ///
  /// 類似 [map],但轉換函數本身也可能失敗 (返回 Result)。
  /// 如果原 Result 為 [Error],錯誤會直接傳播,不執行轉換。
  /// 如果原 Result 為 [Ok],執行轉換並返回新的 Result。
  ///
  /// 參數:
  /// - [transform] 轉換函數,接收值並返回新的 Result
  ///
  /// 返回轉換後的 Result。如果原 Result 或轉換失敗,返回相應的 Error。
  ///
  /// 範例:
  /// ```dart
  /// // 鏈式 Repository 操作
  /// final userResult = await authRepo.getCurrentUser();
  /// final devicesResult = await userResult.flatMapAsync(
  ///   (user) => deviceRepo.getDevicesByUser(user.id),
  /// );
  /// // 如果 getCurrentUser 失敗,不會呼叫 getDevicesByUser
  /// // 如果 getCurrentUser 成功但 getDevicesByUser 失敗,返回後者的錯誤
  /// ```
  Future<Result<R>> flatMapAsync<R>(
    Future<Result<R>> Function(T value) transform,
  ) async {
    return switch (this) {
      Ok(:final value) => await transform(value),
      Error(:final error) => Result.error(error),
    };
  }
}
