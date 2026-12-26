/// USB HID usage identifiers used by KeyLink.
///
/// Values follow the USB HID Usage Tables:
/// - Keyboard/Keypad page (0x07): https://www.usb.org/sites/default/files/documents/hid1_11.pdf
/// - Consumer page (0x0C)
/// - Button page (0x09, used by mice)
class HidUsage {
  HidUsage._();

  // --- Usage pages -------------------------------------------------------
  static const int genericDesktopUsagePage = 0x01;
  static const int keyboardUsagePage = 0x07;
  static const int consumerUsagePage = 0x0C;
  static const int buttonUsagePage = 0x09;

  // --- Keyboard/Keypad page: letters & digits --------------------------------
  static const int a = 0x04;
  static const int b = 0x05;
  static const int c = 0x06;
  static const int d = 0x07;
  static const int e = 0x08;
  static const int f = 0x09;
  static const int g = 0x0A;
  static const int h = 0x0B;
  static const int i = 0x0C;
  static const int j = 0x0D;
  static const int k = 0x0E;
  static const int l = 0x0F;
  static const int m = 0x10;
  static const int n = 0x11;
  static const int o = 0x12;
  static const int p = 0x13;
  static const int q = 0x14;
  static const int r = 0x15;
  static const int s = 0x16;
  static const int t = 0x17;
  static const int u = 0x18;
  static const int v = 0x19;
  static const int w = 0x1A;
  static const int x = 0x1B;
  static const int y = 0x1C;
  static const int z = 0x1D;

  static const int digit1 = 0x1E;
  static const int digit2 = 0x1F;
  static const int digit3 = 0x20;
  static const int digit4 = 0x21;
  static const int digit5 = 0x22;
  static const int digit6 = 0x23;
  static const int digit7 = 0x24;
  static const int digit8 = 0x25;
  static const int digit9 = 0x26;
  static const int digit0 = 0x27;

  // --- Keyboard/Keypad page: control & punctuation ------------------------------
  static const int enter = 0x28;
  static const int escape = 0x29;
  static const int backspace = 0x2A;
  static const int tab = 0x2B;
  static const int spacebar = 0x2C;
  static const int hyphen = 0x2D;
  static const int equalSign = 0x2E;
  static const int leftBracket = 0x2F;
  static const int rightBracket = 0x30;
  static const int backslash = 0x31;
  static const int nonUsHash = 0x32;
  static const int semicolon = 0x33;
  static const int quote = 0x34;
  static const int graveAccent = 0x35;
  static const int comma = 0x36;
  static const int period = 0x37;
  static const int slash = 0x38;
  static const int capsLock = 0x39;

  // --- Function keys ---------------------------------------------------------
  static const int f1 = 0x3A;
  static const int f12 = 0x45;

  // --- Navigation cluster ------------------------------------------------------
  static const int printScreen = 0x46;
  static const int scrollLock = 0x47;
  static const int pause = 0x48;
  static const int insert = 0x49;
  static const int home = 0x4A;
  static const int pageUp = 0x4B;
  static const int deleteForward = 0x4C;
  static const int end = 0x4D;
  static const int pageDown = 0x4E;
  static const int rightArrow = 0x4F;
  static const int leftArrow = 0x50;
  static const int downArrow = 0x51;
  static const int upArrow = 0x52;

  // --- Numeric keypad -----------------------------------------------------------
  static const int numLock = 0x53;
  static const int keypadSlash = 0x54;
  static const int keypadAsterisk = 0x55;
  static const int keypadHyphen = 0x56;
  static const int keypadPlus = 0x57;
  static const int keypadEnter = 0x58;
  static const int keypad1 = 0x59;
  static const int keypad0 = 0x62;

  // --- Modifiers (also the bit positions of the modifier byte) ----------------------
  static const int leftControl = 0xE0;
  static const int leftShift = 0xE1;
  static const int leftAlt = 0xE2;
  static const int leftGui = 0xE3;
  static const int rightControl = 0xE4;
  static const int rightShift = 0xE5;
  static const int rightAlt = 0xE6;
  static const int rightGui = 0xE7;

  /// ErrorRollOver: reported when more keys are pressed than the report supports.
  static const int errorRollOver = 0x01;

  /// Maps a modifier usage (0xE0-0xE7) to its bit in the modifier byte.
  static const Map<int, int> modifierBits = {
    leftControl: 0x01,
    leftShift: 0x02,
    leftAlt: 0x04,
    leftGui: 0x08,
    rightControl: 0x10,
    rightShift: 0x20,
    rightAlt: 0x40,
    rightGui: 0x80,
  };

  // --- Consumer page (media) ------------------------------------------------------
  static const int consumerPlayPause = 0xCD;
  static const int consumerScanNext = 0xB5;
  static const int consumerScanPrevious = 0xB6;
  static const int consumerVolumeUp = 0xE9;
  static const int consumerVolumeDown = 0xEA;
  static const int consumerMute = 0xE2;
  static const int consumerBrightnessInc = 0x6F;
  static const int consumerBrightnessDec = 0x70;

  // --- Mouse buttons -----------------------------------------------------------------
  static const int mouseLeft = 0x01;
  static const int mouseRight = 0x02;
  static const int mouseMiddle = 0x04;
}
