/// MQTT 主題匹配工具函數測試套件。
///
/// 此測試檔案驗證 [isTopicMatch]、[extractDeviceId]、[extractRoomId]、
/// [extractSceneId] 等 MQTT 主題匹配和 ID 提取功能。
///
/// ## 測試涵蓋範圍
///
/// - **isTopicMatch**: MQTT 通配符匹配(+ 和 #)、邊界情況、異常處理
/// - **extractDeviceId**: 從 devices/{id}/... 提取設備 ID
/// - **extractRoomId**: 從 rooms/{id}/... 提取房間 ID
/// - **extractSceneId**: 從 scenes/{id}/... 提取場景 ID
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/utils/mqtt/topic_matcher.dart';

void main() {
  group('isTopicMatch', () {
    group('正常匹配', () {
      test('精確匹配: 相同的主題和模式返回 true', () {
        // Arrange
        final topic = 'devices/light/status';
        final pattern = 'devices/light/status';

        // Act
        final result = isTopicMatch(topic, pattern);

        // Assert
        expect(result, isTrue);
      });

      test('單層通配符(+): 可匹配一個層級', () {
        // Arrange
        final topic = 'devices/light/status';
        final pattern = 'devices/+/status';

        // Act
        final result = isTopicMatch(topic, pattern);

        // Assert
        expect(result, isTrue);
      });

      test('單層通配符(+): 不同值也能匹配', () {
        final result = isTopicMatch(
          'devices/switch/status',
          'devices/+/status',
        );
        expect(result, isTrue);
      });

      test('多層通配符(#): 可匹配多個層級', () {
        final result = isTopicMatch('devices/light/status', 'devices/#');
        expect(result, isTrue);
      });

      test('多層通配符(#): 可匹配更多層級', () {
        final result = isTopicMatch('devices/light/status/online', 'devices/#');
        expect(result, isTrue);
      });

      test('多層通配符(#): 可匹配零層(有斜線)', () {
        final result = isTopicMatch('devices/light', 'devices/#');
        expect(result, isTrue);
      });

      test('只有 #: 匹配任何主題', () {
        final result = isTopicMatch('any/topic', '#');
        expect(result, isTrue);
      });

      test('複合通配符(+/#): 可同時使用', () {
        final result = isTopicMatch(
          'devices/light/status/online',
          'devices/+/status/#',
        );
        expect(result, isTrue);
      });

      test('多個 +: 可匹配多個層級', () {
        final result = isTopicMatch('a/b/c/d', '+/+/+/+');
        expect(result, isTrue);
      });

      test('複雜組合: 多層通配符組合', () {
        final result = isTopicMatch('rooms/bedroom/temp/max', 'rooms/+/+/#');
        expect(result, isTrue);
      });
    });

    group('不匹配', () {
      test('層級過多: 超過模式層級返回 false', () {
        final result = isTopicMatch(
          'devices/light/status/online',
          'devices/light/status',
        );
        expect(result, isFalse);
      });

      test('層級不足: 少於模式層級返回 false', () {
        final result = isTopicMatch('devices/light', 'devices/light/status');
        expect(result, isFalse);
      });

      test('前綴不符: 不同的前綴無法匹配', () {
        final result = isTopicMatch('rooms/bedroom', 'devices/+/status');
        expect(result, isFalse);
      });

      test('+ 無法跨層: 單層通配符只匹配一層', () {
        final result = isTopicMatch(
          'devices/light/inner/status',
          'devices/+/status',
        );
        expect(result, isFalse);
      });

      test('部分匹配不足: 層級數不符', () {
        final result = isTopicMatch('devices/light', 'devices/+/status');
        expect(result, isFalse);
      });

      test('錯誤前綴: 完全不同的主題', () {
        final result = isTopicMatch('test', 'devices/#');
        expect(result, isFalse);
      });

      test('內容不匹配: 精確匹配失敗', () {
        final result = isTopicMatch(
          'devices/light/temp',
          'devices/light/status',
        );
        expect(result, isFalse);
      });

      test('# 前層級不符: # 前的層級必須匹配', () {
        final result = isTopicMatch('devices/switch/status', 'rooms/#');
        expect(result, isFalse);
      });
    });

    group('邊界情況', () {
      test('空 ID 匹配 +: + 可以匹配空字串', () {
        final result = isTopicMatch('devices//status', 'devices/+/status');
        expect(result, isTrue);
      });

      test('空 ID 但層級存在: 空層級仍算一層', () {
        final result = isTopicMatch('devices//status', 'devices/+/+/status');
        expect(result, isFalse);
      });

      test('# 可匹配零層: devices 匹配 devices/#', () {
        final result = isTopicMatch('devices', 'devices/#');
        expect(result, isTrue);
      });

      test('# 匹配有 /: devices/ 後有內容', () {
        final result = isTopicMatch('devices/light', 'devices/#');
        expect(result, isTrue);
      });

      test('單一 #: 匹配任何主題', () {
        final result = isTopicMatch('anything', '#');
        expect(result, isTrue);
      });

      test('複雜路徑: 深層嵌套匹配', () {
        final result = isTopicMatch(
          'home/devices/light/bedroom/status/online',
          'home/devices/+/bedroom/#',
        );
        expect(result, isTrue);
      });

      test('多 + 與空層: + 可匹配空字串', () {
        final result = isTopicMatch('a//c', '+/+/+');
        expect(result, isTrue);
      });

      test('根層級 #: # 匹配所有層級', () {
        final result = isTopicMatch('top/level', '#');
        expect(result, isTrue);
      });
    });

    group('異常情況', () {
      test('空主題: 拋出 ArgumentError', () {
        expect(
          () => isTopicMatch('', 'devices/+/status'),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.message,
              'message',
              contains('topic cannot be empty'),
            ),
          ),
        );
      });

      test('空模式: 拋出 ArgumentError', () {
        expect(
          () => isTopicMatch('devices/light/status', ''),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.message,
              'message',
              contains('pattern cannot be empty'),
            ),
          ),
        );
      });

      test('# 在中間: 拋出 ArgumentError', () {
        expect(
          () => isTopicMatch('devices/light/status', 'devices/#/status'),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.message,
              'message',
              contains('# wildcard can only appear at the end'),
            ),
          ),
        );
      });

      test('多個 #: 拋出 ArgumentError', () {
        expect(
          () => isTopicMatch('devices/light', 'devices/#/#'),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.message,
              'message',
              contains('cannot contain more than one #'),
            ),
          ),
        );
      });
    });
  });

  group('extractDeviceId', () {
    group('正常提取', () {
      test('標準格式: 從 devices/{id}/... 提取 ID', () {
        // Arrange
        final topic = 'devices/light-001/status';

        // Act
        final result = extractDeviceId(topic);

        // Assert
        expect(result, equals('light-001'));
      });

      test('數字 ID: 正常提取', () {
        final result = extractDeviceId('devices/001/state');
        expect(result, equals('001'));
      });

      test('複雜命名: 包含下劃線和破折號', () {
        final result = extractDeviceId('devices/device_smart_light-v2/online');
        expect(result, equals('device_smart_light-v2'));
      });

      test('多層主題: 只取第二層的 ID', () {
        final result = extractDeviceId('devices/light/status/online/extra');
        expect(result, equals('light'));
      });
    });

    group('格式驗證', () {
      test('不是 devices 前綴: 返回 null', () {
        final result = extractDeviceId('rooms/light/status');
        expect(result, isNull);
      });

      test('層級不足: 返回 null', () {
        final result = extractDeviceId('devices');
        expect(result, isNull);
      });

      test('只有前綴: 最小有效格式', () {
        final result = extractDeviceId('devices/light');
        expect(result, equals('light'));
      });

      test('空 ID: 返回 null', () {
        final result = extractDeviceId('devices//status');
        expect(result, isNull);
      });

      test('空 ID (多層): 返回 null', () {
        final result = extractDeviceId('devices//online/extra');
        expect(result, isNull);
      });
    });

    group('異常情況', () {
      test('空字串: 拋出 ArgumentError', () {
        expect(
          () => extractDeviceId(''),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.message,
              'message',
              contains('topic cannot be empty'),
            ),
          ),
        );
      });
    });
  });

  group('extractRoomId', () {
    group('正常提取', () {
      test('標準格式: 從 rooms/{id}/... 提取 ID', () {
        final result = extractRoomId('rooms/living-room/status');
        expect(result, equals('living-room'));
      });

      test('簡單 ID: 正常提取', () {
        final result = extractRoomId('rooms/bedroom/temp');
        expect(result, equals('bedroom'));
      });

      test('複雜命名: 包含數字和符號', () {
        final result = extractRoomId('rooms/room-001_master/humidity');
        expect(result, equals('room-001_master'));
      });

      test('多層主題: 只取第二層的 ID', () {
        final result = extractRoomId('rooms/bedroom/temp/max/daily');
        expect(result, equals('bedroom'));
      });
    });

    group('格式驗證', () {
      test('不是 rooms 前綴: 返回 null', () {
        final result = extractRoomId('devices/light/status');
        expect(result, isNull);
      });

      test('層級不足: 返回 null', () {
        final result = extractRoomId('rooms');
        expect(result, isNull);
      });

      test('只有前綴: 最小有效格式', () {
        final result = extractRoomId('rooms/bedroom');
        expect(result, equals('bedroom'));
      });

      test('空 ID: 返回 null', () {
        final result = extractRoomId('rooms//status');
        expect(result, isNull);
      });

      test('空 ID (多層): 返回 null', () {
        final result = extractRoomId('rooms//temp/max');
        expect(result, isNull);
      });
    });

    group('異常情況', () {
      test('空字串: 拋出 ArgumentError', () {
        expect(() => extractRoomId(''), throwsA(isA<ArgumentError>()));
      });
    });
  });

  group('extractSceneId', () {
    group('正常提取', () {
      test('標準格式: 從 scenes/{id}/... 提取 ID', () {
        final result = extractSceneId('scenes/movie-mode/status');
        expect(result, equals('movie-mode'));
      });

      test('簡單 ID: 正常提取', () {
        final result = extractSceneId('scenes/sleep/activated');
        expect(result, equals('sleep'));
      });

      test('複雜命名: 包含下劃線和數字', () {
        final result = extractSceneId('scenes/scene_morning_v2/state');
        expect(result, equals('scene_morning_v2'));
      });

      test('多層主題: 只取第二層的 ID', () {
        final result = extractSceneId('scenes/entertainment/lights/dimmed');
        expect(result, equals('entertainment'));
      });
    });

    group('格式驗證', () {
      test('不是 scenes 前綴: 返回 null', () {
        final result = extractSceneId('devices/light/status');
        expect(result, isNull);
      });

      test('層級不足: 返回 null', () {
        final result = extractSceneId('scenes');
        expect(result, isNull);
      });

      test('只有前綴: 最小有效格式', () {
        final result = extractSceneId('scenes/movie');
        expect(result, equals('movie'));
      });

      test('空 ID: 返回 null', () {
        final result = extractSceneId('scenes//status');
        expect(result, isNull);
      });

      test('空 ID (多層): 返回 null', () {
        final result = extractSceneId('scenes//lights/on');
        expect(result, isNull);
      });
    });

    group('異常情況', () {
      test('空字串: 拋出 ArgumentError', () {
        expect(() => extractSceneId(''), throwsA(isA<ArgumentError>()));
      });
    });
  });
}
