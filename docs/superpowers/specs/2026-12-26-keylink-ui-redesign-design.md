# KeyLink UI 重新設計 — Touch Bar＋F1–F12 列＋Mac 淺色設計語言

日期：2026-12-26
狀態：待使用者核准
相關 mockup：`.superpowers/brainstorm/527914-1798283365/content/`（touchbar-states → v2 → v3 → frow-layout.html）

## 意圖與為什麼

使用者認為現有 UI「像拼裝車」（太醜），要求：

1. 鍵盤最頂端加一條 **Touch Bar**（MacBook 風格動態控制帶）
2. 新增一列 **F1–F12**（使用者確認：新增一列，不取代現有列）
3. 整體設計語言朝 **Mac 風格**（淺色、Apple 藍、一致圖標）

背景約束：KeyLink 透過 BLE HID（HOGP）單向送出按鍵——**目標裝置的情境（正在跑什麼 App、播放到哪）KeyLink 完全看不見**。因此 Touch Bar 的「動態」只能反映 KeyLink 自己的狀態。這點已向使用者說明，使用者仍選了動態控制帶方向（選項 A）。

## 目標

- Touch Bar 位於鍵盤區最頂端，狀態模型已核准（見下）
- F1–F12 列存在於所有 6 個佈局（共享网格，維持单一來源）
- 新主題 preset「macOS 風格」（淺色、Apple 藍 #0071e3）加入現有 preset 系統
- 圖標統一為線條圖標（Lucide 風格）
- 手機＋平板兩種板面都適用

## 非目標（本輪不做）

- **Wi-Fi/TCP transport**——使用者想要，但那是獨立大功能（目標端需要接收程式，動搖「零软件」賣點），另行 brainstorm。順序：本輪 UI 完成後排入。
- **媒體進度條**（Touch Bar 狀態 4）——使用者明示「等 wifi 加完再說」。BLE HID 單向，讀不到目標播放狀態；等 Wi-Fi 有真正文字/狀態通道後一起做。
- **Emoji／剪貼簿按鈕**——同進度條：任意 Unicode（emoji、CJK 直接文字）無法用位置型 HID 鍵碼送出；等 Wi-Fi transport 提供真正文字通道後再做。（見「開放問題」）
- 主畫面（home_screen）版面重構——本輪只做鍵盤區＋Touch Bar；主畫面沿用同一組 theme tokens，自動受益於新 preset，但版面不動。
- 目標端注入（iOS 沙盒限制，Wi-Fi 模式也救不了 iOS 目標）

## 已決事項（使用者決定）

| 決定 | 內容 | 怎麼決的 |
|---|---|---|
| Touch Bar 內容方向 | **A：MacBook 風格動態控制帶** | 使用者選（question tool） |
| 狀態模型 | 空閒／修飾鍵-active／未連接 三態＋動態段規則 | 使用者：「完美」 |
| 色調 | Mac 淺色：#f5f5f7 底、白鍵、Apple 藍 #0071e3 強調、Apple 紅警告 | 使用者：v3 後「可以」「Yes perfect」 |
| F 列 | 新增一列（不取代現有列） | 使用者先前確認「沒錯，就是A」 |
| 進度條 | 延到 Wi-Fi transport 完成後 | 使用者明示 |
| Wi-Fi transport | 要做，但獨立設計輪次，排在本輪之後 | 使用者答「1」 |

## 已決事項（我的判斷，使用者可修正）

| 決定 | 內容 | 理由 |
|---|---|---|
| ① 平板 F 列順序 | **方案乙**：Touch bar → 觸控板 → F 列（按鍵區第一列，數字鍵正上方）→ 按鍵 | 與真實鍵盤一致；觸控板維持在頂部＝延續現有平板版面記憶；按鍵區不被觸控板切斷 |
| ② 手機 F 列 | **方案甲**：常駐、像其他列一樣左右半分 | 觸控螢幕上沒有隱藏模式狀態，所見即所得；使用者要求的就是「一列」 |
| 圖標庫 | Lucide 風格線條圖標，Flutter 端用 `lucide_icons_flutter` | v3 mockup 已核准；套裝現成、風格統一、授權寬鬆 |
| 新外觀的實作方式 | 新增 `ThemePresets.macOsStyle()`（純數據），**不**硬編碼顏色 | 現有主題系統就是 data-driven；custom 編輯器自動相容 |
| Touch Bar 右側动态段（v1） | 只有「佈局切換」＋（未連接時）「重新連接」；emoji／剪貼簿延到 Wi-Fi | 見非目標；避免做不出來的按鈕 |

## 約束

- **BLE HID 單向**：動態段只反映 KeyLink 自身狀態（修飾鍵、連線、佈局）。
- **位置型鍵碼**：送的是 HID usage 位置（如美鍵 Q 位置），目標 IME 负责選字。F1–F12 = usage **0x3A–0x47**（標準 keyboard usage page 0x07 內）——需確認 `report_descriptor.dart`（162 bytes）是否已涵蓋；若無，`dart run tool/gen_native_descriptors.dart` 重新生成原生描述符，`test/native/native_sync_test.dart` 會擋。
- **共享网格不变量**：`builtin_layouts.dart` 的 `_build` 是 6 個佈局的单一來源；F 列加進去＝全部佈局多一列。`test/input/layout_engine_test.dart` 的列同一性測試要同步更新（這是刻意變更，不是迴歸）。
- **l10n 对称**：Touch Bar 新labels（重新連接、佈局切換提示等）要進 `app_strings.dart` 的 zh/en 雙映射，parity 測試會擋。
- Android HID 註冊是前景-only（COMPATIBILITY.md 已記）——Touch Bar 不改變這點。

## 方案與取捨（如何製作）

1. **Touch Bar 內容**：A 動態控制帶（使用者選）vs B 固定工具列 vs C 使用者自訂。A 的「動態」受限於單向 BLE（見約束），但結構上為 Wi-Fi 模式預留空間（進度條、emoji 将来填右側）。
2. **圖標**：Lucide 線條（選）vs Material Symbols vs Cupertino。Lucide 與 v3 mockup 一致、跨主題中性；Material Symbols 較 Android 味，Cupertino 與 iOS preset 綁死——用戶已看順眼 Lucide。
3. **F 列位置**：平板甲（貼 Touch Bar）vs 乙（按鍵區第一列）→ 乙；手機常駐 vs fn 切換 → 常駐。理由見「我的判斷」表。
4. **外觀實作**：新 preset（選）vs 全域硬編碼——preset 符合現有架構，custom 編輯器/主題切換零改動。

## 實作範圍（builder 的清單）

- `lib/core/hid/hid_usage.dart`：F1–F12 = 0x3A–0x47 常數（確認描述符涵蓋）
- `lib/input/layouts/builtin_layouts.dart`：`_build` 加 F 列（所有 6 佈局）；`test/input/layout_engine_test.dart` 更新
- `lib/core/settings/theme_presets.dart`：`macOsStyle()` preset（#f5f5f7 / #FFFFFF / #0071e3 / 圓角與間距照 v3 mockup）
- 新 widget：`lib/ui/keyboard/touch_bar.dart`（狀態驅動：空閒／修飾鍵／未連接；動態段＝佈局切換＋重新連接）
- `lib/ui/keyboard/keyboard_view.dart`：Touch Bar 接入兩種 mode（平板＝頂端橫條；手機＝頂端緊湊橫條）；F 列進共享网格後自動出現
- `lib/l10n/app_strings.dart`：新 labels（zh/en）
- 測試：touch bar widget 測試、佈局測試更新、theme preset 測試、native sync 測試（若描述符變）
- 驗收：`flutter analyze` 零問題、`flutter test` 全綠、`dart format` 乾淨

## 開放問題（只有一個）

**Emoji／剪貼簿按鈕的延後方式**：我的提案是「v1 Touch Bar 右側不放這兩個按鈕（因為位置型 HID 送不出任意 Unicode），等 Wi-Fi transport 有真正文字通道後一次做齊」。 alternatives：(a) emoji 按鈕改送「目標 OS 的 emoji 選擇器快捷鍵」（Windows: Win+.、macOS: Ctrl+Cmd+Space——但 KeyLink 不知道目標 OS，不可靠）；(b) 硬做一個 in-app picker 送位置鍵（送不出 emoji，只能送字母，意義不大）。**提案：照我的方式延後。** 使用者點頭即定案。

## 跟本輪無關但掛著的線

- **平板閃退**：模擬器（AOSP Android 13、2560×1600）重現不了——app 正常存活。需要使用者提供：平板型號＋Android 版本＋一次 `adb logcat`。
- **Wi-Fi transport 設計輪次**：本輪 UI 完成後進行（核心問題：目標端接收程式的形態與平台、協定、安全模型、與「零软件」賣點的關係）。
- README 16 語言：已完成並 push（commit 20cee08）。