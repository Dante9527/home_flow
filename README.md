# HomeFlow - 智慧家居控制應用

> Flutter 智慧家居控制應用程式 - AioT 智能家居平台開發作品集

本專案展示 Flutter 3.35+ 開發智慧家居控制介面的完整實作，涵蓋 Riverpod 狀態管理、MQTT 即時通訊、HTTP API 串接、多螢幕自適應設計等企業級開發技術。

## 技術展示重點

| 技術領域 | 實作內容 |
|---------|---------|
| 狀態管理 | Riverpod 3.0 + Code Generation (@riverpod) |
| 即時通訊 | MQTT Client - 設備狀態推送、斷線重連 |
| API 串接 | Dio + 攔截器 (Token/Error/Logging) |
| 響應式設計 | 10.1" 平板 Master-Detail + 手機單欄佈局 |
| 自定義元件 | 骨架屏、設備控制卡片、響應式網格 |
| 本地儲存 | SQLite + Hive + SharedPreferences |
| 開發流程 | TDD 測試驅動開發、覆蓋率 > 85% |

## 螢幕截圖

### 手機版

<p align="center">
  <img src="doc/images/phone/Screenshot_1765901447.png" width="180" />
  <img src="doc/images/phone/Screenshot_1765901459.png" width="180" />
  <img src="doc/images/phone/Screenshot_1765901462.png" width="180" />
  <img src="doc/images/phone/Screenshot_1765901464.png" width="180" />
  <img src="doc/images/phone/Screenshot_1765901466.png" width="180" />
</p>

### 平板版

<p align="center">
  <img src="doc/images/tablet/Screenshot_1765901616.png" width="280" />
  <img src="doc/images/tablet/Screenshot_1765902001.png" width="280" />
  <img src="doc/images/tablet/Screenshot_1765902004.png" width="280" />
</p>
<p align="center">
  <img src="doc/images/tablet/Screenshot_1765902008.png" width="280" />
  <img src="doc/images/tablet/Screenshot_1765902015.png" width="280" />
  <img src="doc/images/tablet/Screenshot_1765902057.png" width="280" />
</p>

## 主要功能

- **設備控制** - 智慧燈光、溫控器、智慧插座、窗簾控制
- **MQTT 即時通訊** - 即時設備狀態更新，無需輪詢
- **自動化場景** - 時間觸發、感應器觸發、設備狀態觸發
- **資料分析** - 用電趨勢、設備使用統計、成本分析圖表
- **響應式設計** - 針對 10.1" 平板特別優化的 Master-Detail 佈局
- **骨架屏載入** - 優雅的載入狀態，提升使用者體驗

## 骨架屏載入體驗

<p align="center">
  <img src="doc/images/tablet/Screenshot_1765902057.png" width="600" />
</p>

- **漸進式載入** - 資料載入時顯示結構化佔位符，避免空白畫面
- **響應式骨架** - 根據螢幕尺寸自適應骨架佈局
- **平滑過渡** - 骨架屏到實際內容的流暢動畫轉場
- **Shimmer 效果** - 閃爍動畫提升視覺體驗

## 響應式設計

| 裝置類型 | 寬度範圍 | 佈局策略 |
|---------|---------|---------|
| 手機 | < 600px | 單欄 + BottomNavigation |
| 平板 | 600-1024px | 雙欄 + NavigationRail |
| 10.1" 平板 | 810px (橫向) | Master-Detail + 側邊導航 |
| 桌面 | > 1024px | 多欄 + 展開式導航 |

**實作技術**：
- `MediaQuery` - 獲取螢幕尺寸、方向、像素密度
- `LayoutBuilder` - 根據父層約束條件動態調整佈局
- 自定義斷點系統 - `config/responsive/breakpoints.dart`
- 10.1" 平板偵測 - 對角線計算判斷特定裝置

## API 整合

### HTTP API (Dio)

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   UI Layer  │ ──▶ │  Repository │ ──▶ │  ApiService │ ──▶ Backend
└─────────────┘     └─────────────┘     └─────────────┘
                                              │
                                    ┌─────────┴─────────┐
                                    │    Interceptors   │
                                    ├───────────────────┤
                                    │ • Token 自動注入  │
                                    │ • Error 統一處理  │
                                    │ • Request Logging │
                                    │ • Response 快取   │
                                    └───────────────────┘
```

- RESTful API 設計規範
- 統一錯誤處理與重試機制
- Token 自動刷新策略

### MQTT 即時通訊

```
┌──────────────┐     ┌─────────────┐     ┌─────────────┐
│ MQTT Broker  │ ──▶ │ MqttService │ ──▶ │  Repository │ ──▶ UI
└──────────────┘     └─────────────┘     └─────────────┘
       │                    │
       │              Stream<MqttMessage>
       │                    │
   ┌───┴────────────────────┴───┐
   │      訂閱主題               │
   ├────────────────────────────┤
   │ • devices/+/status         │
   │ • rooms/+/telemetry        │
   │ • events/automation        │
   └────────────────────────────┘
```

- 長連線維護與自動斷線重連
- QoS 等級配置 (At Most Once / At Least Once / Exactly Once)
- 即時設備狀態推送，無需輪詢

## 自定義元件開發

本專案展示 Flutter Widget Lifecycle 的深入理解與自定義元件能力：

| 元件類型 | 說明 |
|---------|------|
| **SkeletonLoader** | 骨架屏載入器，使用 AnimationController + ShaderMask |
| **AdaptiveScaffold** | 響應式 Scaffold，自動切換 NavigationRail / BottomNav |
| **DeviceControlCard** | 設備控制卡片，整合即時狀態更新 |
| **ResponsiveGridView** | 響應式網格，動態計算列數與間距 |

**Widget Lifecycle 應用**：
- `initState` - 初始化 AnimationController、訂閱 Stream
- `didChangeDependencies` - 響應 MediaQuery 變化
- `dispose` - 釋放 Controller、取消訂閱

## 技術棧

| 類別 | 技術 |
|------|------|
| 框架 | Flutter 3.35+ / Dart 3.6+ |
| 狀態管理 | Riverpod 3.0 (Code Generation) |
| 即時通訊 | MQTT Client |
| 資料模型 | Freezed + JSON Serializable |
| 路由 | go_router |
| 本地儲存 | Hive / SQLite / SharedPreferences |
| UI 設計 | Material 3 Dynamic Color |
| 網路請求 | Dio |

## 本地儲存策略

| 儲存方案 | 用途 | 資料類型 |
|---------|------|---------|
| **SQLite** | 離線資料持久化 | 設備、房間、場景、自動化、使用者 |
| **Hive** | 快取層 | 設備、房間、場景、自動化、使用者 |
| **SharedPreferences** | 輕量設定 | Token、主題模式、語言設定 |

### SQLite - 跨平台關聯式資料庫
- 使用 Key-Value JSON 格式儲存，方便擴展離線/同步策略
- 行動平台 (Android/iOS): `sqflite`
- 桌面平台 (Windows/Linux/macOS): `sqflite_common_ffi`

### Hive - NoSQL 快取層
- 作為持久化快取層，讀寫速度快
- 序列化 Domain Model 為 DTO JSON 後寫入 Box

### SharedPreferences - 輕量設定儲存
- 認證 Token (Access/Refresh Token、過期時間)
- 應用設定 (主題模式、語言偏好)

## 架構

採用 Flutter 官方推薦的分層架構，結合 TDD 開發流程：

```
┌─────────────────────────────────────┐
│           UI Layer                  │
│  (Widgets + ViewModels)             │
├─────────────────────────────────────┤
│         Domain Layer                │
│  (Models + Repository Interfaces)   │
│  純 Dart，零框架依賴                 │
├─────────────────────────────────────┤
│          Data Layer                 │
│  (Services + Repository Impls)      │
└─────────────────────────────────────┘
```

**核心原則**：
- Domain Layer 無外部依賴，保持業務邏輯的純淨與可測試性
- Provider 就近原則，@riverpod 與實作放在同一檔案
- 測試驅動開發 (TDD)：紅燈 → 綠燈 → 重構

## 開始使用

### 環境需求

- Flutter SDK: ^3.35.0
- Dart SDK: ^3.6.0

### 安裝

```bash
# 複製專案
git clone https://github.com/your-repo/home_flow.git
cd home_flow

# 安裝依賴
flutter pub get

# 執行程式碼生成
flutter pub run build_runner build --delete-conflicting-outputs
```

### 執行

```bash
# 開發模式
flutter run

# 指定設備
flutter run -d <device_id>

# 發布版本
flutter build apk --release
flutter build ios --release
```

## 測試

```bash
# 執行所有測試
flutter test

# 測試覆蓋率報告
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html

# 執行特定測試
flutter test test/domain
flutter test test/data
flutter test test/ui
```

**測試覆蓋目標**：
- 單元測試 (Domain/Data): > 85%
- Widget 測試: > 75%
- 整合測試: 核心流程 100%

## 專案結構

```
lib/
├── config/          # 全域配置 (主題、常數、響應式斷點)
├── routing/         # go_router 路由配置
├── domain/          # 領域層 (Models + Repository Interfaces)
├── data/            # 資料層 (Services + Repository Impls)
├── ui/              # UI 層 (Widgets + ViewModels)
└── utils/           # 工具函數
```

## 授權

MIT License
