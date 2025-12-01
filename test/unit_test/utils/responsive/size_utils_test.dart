/// 尺寸工具函數測試
///
/// 驗證 size_utils.dart 的尺寸查找、比例計算、相似度判斷與縮放相關工具函數。
///
/// ## 測試涵蓋範圍
/// - 依名稱取得常見裝置尺寸並處理錯誤輸入
/// - 計算寬高比、橫直向判斷與對角線長度
/// - 尺寸相似度判斷與縮放至指定寬高的邏輯
/// - Size 擴充方法的便利 API 行為
///
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/utils/responsive/size_utils.dart';

void main() {
  group('getSizeByName', () {
    test('返回正確的 iPhone 尺寸', () {
      expect(getSizeByName('iPhone SE'), const Size(375, 667));
      expect(getSizeByName('iPhone 14'), const Size(390, 844));
      expect(getSizeByName('iPhone 14 Pro Max'), const Size(430, 932));
    });

    test('返回正確的 iPad 尺寸', () {
      expect(getSizeByName('iPad Mini'), const Size(744, 1133));
      expect(getSizeByName('iPad Pro 12.9"'), const Size(1024, 1366));
    });

    test('返回正確的 Android 尺寸', () {
      expect(getSizeByName('Pixel 5'), const Size(393, 851));
      expect(getSizeByName('Galaxy S21'), const Size(360, 800));
    });

    test('返回正確的桌面尺寸', () {
      expect(getSizeByName('Desktop HD'), const Size(1920, 1080));
      expect(getSizeByName('Desktop 4K'), const Size(3840, 2160));
    });

    test('未知設備返回 null', () {
      expect(getSizeByName('Unknown Device'), isNull);
    });

    test('空字串拋出 ArgumentError', () {
      expect(() => getSizeByName(''), throwsArgumentError);
    });
  });

  group('getAspectRatio', () {
    test('正確計算寬高比', () {
      expect(getAspectRatio(const Size(1920, 1080)), closeTo(1.778, 0.001));
      expect(getAspectRatio(const Size(1080, 1920)), closeTo(0.5625, 0.001));
      expect(getAspectRatio(const Size(100, 100)), 1.0);
    });

    test('寬度或高度不是正數時拋出 ArgumentError', () {
      expect(() => getAspectRatio(const Size(0, 100)), throwsArgumentError);
      expect(() => getAspectRatio(const Size(100, 0)), throwsArgumentError);
      expect(() => getAspectRatio(const Size(-100, 100)), throwsArgumentError);
    });
  });

  group('isLandscape 和 isPortrait', () {
    test('isLandscape 正確判斷橫向', () {
      expect(isLandscape(const Size(800, 600)), isTrue);
      expect(isLandscape(const Size(600, 800)), isFalse);
      expect(isLandscape(const Size(100, 100)), isFalse);
    });

    test('isPortrait 正確判斷直向', () {
      expect(isPortrait(const Size(600, 800)), isTrue);
      expect(isPortrait(const Size(800, 600)), isFalse);
      expect(isPortrait(const Size(100, 100)), isFalse);
    });
  });

  group('getDiagonalPixels', () {
    test('正確計算對角線長度', () {
      expect(getDiagonalPixels(const Size(1920, 1080)), closeTo(2202.9, 0.1));
      expect(getDiagonalPixels(const Size(300, 400)), 500.0);
    });
  });

  group('isSimilarSize', () {
    test('在容差範圍內視為相似', () {
      expect(isSimilarSize(const Size(390, 844), const Size(393, 852)), isTrue);
      expect(isSimilarSize(const Size(100, 100), const Size(100, 100)), isTrue);
    });

    test('超出容差範圍不相似', () {
      expect(
        isSimilarSize(const Size(390, 844), const Size(430, 932)),
        isFalse,
      );
    });

    test('自訂容差值', () {
      expect(
        isSimilarSize(const Size(390, 844), const Size(393, 852), tolerance: 5),
        isFalse,
      );
      expect(
        isSimilarSize(const Size(100, 100), const Size(102, 103), tolerance: 5),
        isTrue,
      );
    });

    test('負數容差拋出 ArgumentError', () {
      expect(
        () => isSimilarSize(
          const Size(100, 100),
          const Size(100, 100),
          tolerance: -1,
        ),
        throwsArgumentError,
      );
    });
  });

  group('scaleToWidth', () {
    test('正確縮放到目標寬度', () {
      final scaled = scaleToWidth(const Size(1920, 1080), 960);
      expect(scaled.width, 960);
      expect(scaled.height, 540);
    });

    test('寬度不是正數時拋出 ArgumentError', () {
      expect(() => scaleToWidth(const Size(0, 100), 100), throwsArgumentError);
      expect(() => scaleToWidth(const Size(100, 100), 0), throwsArgumentError);
    });
  });

  group('scaleToHeight', () {
    test('正確縮放到目標高度', () {
      final scaled = scaleToHeight(const Size(1920, 1080), 540);
      expect(scaled.width, 960);
      expect(scaled.height, 540);
    });

    test('高度不是正數時拋出 ArgumentError', () {
      expect(() => scaleToHeight(const Size(100, 0), 100), throwsArgumentError);
      expect(() => scaleToHeight(const Size(100, 100), 0), throwsArgumentError);
    });
  });

  group('landscape', () {
    test('翻轉為橫向模式', () {
      expect(landscape(const Size(600, 800)), const Size(800, 600));
      expect(landscape(const Size(800, 600)), const Size(600, 800));
    });
  });

  group('SizeExtension', () {
    test('isLandscape getter', () {
      expect(const Size(800, 600).isLandscape, isTrue);
      expect(const Size(600, 800).isLandscape, isFalse);
    });

    test('isPortrait getter', () {
      expect(const Size(600, 800).isPortrait, isTrue);
      expect(const Size(800, 600).isPortrait, isFalse);
    });

    test('diagonal getter', () {
      expect(const Size(300, 400).diagonal, 500.0);
    });

    test('landscape getter', () {
      expect(const Size(600, 800).landscape, const Size(800, 600));
      expect(const Size(800, 600).landscape, const Size(800, 600));
    });

    test('portrait getter', () {
      expect(const Size(800, 600).portrait, const Size(600, 800));
      expect(const Size(600, 800).portrait, const Size(600, 800));
    });

    test('scale 方法', () {
      expect(const Size(100, 50).scale(2.0), const Size(200, 100));
      expect(const Size(100, 50).scale(0.5), const Size(50, 25));
    });

    test('scale 使用負數或 0 拋出 ArgumentError', () {
      expect(() => const Size(100, 50).scale(0), throwsArgumentError);
      expect(() => const Size(100, 50).scale(-1), throwsArgumentError);
    });

    test('scaleToWidth 方法', () {
      final scaled = const Size(1920, 1080).scaleToWidth(960);
      expect(scaled.width, 960);
      expect(scaled.height, 540);
    });

    test('scaleToWidth 遇到非正值拋出 ArgumentError', () {
      expect(() => const Size(0, 100).scaleToWidth(100), throwsArgumentError);
      expect(() => const Size(100, 100).scaleToWidth(0), throwsArgumentError);
    });

    test('scaleToHeight 方法', () {
      final scaled = const Size(1920, 1080).scaleToHeight(540);
      expect(scaled.width, 960);
      expect(scaled.height, 540);
    });

    test('scaleToHeight 遇到非正值拋出 ArgumentError', () {
      expect(() => const Size(100, 0).scaleToHeight(100), throwsArgumentError);
      expect(() => const Size(100, 100).scaleToHeight(0), throwsArgumentError);
    });
  });
}
