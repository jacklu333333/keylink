# KeyLink UI 重新設計 — Touch Bar＋macOS 主題＋圖標統一

日期：2026-12-26
狀態：待使用者核准
相關 mockup：`.superpowers/brainstorm/527914-1798283365/content/`（touchbar-states → v2 → v3 → frow-layout.html）

## 意圖與為什麼

使用者認為現有 UI「像拼裝車」（太醜），要求：Touch Bar（MacBook 風格動態控制帶）＋「新增 F1–F12 列」＋整體朝 Mac 風格。**重要事實修正（reviewer 查證＋本輪確認）**：F1–F12 列**早就存在**——`builtin_layouts.dart` 的 `_build` row 0 就是 `Esc + F1…F12`（`HidUsage.f1 + i`，自 commit 4575344），6 個佈局、手機平板都會渲染。所以本輪**不動网格**，真正的新工作是：Touch Bar、macOS 主題 preset、圖標統一、以及 Touch Bar 帶動的連線記憶。

背景約束：KeyLink 透過 BLE HID（HOGP）單向送出按鍵——目標端情境（跑什麼 App、播放到哪、Caps 狀態）**看不見**。Touch Bar 的「動態」只反映 KeyLink 自身狀態。使用者已知此事仍選動態控制帶方向。

## 目標

- Touch Bar 位於鍵盤區最頂端（手機＋平板），狀態模型如下
- 新主題 preset「macOS 風格」（#f5f5f7 底、白鍵、Apple 藍 #0071e3）加入現有 preset 系統（純數據）
- 圖標統一為 Lucide 線條圖標（`lucide_icons_flutter` 4.0.5，MIT）——含 home_screen 現有的少量 Material 圖標換成 Lucide
- F1–F12 列：**已存在，本輪零改動**（网格、佈局測試都不碰）

## 非目標（本輪不做）

- **Wi-Fi/TCP transport**——使用者想要，獨立設計輪次，排在本輪之後（順序已與使用者同意）
- **媒體進度條**（Touch Bar 狀態 4）——使用者明示「等 wifi 加完再說」；BLE 單向讀不到播放狀態，等 Wi-Fi 有真正狀態通道後做
- **Emoji／剪貼簿按鈕**——任意 Unicode（emoji、CJK 直接文字）無法用位置型 HID 鍵碼送出；等 Wi-Fi transport 提供文字通道後一次做齊（使用者未反对此提案）
- 主畫面版面重構——沿用同一組 tokens，自動受益於新 preset；版面不動
- iOS 目標端注入（沙盒限制，Wi-Fi 模式也救不了）

## Touch Bar 狀態模型（使用者已核准「完美」）

| 狀態 | 觸發 | 內容 |
|---|---|---|
| 空閒 | 已連線、無修飾鍵 | 平板：固定媒體段＋動態段；手機：只有動態段 |
| 修飾鍵-active | Shift 按住／Caps 開啟 | 左側浮出 ⇧／CAPS 徽章（手機也顯示——我的判斷，見下） |
| 未連接 | 連線中斷 | 固定段變灰不可按；動態段換成「重新連接」 |
| 播放中（進度條） | — | **延遲到 Wi-Fi transport**（使用者決定） |

## 已決事項（使用者決定）

| 決定 | 內容 |
|---|---|
| Touch Bar 內容方向 | MacBook 風格動態控制帶（question tool 選項 A） |
| 色調 | Mac 淺色：#f5f5f7 底、白鍵漸層、Apple 藍 #0071e3、Apple 紅警告（v3 mockup「可以」「Yes perfect」） |
| **Esc 位置** | **留在 grid**（row 0 = Esc+F1–F12 不動）；Touch Bar **不放 Esc**，從媒體段開始。⚠️ mockup 畫的是 Esc 在 Touch Bar——以本決為準，builder 別照 mockup |
| **CAPS 徽章** | **乐观本地切換**：徽章跟著 KeyLink 自己 Caps 鍵按壓計數（奇偶）。已知副作用：目標端用實體鍵盤切 Caps、或目標開機即 Caps 時會失準——使用者接受 |
| **手機 Touch Bar** | **精簡版**：只有動態段（修飾鍵徽章、佈局切換、未連接時重新連接）。媒體鍵平板才有 |
| 進度條 | 延到 Wi-Fi transport 完成後 |
| Wi-Fi transport | 要做，獨立設計輪次，排本輪之後 |
| Emoji／剪貼簿 | 延到 Wi-Fi（我的提案，使用者未反對） |

## 已決事項（我的判斷，核准時可修正）

| 決定 | 內容 | 理由 |
|---|---|---|
| ① 平板 F 列順序 | 方案乙：Touch bar → 觸控板 → F 列（數字鍵正上方）→ 按鍵 | 與真實鍵盤一致；觸控板維持頂部＝延續現有版面記憶。**注意：网格本輪零改動，此项實際是「現狀維持」** |
| ② 手機 F 列 | 方案甲：常駐、左右半分 | 所見即所得，無隱藏模式。**同樣＝現狀維持** |
| 平板固定段按鍵組 | [⏮][⏯][⏭] [vol−][vol+] [bright−][bright+]＝**7 鍵成對**（無 Esc） | 單一 volume/brightness 鍵語義不明（mute？向上？），成對按鍵與真實鍵盤一致、語義明確。v3 mockup 是 5 鍵（單音量單亮度）——此為偏離，核准時可改回 |
| 手機動態段含修飾鍵徽章 | 手機 Touch Bar 顯示 ⇧／CAPS（僅 active 時浮出） | 狀態回饋跨板面一致；徽章很小，不違反「精簡」 |
| 重新連接按鈕semantics | Android：持久化最後裝置 id（新 settings key）→ connect(lastAddress)；iOS：外設無法主動連→重新公告（makeDiscoverable）；無記憶時隱藏按鈕（Android） | reviewer 提的預設，採納。涉及 settings schema 新增（Android） |
| 圖標庫 | Lucide 線條（lucide_icons_flutter 4.0.5） | v3 已核准；套裝現成、風格統一、MIT |
| home_screen 圖標 | 少量 Material 圖標（smartphone/tablet/bluetooth）一併換 Lucide | 「圖標統一」目標范围内，小改动 |
| 狀態管線 | 修飾鍵狀態從 `_KeyboardViewState` 私有狀態提出（小型 notifier）；ConnState 4 值映射三態（connecting/error 摺疊） | 實作細節，builder 可調整 |

## 約束與事實（reviewer 查證，省得 builder 重做）

- **描述符已涵蓋 F 鍵**：`report_descriptor.dart` 的 keycode 欄位是 usage **range 0x00–0xFF**，F1–F12（0x3A–**0x45**）直接可用。**不用改描述符、不用跑 gen_native_descriptors.dart、native_sync_test 不受影響**。（本文件先前寫 0x3A–0x47 是錯的：0x46/0x47 是 PrintScreen/ScrollLock）
- **hid_usage.dart 已有 f1 常數**（row 0 用 `HidUsage.f1 + i`）——不用新增
- **列同一性測試不用改**：`layout_engine_test.dart` 是佈局互相比（6 個佈局共享 `_build`），不是固定列數斷言；本輪网格零改動，更不用碰
- **背景樣板 tokens 是啞的**：`backgroundStyle`/`gradientEnd` 目前没有任何 renderer（Scaffold 只用 `tokens.background`）——macOS preset 的 backgroundStyle 選什麼不影響視覺
- **consumer report 路徑已存在但零呼叫**：`sendConsumer`/`ConsumerReportEncoder`/描述符 consumer usages 都在，唯 `lib/ui` 无人用——媒體按鍵要接這條線（含按壓→放開语义、l10n labels、widget 測試）
- **Android 原生不轉送 output report**（LED/状态）——所以 CAPS 只能乐观本地（已決）；iOS `HidPlugin.swift` 有發 ledReports 但 Dart 無消費者（本輪不接，留給進度條/Wi-Fi 輪）
- l10n 对称：Touch Bar 新 labels 進 `app_strings.dart` zh/en 雙映射，parity 測試會擋
- Android HID 註冊前景-only（COMPATIBILITY.md）——Touch Bar 不改變

## 實作範圍（builder 清單）

- `lib/core/settings/theme_presets.dart`：`macOsStyle()` preset（#f5f5f7／#FFFFFF／#0071e3；圓角間距照 v3）＋registration
- 新 widget `lib/ui/keyboard/touch_bar.dart`：狀態驅動（空閒／修飾鍵／未連接）；平板＝媒體段（7 鍵成對）＋動態段；手機＝只有動態段；未連接時固定段變灰＋重新連接
- `lib/ui/keyboard/keyboard_view.dart`：Touch Bar 接入兩種 mode（頂端橫條）
- 修飾鍵狀態提出（notifier）＋CAPS 乐观計數
- 媒體按鍵接 consumer report（sendConsumer 路徑）；按壓语义、l10n、widget 測試
- `lib/core/settings/settings_repository.dart`：Android 最後裝置 id 持久化（重新連接用）
- home_screen Material 圖標 → Lucide
- `lib/l10n/app_strings.dart`：新 labels（zh/en）
- 測試：touch_bar widget 測試、preset 測試、consumer 編碼測試（如無）；layout/native-sync 測試**不用改**
- 驗收：`flutter analyze` 零問題、`flutter test` 全綠、`dart format` 乾淨

## 開放問題

無——全部定案（本輪）。Emoji／剪貼簿延後提案若否決，只影響 Touch Bar 動態段槽位。

## 掛著的其他線（不屬本輪）

- **平板閃退**：模擬器（AOSP Android 13、2560×1600）重現不了——app 正常存活。待使用者提供：平板型號＋Android 版本＋`adb logcat`
- **Wi-Fi transport 設計輪次**：本輪完成後進行（目標端接收程式形態、協定、安全、與「零软件」賣點）
- README 16 語言：完成（commit 20cee08）