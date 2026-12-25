import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keylink/core/hid/report_descriptor.dart';
import 'package:keylink/transport/hid_transport.dart';

/// Reads a native source file and extracts every 0xNN byte literal in order.
List<int> extractHexBytes(String path) {
  final source = File(path).readAsStringSync();
  final matches = RegExp(r'0x([0-9a-fA-F]{2})').allMatches(source);
  return matches.map((m) => int.parse(m.group(1)!, radix: 16)).toList();
}

void main() {
  group('Native descriptor sync', () {
    test('Kotlin HidDescriptor matches the Dart source of truth', () {
      final kotlin = File(
        'android/app/src/main/kotlin/tw/keylink/app/HidDescriptor.kt',
      );
      expect(kotlin.existsSync(), isTrue,
          reason: 'run: dart run tool/gen_native_descriptors.dart');
      final bytes = extractHexBytes(kotlin.path);
      expect(bytes, ReportDescriptor.keyboardMouseConsumer(),
          reason: 'Kotlin descriptor drifted from lib/core/hid/'
              'report_descriptor.dart — regenerate with '
              'dart run tool/gen_native_descriptors.dart');
    });

    test('Swift HidDescriptor matches the Dart source of truth', () {
      final swift = File('ios/Runner/HidDescriptor.swift');
      expect(swift.existsSync(), isTrue,
          reason: 'run: dart run tool/gen_native_descriptors.dart');
      final bytes = extractHexBytes(swift.path);
      expect(bytes, ReportDescriptor.keyboardMouseConsumer(),
          reason: 'Swift descriptor drifted from lib/core/hid/'
              'report_descriptor.dart — regenerate with '
              'dart run tool/gen_native_descriptors.dart');
    });
  });

  group('Native channel contract', () {
    test('Kotlin plugin uses the same channel names as Dart', () {
      final kotlin = File(
        'android/app/src/main/kotlin/tw/keylink/app/HidPlugin.kt',
      ).readAsStringSync();
      expect(kotlin, contains('"${HidChannels.method}"'));
      expect(kotlin, contains('"${HidChannels.event}"'));
      for (final m in <String>[
        HidChannels.mProbe,
        HidChannels.mConnect,
        HidChannels.mDisconnect,
        HidChannels.mSendKeyboard,
        HidChannels.mSendMouse,
        HidChannels.mSendConsumer,
      ]) {
        expect(kotlin, contains('"$m"'), reason: 'method $m missing in Kotlin');
      }
    });

    test('Swift plugin uses the same channel names as Dart', () {
      final swift = File('ios/Runner/HidPlugin.swift');
      expect(swift.existsSync(), isTrue);
      final source = swift.readAsStringSync();
      expect(source, contains(HidChannels.method));
      expect(source, contains(HidChannels.event));
      for (final m in <String>[
        HidChannels.mProbe,
        HidChannels.mConnect,
        HidChannels.mDisconnect,
        HidChannels.mSendKeyboard,
        HidChannels.mSendMouse,
        HidChannels.mSendConsumer,
      ]) {
        expect(source, contains('"$m"'), reason: 'method $m missing in Swift');
      }
    });
  });
}
