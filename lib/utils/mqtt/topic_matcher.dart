/// MQTT 主題匹配工具函數
///
/// 提供 MQTT 主題匹配和 ID 提取功能。
library;

// ============================================
// 私有輔助函數
// ============================================

/// 驗證輸入參數的基本合法性。
///
/// 拋出:
/// - [ArgumentError] 如果 topic 為空
/// - [ArgumentError] 如果 pattern 為空
void _validateInputs(String topic, String pattern) {
  if (topic.isEmpty) {
    throw ArgumentError('topic cannot be empty');
  }

  if (pattern.isEmpty) {
    throw ArgumentError('pattern cannot be empty');
  }
}

/// 驗證 # 通配符符合 MQTT 規則。
///
/// 拋出:
/// - [ArgumentError] 如果 pattern 包含多個 #
/// - [ArgumentError] 如果 # 不在末尾
void _validateHashWildcard(String pattern) {
  final hashCount = pattern.split('').where((c) => c == '#').length;

  if (hashCount > 1) {
    throw ArgumentError('pattern cannot contain more than one # wildcard');
  }

  final hashIndex = pattern.indexOf('#');

  if (hashIndex != -1 && hashIndex != pattern.length - 1) {
    throw ArgumentError(
      '# wildcard can only appear at the end of pattern, got: $pattern',
    );
  }
}

/// 將 topic 和 pattern 按 '/' 拆分為部分列表。
///
/// 返回包含 topicParts 和 patternParts 的 Record。
({List<String> topicParts, List<String> patternParts}) _splitTopicAndPattern(
  String topic,
  String pattern,
) {
  return (topicParts: topic.split('/'), patternParts: pattern.split('/'));
}

/// 檢查模式最後一部分是否為 #。
bool _hasHashWildcard(List<String> patternParts) {
  return patternParts.isNotEmpty && patternParts.last == '#';
}

/// 處理包含 # 通配符的模式匹配。
///
/// # 可以匹配零個或多個層級。
bool _matchWithHashWildcard(
  List<String> topicParts,
  List<String> patternParts,
) {
  if (topicParts.length < patternParts.length - 1) {
    return false;
  }

  // 檢查 # 之前的部分
  for (var i = 0; i < patternParts.length - 1; i++) {
    if (patternParts[i] != '+' && patternParts[i] != topicParts[i]) {
      return false;
    }
  }

  return true;
}

/// 處理不含 # 的精確長度匹配。
bool _matchWithoutHashWildcard(
  List<String> topicParts,
  List<String> patternParts,
) {
  // 長度必須相同
  if (topicParts.length != patternParts.length) {
    return false;
  }

  // 逐層比對
  for (var i = 0; i < patternParts.length; i++) {
    if (patternParts[i] != '+' && patternParts[i] != topicParts[i]) {
      return false;
    }
  }

  return true;
}

// ============================================
// 公開 API
// ============================================

/// 判斷 MQTT 主題是否匹配模式。
///
/// 支援 MQTT 通配符:
/// - `+` 單層通配符:匹配一個層級的任意內容
/// - `#` 多層通配符:匹配零個或多個層級,只能出現在模式末尾
///
/// 參數:
/// - [topic] 實際主題,不可為空
/// - [pattern] 匹配模式,不可為空
///
/// 返回 `true` 如果主題匹配模式,否則 `false`。
///
/// 拋出:
/// - [ArgumentError] 如果 topic 或 pattern 為空
/// - [ArgumentError] 如果 pattern 包含多個 # 或 # 不在末尾
///
/// 範例:
/// ```dart
/// isTopicMatch('devices/light/status', 'devices/+/status');
/// // true
///
/// isTopicMatch('devices/light/status/online', 'devices/#');
/// // true
///
/// isTopicMatch('devices/light', 'devices/+/status');
/// // false
///
/// // 錯誤用法 - # 必須在最後
/// isTopicMatch('devices/light/status', 'devices/#/status');
/// // 拋出 ArgumentError
/// ```
bool isTopicMatch(String topic, String pattern) {
  _validateInputs(topic, pattern);
  _validateHashWildcard(pattern);

  final (:topicParts, :patternParts) = _splitTopicAndPattern(topic, pattern);

  if (_hasHashWildcard(patternParts)) {
    return _matchWithHashWildcard(topicParts, patternParts);
  }

  return _matchWithoutHashWildcard(topicParts, patternParts);
}

// ============================================
// ID 提取
// ============================================

/// 從主題中提取設備 ID。
///
/// 從格式為 `devices/{deviceId}/...` 的主題中提取設備 ID。
///
/// 參數:
/// - [topic] 主題字串,不可為空
///
/// 返回設備 ID,如果格式不符則返回 `null`。
///
/// 拋出:
/// - [ArgumentError] 如果 topic 為空字串
///
/// 範例:
/// ```dart
/// extractDeviceId('devices/light-001/status');
/// // 'light-001'
///
/// extractDeviceId('rooms/bedroom/temp');
/// // null
///
/// extractDeviceId('devices//status');
/// // null (空 ID)
/// ```
String? extractDeviceId(String topic) {
  if (topic.isEmpty) {
    throw ArgumentError('topic cannot be empty');
  }

  final parts = topic.split('/');

  if (parts.length >= 2 && parts[0] == 'devices' && parts[1].isNotEmpty) {
    return parts[1];
  }

  return null;
}

/// 從主題中提取房間 ID。
///
/// 從格式為 `rooms/{roomId}/...` 的主題中提取房間 ID。
///
/// 參數:
/// - [topic] 主題字串,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 topic 為空字串
///
/// 範例:
/// ```dart
/// extractRoomId('rooms/living-room/status');
/// // 'living-room'
/// ```
String? extractRoomId(String topic) {
  if (topic.isEmpty) {
    throw ArgumentError('topic cannot be empty');
  }

  final parts = topic.split('/');

  if (parts.length >= 2 && parts[0] == 'rooms' && parts[1].isNotEmpty) {
    return parts[1];
  }

  return null;
}

/// 從主題中提取場景 ID。
///
/// 從格式為 `scenes/{sceneId}/...` 的主題中提取場景 ID。
///
/// 參數:
/// - [topic] 主題字串,不可為空
///
/// 拋出:
/// - [ArgumentError] 如果 topic 為空字串
///
/// 範例:
/// ```dart
/// extractSceneId('scenes/movie-mode/status');
/// // 'movie-mode'
/// ```
String? extractSceneId(String topic) {
  if (topic.isEmpty) {
    throw ArgumentError('topic cannot be empty');
  }

  final parts = topic.split('/');

  if (parts.length >= 2 && parts[0] == 'scenes' && parts[1].isNotEmpty) {
    return parts[1];
  }

  return null;
}
