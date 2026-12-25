// Generates native HID descriptor constants from the single source of truth
// in lib/core/hid/report_descriptor.dart:
//   - android/app/src/main/kotlin/tw/keylink/app/HidDescriptor.kt
//   - ios/Runner/HidDescriptor.swift
//
// Run: dart run tool/gen_native_descriptors.dart
import 'dart:io';

import 'package:keylink/core/hid/report_descriptor.dart';

void main() {
  final bytes = ReportDescriptor.keyboardMouseConsumer();

  _writeKotlin(bytes);
  _writeSwift(bytes);

  stdout.writeln('Generated native descriptors (${bytes.length} bytes each).');
}

void _writeKotlin(List<int> bytes) {
  final buffer = StringBuffer()
    ..writeln('// GENERATED FILE — do not edit by hand.')
    ..writeln('// Source of truth: lib/core/hid/report_descriptor.dart')
    ..writeln('// Regenerate with: dart run tool/gen_native_descriptors.dart')
    ..writeln('package tw.keylink.app')
    ..writeln()
    ..writeln(
        '/** HID report descriptor: keyboard(1) + mouse(2) + consumer(3) + LED output(4). */')
    ..writeln('object HidDescriptor {')
    ..write('    @JvmField val BYTES: ByteArray = byteArrayOf(');

  for (var i = 0; i < bytes.length; i++) {
    if (i > 0) buffer.write(',');
    if (i % 16 == 0) buffer.write('\n        ');
    // Kotlin Byte is signed: emit values > 0x7F as (0xNN).toByte().
    final b = bytes[i];
    if (b > 0x7F) {
      buffer.write('(0x${b.toRadixString(16).padLeft(2, '0')}).toByte()');
    } else {
      buffer.write('0x${b.toRadixString(16).padLeft(2, '0')}');
    }
  }

  buffer
    ..writeln()
    ..writeln('    )')
    ..writeln('}');

  const path = 'android/app/src/main/kotlin/tw/keylink/app/HidDescriptor.kt';
  File(path).writeAsStringSync(buffer.toString());
  stdout.writeln('Wrote $path');
}

void _writeSwift(List<int> bytes) {
  final buffer = StringBuffer()
    ..writeln('// GENERATED FILE — do not edit by hand.')
    ..writeln('// Source of truth: lib/core/hid/report_descriptor.dart')
    ..writeln('// Regenerate with: dart run tool/gen_native_descriptors.dart')
    ..writeln('import Foundation')
    ..writeln()
    ..writeln(
        '/// HID report descriptor: keyboard(1) + mouse(2) + consumer(3) + LED output(4).')
    ..writeln('enum HidDescriptor {')
    ..write('    static let bytes: [UInt8] = [');

  for (var i = 0; i < bytes.length; i++) {
    if (i > 0) buffer.write(',');
    if (i % 16 == 0) buffer.write('\n        ');
    buffer.write('0x${bytes[i].toRadixString(16).padLeft(2, '0')}');
  }

  buffer
    ..writeln()
    ..writeln('    ]')
    ..writeln('}');

  const path = 'ios/Runner/HidDescriptor.swift';
  File(path).writeAsStringSync(buffer.toString());
  stdout.writeln('Wrote $path');
}
