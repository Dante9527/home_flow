/// 常見螢幕尺寸定義
///
/// 包含常見設備的螢幕尺寸常數,用於測試和模擬不同設備的螢幕尺寸。
///
library;

import 'package:flutter/material.dart';

// ============================================
// iPhone 系列
// ============================================

/// iPhone SE (2nd generation) - 4.7 英吋 (375 x 667 pt)
const Size iPhoneSE = Size(375, 667);

/// iPhone 8 - 4.7 英吋 (375 x 667 pt)
const Size iPhone8 = Size(375, 667);

/// iPhone 8 Plus - 5.5 英吋 (414 x 736 pt)
const Size iPhone8Plus = Size(414, 736);

/// iPhone X / XS / 11 Pro - 5.8 英吋 (375 x 812 pt)
const Size iPhoneX = Size(375, 812);

/// iPhone XR / 11 - 6.1 英吋 (414 x 896 pt)
const Size iPhoneXR = Size(414, 896);

/// iPhone XS Max / 11 Pro Max - 6.5 英吋 (414 x 896 pt)
const Size iPhoneXSMax = Size(414, 896);

/// iPhone 12 mini / 13 mini - 5.4 英吋 (375 x 812 pt)
const Size iPhone12Mini = Size(375, 812);

/// iPhone 12 / 12 Pro / 13 / 13 Pro - 6.1 英吋 (390 x 844 pt)
const Size iPhone12 = Size(390, 844);

/// iPhone 12 Pro Max / 13 Pro Max - 6.7 英吋 (428 x 926 pt)
const Size iPhone12ProMax = Size(428, 926);

/// iPhone 14 - 6.1 英吋 (390 x 844 pt)
const Size iPhone14 = Size(390, 844);

/// iPhone 14 Plus - 6.7 英吋 (428 x 926 pt)
const Size iPhone14Plus = Size(428, 926);

/// iPhone 14 Pro - 6.1 英吋 (393 x 852 pt)
const Size iPhone14Pro = Size(393, 852);

/// iPhone 14 Pro Max - 6.7 英吋 (430 x 932 pt)
const Size iPhone14ProMax = Size(430, 932);

// ============================================
// iPad 系列
// ============================================

/// iPad Mini - 8.3 英吋 (744 x 1133 pt)
const Size iPadMini = Size(744, 1133);

/// iPad 10.2" - 10.2 英吋 (810 x 1080 pt)
const Size iPad10_2 = Size(810, 1080);

/// iPad Air - 10.9 英吋 (820 x 1180 pt)
const Size iPadAir = Size(820, 1180);

/// iPad Pro 11" - 11 英吋 (834 x 1194 pt)
const Size iPadPro11 = Size(834, 1194);

/// iPad Pro 12.9" - 12.9 英吋 (1024 x 1366 pt)
const Size iPadPro12_9 = Size(1024, 1366);

// ============================================
// Android 手機系列
// ============================================

/// Pixel 5 - 6.0 英吋 (393 x 851 dp)
const Size pixel5 = Size(393, 851);

/// Pixel 6 - 6.4 英吋 (412 x 915 dp)
const Size pixel6 = Size(412, 915);

/// Pixel 6 Pro - 6.7 英吋 (412 x 892 dp)
const Size pixel6Pro = Size(412, 892);

/// Samsung Galaxy S21 - 6.2 英吋 (360 x 800 dp)
const Size galaxyS21 = Size(360, 800);

/// Samsung Galaxy S21 Ultra - 6.8 英吋 (384 x 854 dp)
const Size galaxyS21Ultra = Size(384, 854);

/// Samsung Galaxy Note 20 - 6.7 英吋 (412 x 915 dp)
const Size galaxyNote20 = Size(412, 915);

/// OnePlus 9 - 6.55 英吋 (412 x 919 dp)
const Size onePlus9 = Size(412, 919);

// ============================================
// Android 平板系列
// ============================================

/// Samsung Galaxy Tab S7 - 11 英吋 (800 x 1280 dp, scaled from 1600 x 2560)
const Size galaxyTabS7 = Size(800, 1280);

/// Samsung Galaxy Tab S8 - 11 英吋 (800 x 1280 dp, scaled from 1600 x 2560)
const Size galaxyTabS8 = Size(800, 1280);

/// Lenovo Tab P11 - 11 英吋 (600 x 1000 dp, scaled from 1200 x 2000)
const Size lenovoTabP11 = Size(600, 1000);

// ============================================
// 桌面尺寸
// ============================================

/// Laptop 13" - 1280 x 800 pt
const Size laptop13 = Size(1280, 800);

/// Laptop 15" - 1440 x 900 pt
const Size laptop15 = Size(1440, 900);

/// Desktop HD - 1920 x 1080 pt
const Size desktopHD = Size(1920, 1080);

/// Desktop 2K - 2560 x 1440 pt
const Size desktop2K = Size(2560, 1440);

/// Desktop 4K - 3840 x 2160 pt
const Size desktop4K = Size(3840, 2160);

// ============================================
// 特殊尺寸
// ============================================

/// 10.1 吋平板 - 810 x 1280 pt
///
/// 採用 10.1" 平板直向邏輯寬度 810px, 高度 1280px (1920x1200@1.5x)。
/// 符合響應式斷點 tablet10inch 設計。
const Size tablet10_1 = Size(810, 1280);

// ============================================
// 尺寸分類
// ============================================

/// 所有手機尺寸列表
///
/// 包含 iPhone 和 Android 手機的常見尺寸。
const List<Size> allPhones = [
  iPhoneSE,
  iPhone8,
  iPhone8Plus,
  iPhoneX,
  iPhoneXR,
  iPhone12,
  iPhone12Mini,
  iPhone12ProMax,
  iPhone14,
  iPhone14Plus,
  iPhone14Pro,
  iPhone14ProMax,
  pixel5,
  pixel6,
  pixel6Pro,
  galaxyS21,
  galaxyS21Ultra,
  galaxyNote20,
  onePlus9,
];

/// 所有平板尺寸列表
///
/// 包含 iPad 和 Android 平板的常見尺寸。
const List<Size> allTablets = [
  iPadMini,
  iPad10_2,
  iPadAir,
  iPadPro11,
  iPadPro12_9,
  galaxyTabS7,
  galaxyTabS8,
  lenovoTabP11,
];

/// 所有桌面尺寸列表
///
/// 包含筆電和桌面的常見螢幕尺寸。
const List<Size> allDesktops = [
  laptop13,
  laptop15,
  desktopHD,
  desktop2K,
  desktop4K,
];
