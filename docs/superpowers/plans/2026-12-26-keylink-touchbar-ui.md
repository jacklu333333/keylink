# KeyLink Touch Bar＋macOS 主題 實作計畫

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在鍵盤區最頂端加一条 MacBook 風格動態 Touch Bar（狀態驅動、媒體鍵、佈局切換、重新連接），新增 macOS 淺色主題 preset，圖標統一為 Lucide 線條圖標。

**Architecture:** Touch Bar 是新 widget（`lib/ui/keyboard/touch_bar.dart`），由 HomeScreen 組裝並經 `KeyboardView` 的新 `touchBar` 參數置頂（沿.trackpad 模式）。修飾鍵/Caps 狀態提出成 `KeyboardModifierState`（ChangeNotifier），KeyboardView 餵、TouchBar 聽。媒體鍵走既有的 `ConsumerReportEncoder`→`HidTransport.sendConsumer`（已存在、零呼叫，本輪接通）。网格、描述符、原生碼零改動。

**Tech Stack:** Flutter 3.50.4、material_ui 1.14.0（唯一 material 來源）、lucide_icons_flutter ^4.0.5（新dependency，MIT）、shared_preferences、flutter_test。

**Spec:** `docs/superpowers/specs/2026-12-26-keylink-ui-redesign-design.md`

## Global Constraints

- `flutter analyze` 零問題、`flutter test` 全綠、`dart format` 乾淨（CI 強制；本機 `export PATH=/tmp/opencode/flutter/bin:$PATH`）
- 只 import `package:material_ui/material_ui.dart`（`flutter/material` 已棄用→ambiguous imports）；lucide 獨立 import 不衝突
- 所有新字串進 `lib/l10n/app_strings.dart` 的 `_zh` 與 `_en` 雙映射（`test/l10n/strings_parity_test.dart` 會擋）
- **零改動**：`report_descriptor.dart`、原生 Kotlin/Swift、`builtin_layouts.dart` 网格、`hid_usage.dart` 既有常數（F1–F12 已存在：f1=0x3A…f12=0x45）
- Flutter 3.50.4 quirk：`find.byValueKey` 已移除→用 `find.byKey(ValueKey(...))`；widget 按鍵一律掛 `ValueKey<String>` 供測試
- 每个 task 結束就 commit（訊息格式沿 `.git log`：`feat:`/`test:`/`chore:`）

## Review Focus

1. **手機窄銀幕＋Touch Bar → RenderFlex overflow**：Touch bar 鍵多、手機銀幕窄。→ Task 3 測試（phone mode 窄框 pump 无 exception）＋Task 5 模擬器截圖。
2. **手指拖離按鍵 → consumer bit 卡住/修飾鍵徽章卡住**：KeyWidget 靠 `onTapCancel`→pressUp；TouchBar 媒體鍵必须同一語義。→ Task 3 測試（startGesture→moveBy→up，斷言 [true,false]）。
3. **舊設定無 last_device_id（Android）→ 重新連接按鈕隐藏不崩潰**：→ Task 4 測試。
4. **快速連點播放/暫停 → press/release 順序正確、無卡住 bit**：→ Task 4 測試（N 次點→2N 筆 consumer、末筆為 release）。
5. **Caps 乐观徽章奇偶**：按 2 次→徽章滅。→ Task 2 測試。
6. （自動覆蓋）新 preset 進 `ThemePresets.all()`→theme_test round-trip 迴圈、parity 測試自動涵蓋。

## File Structure

| 檔案 | 動作 | 責任 |
|---|---|---|
| `pubspec.yaml` / `pubspec.lock` | 修改 | 加 `lucide_icons_flutter: ^4.0.5` |
| `lib/main.dart` | 修改 | `LucideIcons.forceCompileTimeTreeShaking()`（package README 要求） |
| `lib/core/settings/theme_presets.dart` | 修改 | `macOsStyle()` preset＋`all()` 註冊 `'macOs'` |
| `lib/l10n/app_strings.dart` | 修改 | `theme.preset.macOs`、`touchbar.reconnect`（zh+en） |
| `lib/ui/keyboard/keyboard_modifier_state.dart` | **新建** | ChangeNotifier：heldModifiers＋capsOn（乐观） |
| `lib/ui/keyboard/keyboard_view.dart` | 修改 | `touchBar`/`modifierState` 參數；_handleCap 餵狀態；置頂渲染 |
| `lib/core/hid/hid_usage.dart` | 修改 | `consumerBrightnessInc=0x6F`、`consumerBrightnessDec=0x70` |
| `lib/core/hid/consumer_report.dart` | 修改 | switch 改用新常數（值不變） |
| `lib/ui/keyboard/touch_bar.dart` | **新建** | Touch Bar widget（狀態驅動） |
| `lib/core/settings/settings_repository.dart` | 修改 | `lastDeviceId` get/set（抽象＋Prefs＋InMemory＋clear） |
| `lib/transport/fake_transport.dart` | 修改 | 測試鉤子：`connects` 記錄、`emitState()` |
| `lib/ui/home/home_screen.dart` | 修改 | 組裝 TouchBar、回調 Wiring、lastDeviceId 保存、Lucide 圖標 |
| `test/ui/keyboard_modifier_state_test.dart` | **新建** | 狀態單元測試 |
| `test/ui/keyboard_test.dart` | 修改 | Caps 切換測試 |
| `test/ui/touch_bar_test.dart` | **新建** | Touch Bar widget 測試 |
| `test/ui/home_touchbar_test.dart` | **新建** | HomeScreen 整合測試 |
| `test/core/settings_test.dart` | 修改 | lastDeviceId round-trip |

---

### Task 1: 依賴＋macOS preset＋字串

**Files:**
- Modify: `pubspec.yaml`、`pubspec.lock`（`flutter pub get` 產生）
- Modify: `lib/core/settings/theme_presets.dart`
- Modify: `lib/l10n/app_strings.dart`
- Modify: `lib/main.dart`
- Test: `test/core/theme_test.dart`（新增一組）、`test/l10n/strings_parity_test.dart`（自動涵蓋）

**Interfaces:**
- Produces: `ThemePresets.macOsStyle() → ThemeTokens`（name `'macOS'`）；`ThemePresets.all()` 多 key `'macOs'`；字串 key `theme.preset.macOs`、`touchbar.reconnect`（Task 3/4 使用）

- [ ] **Step 1: 寫失敗測試**（`test/core/theme_test.dart` 新增 group）

```dart
group('macOS preset (Task 1)', () {
  test('macOsStyle has Apple-light values and is registered', () {
    final mac = ThemePresets.macOsStyle();
    expect(mac.name, 'macOS');
    expect(mac.background.toARGB32(), 0xFFF5F5F7);
    expect(mac.keyBackground.toARGB32(), 0xFFFFFFFF);
    expect(mac.accent.toARGB32(), 0xFF0071E3);
    expect(mac.text.toARGB32(), 0xFF1D1D1F);
    expect(ThemePresets.all().containsKey('macOs'), isTrue);
  });
});
```

- [ ] **Step 2: 跑測試確認失敗**

Run: `flutter test test/core/theme_test.dart`
Expected: FAIL（`macOsStyle` 未定義→編譯錯誤）

- [ ] **Step 3: 實作**

1. `pubspec.yaml` dependencies 加 `lucide_icons_flutter: ^4.0.5`，跑 `flutter pub get`（更新 lock；lock 要 commit——見 review M-6 註解）
2. `theme_presets.dart`：照 `iosStyle()` 的形態加 `macOsStyle()`，值：name `'macOS'`、background `0xFFF5F5F7`、keyBackground `0xFFFFFFFF`、keyPressed `0xFFE3E3E8`、accent `0xFF0071E3`、text `0xFF1D1D1F`、keyRadius `11`、keySpacing `7`、backgroundStyle `solid`、gradientEnd `0xFFEBEBF0`、animMs `80`、pressScale `0.95`；`all()` 加 `'macOs': macOsStyle()`
3. `app_strings.dart`：`_zh` 加 `'theme.preset.macOs': 'macOS 風格'`、`'touchbar.reconnect': '重新連接'`；`_en` 加 `'theme.preset.macOs': 'macOS style'`、`'touchbar.reconnect': 'Reconnect'`（先看既有 `theme.preset.ios` 的寫法保持一致）
4. `main.dart`：import lucide，`main()` 最前面加 `LucideIcons.forceCompileTimeTreeShaking();`

- [ ] **Step 4: 跑測試確認通過**

Run: `flutter test test/core/theme_test.dart test/l10n/strings_parity_test.dart && flutter analyze`
Expected: PASS、analyze 零問題

- [ ] **Step 5: Commit**

```bash
git add pubspec.yaml pubspec.lock lib/core/settings/theme_presets.dart lib/l10n/app_strings.dart lib/main.dart test/core/theme_test.dart
git commit -m "feat: macOS theme preset + lucide dependency + touchbar strings"
```

---

### Task 2: KeyboardModifierState＋KeyboardView 接入

**Files:**
- Create: `lib/ui/keyboard/keyboard_modifier_state.dart`
- Modify: `lib/ui/keyboard/keyboard_view.dart`
- Create: `test/ui/keyboard_modifier_state_test.dart`
- Modify: `test/ui/keyboard_test.dart`

**Interfaces:**
- Produces: `KeyboardModifierState extends ChangeNotifier`，API：`Set<int> get heldModifiers`（不可修改檢視）、`bool get capsOn`、`void modifierDown(int usage)`、`void modifierUp(int usage)`、`void toggleCaps()`。`KeyboardView` 新可選參數 `KeyboardModifierState? modifierState`（null→內部自建並自行 dispose）
- Consumes: Task 1 無涉；Task 3 的 TouchBar 會聽這個 state

- [ ] **Step 1: 寫失敗測試**（`test/ui/keyboard_modifier_state_test.dart`）

```dart
test('modifierDown adds once; duplicate notifies zero extra times', () {
  final s = KeyboardModifierState();
  var n = 0;
  s.addListener(() => n++);
  s.modifierDown(HidUsage.leftShift);
  s.modifierDown(HidUsage.leftShift);
  expect(s.heldModifiers, contains(HidUsage.leftShift));
  expect(n, 1);
});
test('modifierUp removes and notifies', () { ... expect(s.heldModifiers, isEmpty); expect(n, 2); });
test('toggleCaps flips parity', () { s.toggleCaps(); expect(s.capsOn, isTrue); s.toggleCaps(); expect(s.capsOn, isFalse); });
test('heldModifiers is unmodifiable', () { expect(() => s.heldModifiers.add(1), throwsUnsupportedError); });
```

（`test/ui/keyboard_test.dart` 新增：）

```dart
testWidgets('Caps key toggles the shared modifier state', (tester) async {
  final modifiers = KeyboardModifierState();
  await tester.pumpWidget(_host(KeyboardView(
    layout: BuiltinLayouts.qwertyEn(), tokens: ThemePresets.iosStyle(),
    haptics: haptics, transport: FakeTransport(), mode: KeyboardMode.tablet,
    modifierState: modifiers,
  )));
  await tester.tap(find.byKey(const ValueKey<String>('capsLock')));
  await tester.pump();
  expect(modifiers.capsOn, isTrue);
  await tester.tap(find.byKey(const ValueKey<String>('capsLock')));
  await tester.pump();
  expect(modifiers.capsOn, isFalse);
});
```

- [ ] **Step 2: 跑測試確認失敗**

Run: `flutter test test/ui/keyboard_modifier_state_test.dart test/ui/keyboard_test.dart`
Expected: FAIL（class 不存在）

- [ ] **Step 3: 實作**

1. 新建 `keyboard_modifier_state.dart`：`ChangeNotifier`；`modifierDown`：`if (_held.add(usage)) notifyListeners()`；`modifierUp`：`if (_held.remove(usage)) notifyListeners()`；`toggleCaps`：flip＋notify；`heldModifiers` 回傳 `Set.unmodifiable(_held)`
2. `keyboard_view.dart`：加參數 `this.modifierState`；State 內 `late KeyboardModifierState _modifiers`＝widget.modifierState ?? 自建（記下 `_ownsModifiers` 供 dispose）；`_handleCap` 改餵 `_modifiers`（修飾鍵 down/up→modifierDown/Up；`cap.hidUsage == HidUsage.capsLock && down`→toggleCaps()）；`active:` 改查 `_modifiers.heldModifiers`；`dispose` 先送空報告（既有）再 dispose 自建 instance

- [ ] **Step 4: 跑測試確認通過**（含既有 keyboard_test 全過）

Run: `flutter test test/ui/ && flutter analyze`
Expected: PASS、零問題

- [ ] **Step 5: Commit**

```bash
git add lib/ui/keyboard/keyboard_modifier_state.dart lib/ui/keyboard/keyboard_view.dart test/ui/keyboard_modifier_state_test.dart test/ui/keyboard_test.dart
git commit -m "feat: KeyboardModifierState (held modifiers + optimistic caps)"
```

---

### Task 3: TouchBar widget

**Files:**
- Create: `lib/ui/keyboard/touch_bar.dart`
- Modify: `lib/core/hid/hid_usage.dart`（brightness 常數）
- Modify: `lib/core/hid/consumer_report.dart`（switch 改用常數，值不變）
- Create: `test/ui/touch_bar_test.dart`

**Interfaces:**
- Consumes: Task 2 `KeyboardModifierState`；Task 1 字串/preset；`HidUsage.consumerScanPrevious(0xB6)/consumerScanNext(0xB5)/consumerPlayPause(0xCD)/consumerVolumeDown(0xEA)/consumerVolumeUp(0xE9)`＋新 `consumerBrightnessDec(0x70)/consumerBrightnessInc(0x6F)`；`ConsumerReportEncoder`
- Produces: `TouchBar` widget：

```dart
class TouchBar extends StatefulWidget {
  const TouchBar({
    super.key,
    required this.tokens,        // ThemeTokens
    required this.mode,          // KeyboardMode (phone=精簡, tablet=完整)
    required this.connState,     // ConnState
    required this.canReconnect,  // bool：Android 有記憶才 true；iOS 恒 true
    required this.modifierState, // KeyboardModifierState
    required this.haptics,       // HapticsCoordinator
    required this.layoutLabel,   // String：目前佈局名（已在譯過的字串）
    required this.reconnectLabel, // String：重新連接按鈕文字（已譯過的字串）
    required this.onCycleLayout, // VoidCallback
    required this.onReconnect,   // VoidCallback
    required this.onConsumer,    // void Function(int usage, bool down)
  });
}
```

- 按鍵 ValueKey：`touchbar.shift`、`touchbar.caps`、`touchbar.prev`、`touchbar.playPause`、`touchbar.next`、`touchbar.volDown`、`touchbar.volUp`、`touchbar.brightDown`、`touchbar.brightUp`、`touchbar.layout`、`touchbar.reconnect`

- [ ] **Step 1: 寫失敗測試**（`test/ui/touch_bar_test.dart`）

```dart
Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

TouchBar _bar({KeyboardMode mode = KeyboardMode.tablet, ConnState conn = ConnState.connected,
    bool canReconnect = false, required KeyboardModifierState mods,
    void Function(int, bool)? onConsumer}) => TouchBar(
  tokens: ThemePresets.iosStyle(), mode: mode, connState: conn, canReconnect: canReconnect,
  modifierState: mods, haptics: const HapticsCoordinator(enabled: false),
  layoutLabel: '注音', reconnectLabel: 'Reconnect', onCycleLayout: () {}, onReconnect: () {},
  onConsumer: onConsumer ?? (_, __) {},
);

testWidgets('tablet shows media keys; phone mode does not', (tester) async {
  await tester.pumpWidget(_host(SizedBox(width: 800, child: _bar(mods: KeyboardModifierState()))));
  expect(find.byKey(const ValueKey<String>('touchbar.playPause')), findsOneWidget);
  await tester.pumpWidget(_host(SizedBox(width: 360, child: _bar(mode: KeyboardMode.phone, mods: KeyboardModifierState()))));
  expect(find.byKey(const ValueKey<String>('touchbar.playPause')), findsNothing);
  expect(tester.takeException(), isNull); // Review Focus #1：窄銀幕不溢出
});

testWidgets('drag-off a media key fires down then up (cancel)', (tester) async {
  final calls = <(int, bool)>[];
  await tester.pumpWidget(_host(SizedBox(width: 800, child:
      _bar(mods: KeyboardModifierState(), onConsumer: (u, d) => calls.add((u, d))))));
  final g = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey<String>('touchbar.playPause'))));
  await g.moveBy(const Offset(300, 0));
  await g.up();
  expect(calls, <(int, bool)>[(HidUsage.consumerPlayPause, true), (HidUsage.consumerPlayPause, false)]);
});

testWidgets('modifier badges appear from state', (tester) async {
  final mods = KeyboardModifierState();
  await tester.pumpWidget(_host(SizedBox(width: 800, child: _bar(mods: mods))));
  expect(find.byKey(const ValueKey<String>('touchbar.shift')), findsNothing);
  mods.modifierDown(HidUsage.leftShift);
  await tester.pump();
  expect(find.byKey(const ValueKey<String>('touchbar.shift')), findsOneWidget);
  mods.modifierUp(HidUsage.leftShift);
  await tester.pump();
  expect(find.byKey(const ValueKey<String>('touchbar.shift')), findsNothing);
});

testWidgets('disconnected: media disabled, reconnect per canReconnect', (tester) async {
  await tester.pumpWidget(_host(SizedBox(width: 800, child: _bar(conn: ConnState.disconnected, canReconnect: false, mods: KeyboardModifierState()))));
  expect(find.byKey(const ValueKey<String>('touchbar.reconnect')), findsNothing);
  // 媒體鍵存在但禁用（點擊不產生回調）
  await tester.tap(find.byKey(const ValueKey<String>('touchbar.playPause')));
  await tester.pump(); // 無 exception、無回调（由呼叫計數斷言）
  await tester.pumpWidget(_host(SizedBox(width: 800, child: _bar(conn: ConnState.disconnected, canReconnect: true, mods: KeyboardModifierState()))));
  expect(find.byKey(const ValueKey<String>('touchbar.reconnect')), findsOneWidget);
});
```

（另加：tap layout 鍵→onCycleLayout 計數＋1；tap reconnect→onReconnect 計數＋1；play/pause 圖標隨按壓切換（`_playing` 本地乐观，同 caps 語義）。）

- [ ] **Step 2: 跑測試確認失敗**

Run: `flutter test test/ui/touch_bar_test.dart`
Expected: FAIL（TouchBar 不存在）

- [ ] **Step 3: 實作**

1. `hid_usage.dart` 加 `consumerBrightnessDec = 0x70`、`consumerBrightnessInc = 0x6F`；`consumer_report.dart` switch 的 `case 0x6F/0x70` 改用常數（行為不變，`test/hid/` 既有測試會驗證）
2. 新建 `touch_bar.dart`：StatefulWidget；`initState` 聽 `modifierState`（dispose 移除）；內部 `_TouchKey` 按鍵（鏡像 KeyWidget 手勢：onTapDown→down、onTapUp/onTapCancel→up；`ValueKey` 掛在關鍵上；樣式用 tokens.keyBackground/keyPressed/keyRadius/keySpacing/text＋`LucideIcons` 圖標：skipBack、play/pause（`_playing` 切換）、skipForward、volume1、volume2、sunDim、sun、globe、bluetooth）；條 container：`connState != connected` 時媒體鍵 opacity .38 且不回调；layout 鍵恒可按；reconnect 鍵僅 `connState == disconnected && canReconnect`；phone mode 只渲染動態段（徽章＋layout＋reconnect），tablet 渲染完整段；整條不換行、鍵用 `Expanded`/固定小寬度＋`SingleChildScrollView(horizontal: true)` 防溢出（Review Focus #1）
3. 播放/暫停圖標：`_playing` 本地 bool，每次 playPause down 翻轉（乐观，同 caps——spec 已記副作用）

- [ ] **Step 4: 跑測試確認通過**

Run: `flutter test test/ui/touch_bar_test.dart test/hid/ && flutter analyze`
Expected: PASS、零問題

- [ ] **Step 5: Commit**

```bash
git add lib/ui/keyboard/touch_bar.dart lib/core/hid/hid_usage.dart lib/core/hid/consumer_report.dart test/ui/touch_bar_test.dart
git commit -m "feat: TouchBar widget (state-driven strip, consumer media keys)"
```

---

### Task 4: HomeScreen 組裝＋lastDeviceId＋圖標統一

**Files:**
- Modify: `lib/core/settings/settings_repository.dart`
- Modify: `lib/transport/fake_transport.dart`
- Modify: `lib/ui/keyboard/keyboard_view.dart`（touchBar 參數＋置頂渲染——preflight 缺口補入，見 ledger Ruling #4）
- Modify: `lib/ui/home/home_screen.dart`
- Modify: `test/core/settings_test.dart`
- Create: `test/ui/home_touchbar_test.dart`

**Interfaces:**
- Consumes: Task 2 `KeyboardModifierState`、Task 3 `TouchBar`、`ConsumerReportEncoder.encodePress/encodeRelease`
- Produces: `SettingsRepository.lastDeviceId: String?`＋`setLastDeviceId(String?)`（抽象＋Prefs `_kLastDeviceId='last_device_id'`＋InMemory＋`clear()` 一併清）；FakeTransport 測試鉤子 `final List<String> connects`（connect() 記錄）、`void emitState(ConnState s)`

- [ ] **Step 1: 寫失敗測試**

`test/core/settings_test.dart` 新增：

```dart
test('lastDeviceId round-trips and clear() wipes it', () async {
  final prefs = await SharedPreferences.getInstance();
  final repo = PrefsSettingsRepository(prefs);
  expect(repo.lastDeviceId, isNull);
  await repo.setLastDeviceId('AA:BB:CC:DD:EE:FF');
  expect(repo.lastDeviceId, 'AA:BB:CC:DD:EE:FF');
  await repo.clear();
  expect(repo.lastDeviceId, isNull);
});
```

`test/ui/home_touchbar_test.dart`（新檔）：

```dart
testWidgets('touch bar present on home; play/pause sends press then release', (tester) async {
  final transport = FakeTransport(probeResult: CapabilityStatus.supported);
  await tester.pumpWidget(KeyLinkApp(transport: transport));
  await tester.pumpAndSettle();
  expect(find.byKey(const ValueKey<String>('touchbar.layout')), findsOneWidget);
  await tester.tap(find.byKey(const ValueKey<String>('touchbar.playPause')));
  await tester.pump();
  final consumer = transport.sent.where((e) => e.$1 == 'consumer').map((e) => e.$2).toList();
  expect(consumer, <Uint8List>[
    Uint8List.fromList(<int>[1 << 2]), // play/pause bit
    Uint8List.fromList(<int>[0]),      // release
  ]);
});

testWidgets('rapid taps keep press/release parity (Review Focus #4)', (tester) async {
  ... tap playPause 3 times → consumer records == [press, release, press, release, press, release]
});

testWidgets('paired host connect persists lastDeviceId (android default)', (tester) async {
  final transport = FakeTransport(probeResult: CapabilityStatus.supported);
  transport.bondedHosts = <PairedHost>[const PairedHost(address: 'AA:BB:CC', name: 'MyTV')];
  final settings = InMemorySettingsRepository();
  await tester.pumpWidget(KeyLinkApp(transport: transport, settings: settings));
  await tester.pumpAndSettle();
  await tester.tap(find.text('MyTV'));
  await tester.pumpAndSettle();
  expect(settings.lastDeviceId, 'AA:BB:CC');
  expect(transport.connects, <String>['AA:BB:CC']);
});

testWidgets('reconnect button: hidden on android w/o memory, shown w/ memory; iOS always', (tester) async {
  // android（測試預設平台）：初始 disconnected、無記憶 → 隐藏（Review Focus #3）
  ... expect(find.byKey(const ValueKey<String>('touchbar.reconnect')), findsNothing);
  // 有記憶＋disconnected → 顯示；tap → transport.connect(lastDeviceId)
  // iOS：debugDefaultTargetPlatformOverride = TargetPlatform.iOS → 無記憶也顯示；tap → makeDiscoverable（transport.discoverable == true）
});
```

- [ ] **Step 2: 跑測試確認失敗**

Run: `flutter test test/core/settings_test.dart test/ui/home_touchbar_test.dart`
Expected: FAIL（`lastDeviceId` 未定義等）

- [ ] **Step 3: 實作**

1. `settings_repository.dart`：抽象加 `String? get lastDeviceId;`＋`Future<void> setLastDeviceId(String? id);`；Prefs：`_kLastDeviceId='last_device_id'`、getter `getString(...)??null`、setter、`clear()` 一併移除；InMemory：`_data['last_device_id']`、clear 同步
2. `fake_transport.dart`：`final List<String> connects = [];`（connect() 記錄 address）；`void emitState(ConnState s) => _states.add(s);`
3. `home_screen.dart`：
   - `late final KeyboardModifierState _modifiers`（createState 建、dispose 清）
   - build：組 `TouchBar(tokens: tokens, mode: mode, connState: widget.connState, canReconnect: <see below>, modifierState: _modifiers, haptics: haptics, layoutLabel: strings.t('layout.${_validLayoutId()}'), reconnectLabel: strings.t('touchbar.reconnect'), onCycleLayout: _cycleLayout, onReconnect: _reconnect, onConsumer: _onConsumer)`，傳給 `KeyboardView(touchBar: ..., modifierState: _modifiers)`
   - `canReconnect`：`defaultTargetPlatform == TargetPlatform.android ? (widget.settings.lastDeviceId?.isNotEmpty ?? false) : true`
   - `_onConsumer(int usage, bool down)`：`_guard(widget.transport.sendConsumer(down ? ConsumerReportEncoder.encodePress(usage) : ConsumerReportEncoder.encodeRelease()))`
   - `_cycleLayout()`：`BuiltinLayouts.all().keys` 循環到下一個→`_selectLayout(next)`
   - `_reconnect()`：android 有記憶→`connect(lastDeviceId!)`，否則/ iOS→`makeDiscoverable()`（都過 `_guard`）
   - paired host chip onPressed：先 `unawaited(widget.settings.setLastDeviceId(host.address))` 再 connect
   - 圖標：`Icons.smartphone`→`LucideIcons.smartphone`、`Icons.tablet`→`LucideIcons.tablet`、`Icons.bluetooth`→`LucideIcons.bluetooth`（import lucide）
   - `lib/ui/keyboard/keyboard_view.dart`：加參數 `this.touchBar`（Widget?）；build 把現有內容包進 Column、touchBar 置頂（phone/tablet 同位置）——preflight 缺口修正（File Structure 表原列在 T2，但 T2 步驟未含此變更）

- [ ] **Step 4: 跑測試確認通過**

Run: `flutter test && flutter analyze`
Expected: 全綠（含 boot/smoke/parity）、零問題

- [ ] **Step 5: Commit**

```bash
git add lib/core/settings/settings_repository.dart lib/transport/fake_transport.dart lib/ui/home/home_screen.dart test/core/settings_test.dart test/ui/home_touchbar_test.dart
git commit -m "feat: wire TouchBar into home screen; last-device memory; lucide icons"
```

---

### Task 5: 總驗證＋模擬器視覺檢查

**Files:**
- 可能修正前四个 task 的漏網（格式/微調）
- 無新檔案（截圖存 `.superpowers/`，不 commit）

**Interfaces:** 無（驗收 task）

- [ ] **Step 1: 全量驗證**

Run: `flutter analyze && flutter test && dart format lib test tool --output=none --set-exit-if-changed`（或 `dart format lib test tool` 後 `git diff --stat` 確認無非預期變更）
Expected: 零問題、全綠、格式乾淨

- [ ] **Step 2: 模擬器視覺檢查**

```bash
export PATH=/tmp/opencode/android-sdk/platform-tools:$PATH ANDROID_SDK_ROOT=/tmp/opencode/android-sdk
# 模拟器 AVD 'keylinktab' 已建（Android 13、2560x1600、KVM）
flutter build apk --debug   # 若本地 SDK 不足→改走 CI：gh workflow run ci.yml（manual dispatch）
emulator -avd keylinktab -no-window -no-audio -no-boot-anim -gpu swiftshader_indirect -accel on &  # 背景
adb wait-for-device && adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell monkey -p tw.keylink.app -c android.intent.category.LAUNCHER 1
sleep 6 && adb exec-out screencap -p > /tmp/opencode/shot_touchbar_tablet.png
# 點 mode 切換鍵兩下（auto→phone）再截一張手機板面
```

把兩張截圖給使用者看（read 圖檔）；有溢出/丑掉→修正後重截。

- [ ] **Step 3: 收尾**

- 任何修正→commit
- `git push origin main`
- 向使用者報告：改了什麼、截圖、測試結果；提醒：要出正式 APK 再手動觸發 CI（`gh workflow run`）

---

## 自審檢查（writing-plans self-review）

- **Spec 覆蓋**：Touch Bar 狀態模型（空閒/修飾鍵/未連接）→Task 2/3/4；macOS preset→Task 1；圖標統一→Task 1/4；重新連接語義（Android 記憶/iOS 公告/無記憶隱藏）→Task 4；進度條/emoji/剪貼簿→非目標（spec 已記延後）；F 列/网格→零改動（spec 事實修正）。✓
- **類型一致**：`KeyboardModifierState` API 在 Task 2 定義、Task 3/4 使用同名；`TouchBar` 參數表 Task 3 定義、Task 4 組裝一致；`lastDeviceId` Task 4 抽象＋兩實作。✓
- **Review Focus**：5 項各自钉到 task 測試（#1→T3 窄框＋T5 截圖、#2→T3 drag-off、#3→T4 android 隐藏、#4→T4 parity、#5→T2 caps）。✓
- **比例**：計畫含測試斷言程式碼，實作_body 只給簽名＋一句方法——符合「計畫是實作不了無法決定的事」。✓