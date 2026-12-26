/// Lightweight bilingual string table (Traditional Chinese zh-TW + English).
///
/// Hand-rolled instead of flutter gen-l10n to keep the app's copy in one
/// reviewable file and to guarantee key parity between locales (enforced by
/// test/l10n/strings_parity_test.dart). User-facing copy is zh-TW per the
/// product owner's requirement.
class AppStrings {
  const AppStrings(this.languageCode);

  final String languageCode;

  bool get isZh => languageCode.startsWith('zh');

  static const Map<String, String> _zh = <String, String>{
    'app.title': 'KeyLink',
    'app.tagline': '把舊手機變成藍牙鍵盤與觸控板',
    'unsupported.title': '不支援藍牙 HID 鍵盤模式',
    'unsupported.hardware': '這台裝置的系統或 ROM 移除了「藍牙 HID 裝置」功能，無法作為藍牙鍵盤。'
        '常見於部分 OnePlus、Nokia、Sony 機型。可以換一句話：這台裝置不適合當鍵盤，'
        '但仍可以用 KeyLink 的其他功能。',
    'unsupported.permission': 'KeyLink 需要藍牙權限才能作為鍵盤。請到系統設定允許藍牙後重試。',
    'unsupported.iosOld': 'iOS 藍牙鍵盤模式需要 iOS 15 或更新版本。請更新系統後重試。',
    'unsupported.retry': '重試',
    'unsupported.close': '關閉',
    'home.status.disconnected': '未連線',
    'home.status.connecting': '連線中…',
    'home.status.connected': '已連線',
    'home.status.unsupported': '不支援',
    'home.pickLayout': '選擇鍵盤佈局',
    'home.pickDevice': '選擇目標裝置',
    'home.connect': '連線',
    'home.disconnect': '中斷連線',
    'home.trackpad': '觸控板',
    'home.keyboard': '鍵盤',
    'home.makeDiscoverable': '讓裝置可被發現',
    'home.pairedHosts': '已配對的裝置',
    'home.noHosts': '找不到已配對的裝置',
    'home.pairHint': '在目標裝置的藍牙設定中配對「KeyLink」',
    'home.refresh': '重新整理',
    'layout.qwerty_en': '英文 QWERTY',
    'layout.azerty_fr': '法文 AZERTY',
    'layout.qwertz_de': '德文 QWERTZ',
    'layout.qwerty_es': '西班牙文',
    'layout.zhuyin': '注音（大千式）',
    'layout.changjie': '倉頡',
    'settings.title': '設定',
    'settings.theme': '主題',
    'settings.haptics': '震動反饋',
    'settings.hapticsIntensity': '震動強度',
    'settings.layout': '鍵盤佈局',
    'settings.mode': '版面模式',
    'settings.mode.phone': '手機分割版面',
    'settings.mode.tablet': '平板全尺寸版面',
    'settings.mode.auto': '自動（依螢幕寬度）',
    'theme.preset.ios': 'iOS 風格',
    'theme.preset.materialYou': 'Material You 風格',
    'theme.preset.macOs': 'macOS 風格',
    'theme.preset.custom': '自訂',
    'theme.export': '匯出主題檔',
    'theme.import': '匯入主題檔',
    'theme.importError': '主題檔格式錯誤，請確認檔案內容。',
    'touchbar.reconnect': '重新連接',
  };

  static const Map<String, String> _en = <String, String>{
    'app.title': 'KeyLink',
    'app.tagline': 'Turn an old phone into a Bluetooth keyboard & trackpad',
    'unsupported.title': 'Bluetooth HID keyboard mode not supported',
    'unsupported.hardware':
        'This device\'s system or ROM has removed the Bluetooth HID device '
            'profile, so it cannot act as a Bluetooth keyboard. This is common on '
            'some OnePlus, Nokia, and Sony models.',
    'unsupported.permission':
        'KeyLink needs Bluetooth permission to act as a keyboard. Please allow '
            'Bluetooth in system settings and retry.',
    'unsupported.iosOld':
        'iOS Bluetooth keyboard mode requires iOS 15 or later. Please update '
            'your system and retry.',
    'unsupported.retry': 'Retry',
    'unsupported.close': 'Close',
    'home.status.disconnected': 'Disconnected',
    'home.status.connecting': 'Connecting…',
    'home.status.connected': 'Connected',
    'home.status.unsupported': 'Not supported',
    'home.pickLayout': 'Pick a keyboard layout',
    'home.pickDevice': 'Pick a target device',
    'home.connect': 'Connect',
    'home.disconnect': 'Disconnect',
    'home.trackpad': 'Trackpad',
    'home.keyboard': 'Keyboard',
    'home.makeDiscoverable': 'Make discoverable',
    'home.pairedHosts': 'Paired devices',
    'home.noHosts': 'No paired devices found',
    'home.pairHint':
        'Pair "KeyLink" in the target device\'s Bluetooth settings',
    'home.refresh': 'Refresh',
    'layout.qwerty_en': 'English QWERTY',
    'layout.azerty_fr': 'French AZERTY',
    'layout.qwertz_de': 'German QWERTZ',
    'layout.qwerty_es': 'Spanish',
    'layout.zhuyin': 'Zhuyin (Bopomofo, Dachen)',
    'layout.changjie': 'Cangjie',
    'settings.title': 'Settings',
    'settings.theme': 'Theme',
    'settings.haptics': 'Haptic feedback',
    'settings.hapticsIntensity': 'Haptic intensity',
    'settings.layout': 'Keyboard layout',
    'settings.mode': 'Form factor',
    'settings.mode.phone': 'Phone split layout',
    'settings.mode.tablet': 'Tablet full-size layout',
    'settings.mode.auto': 'Auto (by screen width)',
    'theme.preset.ios': 'iOS style',
    'theme.preset.materialYou': 'Material You style',
    'theme.preset.macOs': 'macOS style',
    'theme.preset.custom': 'Custom',
    'theme.export': 'Export theme file',
    'theme.import': 'Import theme file',
    'theme.importError': 'Invalid theme file. Please check its contents.',
    'touchbar.reconnect': 'Reconnect',
  };

  /// Looks up [key] for this locale; falls back to English, then to the key
  /// itself (so a missing translation is visible, never silent).
  String t(String key) {
    final map = isZh ? _zh : _en;
    return map[key] ?? _en[key] ?? key;
  }

  /// All keys defined in either locale (for the parity test).
  static Set<String> get allKeys => <String>{..._zh.keys, ..._en.keys};

  /// Keys missing from a given locale's table.
  static List<String> missingKeys(String languageCode) {
    final map = languageCode.startsWith('zh') ? _zh : _en;
    return allKeys.where((k) => !map.containsKey(k)).toList();
  }
}
