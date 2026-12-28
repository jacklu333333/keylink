# KeyLink Roadmap（2026-12-26 起）

使用者 vision 記錄＋工作線順序。每條工作線啟動時各自走一輪完整 brainstorming（HTML mockup → 設計文檔 → 計畫 → SDD 實作），一次一條。

## 現行（進行中）

- **A. Touch Bar UI 重新設計**：本輪 SDD（分支 `keylink-touchbar-ui`，5 任務）→ 合并回 main → push。

## 已排程工作線（順序可與使用者調整）

### B. 頁面左右劃模式切換（控制端 UI）
- 左右滑動切換：**純鍵盤／純滑鼠（大觸控板）／混合（現行版面）**
- 待設計問題：手勢 vs 按鈕切換？頁面指示器？與現有 phone/tablet 模式的關係（tablet 現行=混合）？純滑鼠頁要不要保留少量鍵？
- 規模：中。純 Flutter UI，無新依賴。

### C. 電腦端支援（Windows／macOS／Linux；Linux 含 KDE／GNOME／XFCE）
- **方向待釐清**（設計輪第一問）：
  1. **KeyLink 控制端跑在電腦上**（Flutter desktop）？——注意平台不對稱：macOS 可當 BLE HID 外設（CBPeripheralManager）、Linux 靠 BlueZ 可做但要功夫、**Windows 無公開 BLE HID 外設 API**——這條在 Windows 走不通（除非改走 D）。
  2. **電腦端接收程式**（Wi-Fi transport 的 receiver：收手機按鍵→注入 OS 輸入）——這是「目標端零软件」賣點的擴張（目標端要装 receiver），但也是 D/E 的前置。Linux 輸入注入的 DE 差異：X11（XFCE 多）用 XTest/uinput 容易；**Wayland（GNOME/KDE 新預設）限制嚴**（要 libei/portal 或 ydotool daemon）——這就是使用者點名三 DE 的原因，設計輪要處理。
  3. 兩者都要。
- BLE HID 本身目標端是桌面時**已經能用**（桌面都吃藍牙鍵盤）——所以 C 的價值主要在 2/3 與 E。

### D. Wi-Fi transport（BLE 之外的連線）
- 前置於：C(2)、E（壓感/真文字）、emoji／剪貼簿／媒體進度條（已延後的三件事全靠它）。
- 待設計：協定（TCP/WebSocket/mDNS 發現）、receiver 形態（每 OS 一個？）、安全模型（LAN-only、配對 token、加密）、與 BLE 模式的切換 UI。
- 規模：大。獨立設計輪。

### E. 平板當第二螢幕／繪圖
- **語意待釐清**（設計輪第一問）：
  1. **繪圖板模式**（Wacom 式：平板表面=壓感筆輸入，看目標螢幕繪圖）——壓感要 D（真文字/事件通道）或 Pen HID（目標支援稀疏）；純觸控繪圖用現有滑鼠通道即可。
  2. **真·延伸螢幕**（平板顯示目標的延伸桌面）——需要目標端螢幕擷取＋編碼＋傳輸＋平板端顯示，工程量大（spacedesk/Duet 等級），依賴 D。
- 依赖 D 的決定；規模：E1 中～大、E2 特大。

### F. 開源＋自動化安全掃描（長期）
- 使用者目標：開源、社群新增功能。
- 自動化：CodeQL、dependency review、secret scanning、OSV/dependabot、CI 權限最小化；私仓→公仓转换前的機密清理（keystore/secrets 不在 repo 歷史裡——歷史已含私倉時期的 commits，公開前需審查）。
- 配套：CONTRIBUTING（已有）、security policy、issue/PR 模板、CLA？
- 時機：B–E 告一段落、功能穩定後。

## 狀態追蹤

- [ ] A 完成（合并＋push）
- [ ] B 設計輪
- [ ] C 方向釐清＋設計輪
- [ ] D 設計輪
- [ ] E 語意釐清＋設計輪
- [ ] F 開源準備