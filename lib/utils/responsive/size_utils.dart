/// 螢幕尺寸工具函數
///
/// 提供尺寸計算、轉換、縮放等工具函數,以及 Size 擴展方法。
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:home_flow/config/responsive/screen_sizes.dart';

// ============================================
// 工具函數
// ============================================

/// 根據設備名稱獲取對應的尺寸。
///
/// 支援的設備名稱包括:
/// - iPhone: 'iPhone SE', 'iPhone 8', 'iPhone X', 'iPhone 12', 'iPhone 14' 等
/// - iPad: 'iPad Mini', 'iPad Air', 'iPad Pro 11"', 'iPad Pro 12.9"'
/// - Android: 'Pixel 5', 'Galaxy S21', 'OnePlus 9' 等
/// - 平板: 'Galaxy Tab S7', 'Lenovo Tab P11', '10.1" Tablet'
/// - 桌面: 'Laptop 13"', 'Desktop HD', 'Desktop 2K', 'Desktop 4K'
///
/// 參數:
/// - [deviceName] 設備名稱,不可為空
///
/// 返回對應的 [Size],如果找不到則返回 `null`。
///
/// 拋出:
/// - [ArgumentError] 如果 deviceName 為空字串
///
/// 範例:
/// ```dart
/// final size = getSizeByName('iPhone 14');
/// // Size(390, 844)
///
/// final unknownSize = getSizeByName('Unknown Device');
/// // null
/// ```
Size? getSizeByName(String deviceName) {
  if (deviceName.isEmpty) {
    throw ArgumentError('deviceName cannot be empty');
  }

  return switch (deviceName) {
    'iPhone SE' => iPhoneSE,
    'iPhone 8' => iPhone8,
    'iPhone 8 Plus' => iPhone8Plus,
    'iPhone X' => iPhoneX,
    'iPhone XR' => iPhoneXR,
    'iPhone XS Max' => iPhoneXSMax,
    'iPhone 12 mini' => iPhone12Mini,
    'iPhone 12' => iPhone12,
    'iPhone 12 Pro Max' => iPhone12ProMax,
    'iPhone 14' => iPhone14,
    'iPhone 14 Plus' => iPhone14Plus,
    'iPhone 14 Pro' => iPhone14Pro,
    'iPhone 14 Pro Max' => iPhone14ProMax,
    'iPad Mini' => iPadMini,
    'iPad 10.2"' => iPad10_2,
    'iPad Air' => iPadAir,
    'iPad Pro 11"' => iPadPro11,
    'iPad Pro 12.9"' => iPadPro12_9,
    'Pixel 5' => pixel5,
    'Pixel 6' => pixel6,
    'Pixel 6 Pro' => pixel6Pro,
    'Galaxy S21' => galaxyS21,
    'Galaxy S21 Ultra' => galaxyS21Ultra,
    'Galaxy Note 20' => galaxyNote20,
    'OnePlus 9' => onePlus9,
    'Galaxy Tab S7' => galaxyTabS7,
    'Galaxy Tab S8' => galaxyTabS8,
    'Lenovo Tab P11' => lenovoTabP11,
    '10.1" Tablet' => tablet10_1,
    'Laptop 13"' => laptop13,
    'Laptop 15"' => laptop15,
    'Desktop HD' => desktopHD,
    'Desktop 2K' => desktop2K,
    'Desktop 4K' => desktop4K,
    _ => null,
  };
}

/// 計算尺寸的寬高比。
///
/// 寬高比 = 寬度 / 高度
///
/// 參數:
/// - [size] 螢幕尺寸,寬度和高度必須為正數
///
/// 返回寬高比。
///
/// 拋出:
/// - [ArgumentError] 如果 size 的寬度或高度不是正數
///
/// 範例:
/// ```dart
/// final ratio = getAspectRatio(Size(1920, 1080));
/// // 約 1.778 (16:9)
/// ```
double getAspectRatio(Size size) {
  if (size.width <= 0 || size.height <= 0) {
    throw ArgumentError(
      'Size dimensions must be positive, got: ${size.width} x ${size.height}',
    );
  }

  return size.width / size.height;
}

/// 判斷尺寸是否為橫向模式。
///
/// 橫向模式: 寬度 > 高度
///
/// 參數:
/// - [size] 螢幕尺寸
///
/// 返回 `true` 如果是橫向模式,否則 `false`。
///
/// 範例:
/// ```dart
/// isLandscape(Size(800, 600)); // true
/// isLandscape(Size(600, 800)); // false
/// ```
bool isLandscape(Size size) {
  return size.width > size.height;
}

/// 判斷尺寸是否為直向模式。
///
/// 直向模式: 高度 > 寬度
///
/// 參數:
/// - [size] 螢幕尺寸
///
/// 返回 `true` 如果是直向模式,否則 `false`。
///
/// 範例:
/// ```dart
/// isPortrait(Size(600, 800)); // true
/// isPortrait(Size(800, 600)); // false
/// ```
bool isPortrait(Size size) {
  return size.height > size.width;
}

/// 計算尺寸的對角線長度 (像素)。
///
/// 對角線長度 = √(寬² + 高²)
///
/// 參數:
/// - [size] 螢幕尺寸
///
/// 返回對角線長度 (像素)。
///
/// 範例:
/// ```dart
/// final diagonal = getDiagonalPixels(Size(1920, 1080));
/// // 約 2202.9 像素
/// ```
double getDiagonalPixels(Size size) {
  return sqrt(pow(size.width, 2) + pow(size.height, 2));
}

/// 比較兩個尺寸是否相似。
///
/// 如果兩個尺寸的寬度和高度差異都在容差範圍內,則視為相似。
///
/// 參數:
/// - [size1] 第一個尺寸
/// - [size2] 第二個尺寸
/// - [tolerance] 容差值 (預設 20 像素),必須為非負數
///
/// 返回 `true` 如果兩個尺寸相似,否則 `false`。
///
/// 拋出:
/// - [ArgumentError] 如果 tolerance 為負數
///
/// 範例:
/// ```dart
/// isSimilarSize(Size(390, 844), Size(393, 852));
/// // true (差異在預設容差 20 像素內)
///
/// isSimilarSize(Size(390, 844), Size(430, 932));
/// // false (差異超過預設容差)
///
/// isSimilarSize(Size(390, 844), Size(393, 852), tolerance: 5);
/// // false (差異超過 5 像素)
/// ```
bool isSimilarSize(Size size1, Size size2, {double tolerance = 20}) {
  if (tolerance < 0) {
    throw ArgumentError('tolerance must be non-negative, got: $tolerance');
  }

  return (size1.width - size2.width).abs() <= tolerance &&
      (size1.height - size2.height).abs() <= tolerance;
}

/// 根據目標寬度縮放尺寸。
///
/// 保持寬高比不變,將尺寸縮放到指定寬度。
///
/// 參數:
/// - [size] 原始尺寸,寬度必須為正數
/// - [targetWidth] 目標寬度,必須為正數
///
/// 返回縮放後的新尺寸。
///
/// 拋出:
/// - [ArgumentError] 如果 size.width 或 targetWidth 不是正數
///
/// 範例:
/// ```dart
/// final scaled = scaleToWidth(Size(1920, 1080), 960);
/// // Size(960, 540) - 寬度縮小一半,高度也相應縮小
/// ```
Size scaleToWidth(Size size, double targetWidth) {
  if (size.width <= 0) {
    throw ArgumentError('size.width must be positive, got: ${size.width}');
  }
  if (targetWidth <= 0) {
    throw ArgumentError('targetWidth must be positive, got: $targetWidth');
  }

  final scale = targetWidth / size.width;

  return Size(targetWidth, size.height * scale);
}

/// 根據目標高度縮放尺寸。
///
/// 保持寬高比不變,將尺寸縮放到指定高度。
///
/// 參數:
/// - [size] 原始尺寸,高度必須為正數
/// - [targetHeight] 目標高度,必須為正數
///
/// 返回縮放後的新尺寸。
///
/// 拋出:
/// - [ArgumentError] 如果 size.height 或 targetHeight 不是正數
///
/// 範例:
/// ```dart
/// final scaled = scaleToHeight(Size(1920, 1080), 540);
/// // Size(960, 540) - 高度縮小一半,寬度也相應縮小
/// ```
Size scaleToHeight(Size size, double targetHeight) {
  if (size.height <= 0) {
    throw ArgumentError('size.height must be positive, got: ${size.height}');
  }

  if (targetHeight <= 0) {
    throw ArgumentError('targetHeight must be positive, got: $targetHeight');
  }

  final scale = targetHeight / size.height;

  return Size(size.width * scale, targetHeight);
}

/// 將尺寸翻轉為橫向模式。
///
/// 交換寬度和高度,使寬度 > 高度。
///
/// 參數:
/// - [size] 原始尺寸
///
/// 返回橫向模式的新尺寸。
///
/// 範例:
/// ```dart
/// final landscapeSize = landscape(Size(600, 800));
/// // Size(800, 600)
/// ```
Size landscape(Size size) => Size(size.height, size.width);

// ============================================
// Size Extension
// ============================================

/// Size 擴展方法,提供尺寸的便捷屬性和操作。
///
/// 允許使用簡潔的語法操作尺寸:
/// ```dart
/// final ratio = mySize.aspectRatio;
/// final diagonal = mySize.diagonal;
/// final rotated = mySize.landscape;
/// final scaled = mySize.scale(0.5);
/// ```
extension SizeExtension on Size {
  /// 是否為橫向模式 (寬度 > 高度)。
  ///
  /// 範例:
  /// ```dart
  /// Size(800, 600).isLandscape; // true
  /// ```
  bool get isLandscape => width > height;

  /// 是否為直向模式 (高度 > 寬度)。
  ///
  /// 範例:
  /// ```dart
  /// Size(600, 800).isPortrait; // true
  /// ```
  bool get isPortrait => height > width;

  /// 對角線長度 (像素) = √(寬² + 高²)。
  ///
  /// 範例:
  /// ```dart
  /// Size(1920, 1080).diagonal; // 約 2202.9 像素
  /// ```
  double get diagonal => sqrt(pow(width, 2) + pow(height, 2));

  /// 翻轉為橫向模式 (寬度 = max(寬, 高), 高度 = min(寬, 高))。
  ///
  /// 範例:
  /// ```dart
  /// Size(600, 800).landscape; // Size(800, 600)
  /// Size(800, 600).landscape; // Size(800, 600) - 已經是橫向
  /// ```
  Size get landscape => Size(max(width, height), min(width, height));

  /// 翻轉為直向模式 (寬度 = min(寬, 高), 高度 = max(寬, 高))。
  ///
  /// 範例:
  /// ```dart
  /// Size(800, 600).portrait; // Size(600, 800)
  /// Size(600, 800).portrait; // Size(600, 800) - 已經是直向
  /// ```
  Size get portrait => Size(min(width, height), max(width, height));

  /// 按倍數縮放尺寸。
  ///
  /// 參數:
  /// - [factor] 縮放倍數,必須為正數
  ///
  /// 返回縮放後的新尺寸。
  ///
  /// 拋出:
  /// - [ArgumentError] 如果 factor 不是正數
  ///
  /// 範例:
  /// ```dart
  /// Size(1920, 1080).scale(0.5); // Size(960, 540)
  /// Size(100, 50).scale(2.0);    // Size(200, 100)
  /// ```
  Size scale(double factor) {
    if (factor <= 0) {
      throw ArgumentError('factor must be positive, got: $factor');
    }

    return Size(width * factor, height * factor);
  }

  /// 縮放到指定寬度,保持寬高比。
  ///
  /// 參數:
  /// - [targetWidth] 目標寬度,必須為正數
  ///
  /// 返回縮放後的新尺寸。
  ///
  /// 拋出:
  /// - [ArgumentError] 如果 width 或 targetWidth 不是正數
  ///
  /// 範例:
  /// ```dart
  /// Size(1920, 1080).scaleToWidth(960); // Size(960, 540)
  /// ```
  Size scaleToWidth(double targetWidth) {
    if (width <= 0) {
      throw ArgumentError('width must be positive, got: $width');
    }

    if (targetWidth <= 0) {
      throw ArgumentError('targetWidth must be positive, got: $targetWidth');
    }

    final scale = targetWidth / width;

    return Size(targetWidth, height * scale);
  }

  /// 縮放到指定高度,保持寬高比。
  ///
  /// 參數:
  /// - [targetHeight] 目標高度,必須為正數
  ///
  /// 返回縮放後的新尺寸。
  ///
  /// 拋出:
  /// - [ArgumentError] 如果 height 或 targetHeight 不是正數
  ///
  /// 範例:
  /// ```dart
  /// Size(1920, 1080).scaleToHeight(540); // Size(960, 540)
  /// ```
  Size scaleToHeight(double targetHeight) {
    if (height <= 0) {
      throw ArgumentError('height must be positive, got: $height');
    }

    if (targetHeight <= 0) {
      throw ArgumentError('targetHeight must be positive, got: $targetHeight');
    }

    final scale = targetHeight / height;

    return Size(width * scale, targetHeight);
  }
}
