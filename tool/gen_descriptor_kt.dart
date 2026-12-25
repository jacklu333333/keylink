// Generates android/app/src/main/kotlin/tw/keylink/app/HidDescriptor.kt
// from the single source of truth in lib/core/hid/report_descriptor.dart.
//
// Run: dart run tool/gen_descriptor_kt.dart
import 'dart:io';

import 'package:keylink/core/hid/report_descriptor.dart';

void main() {
  final bytes = ReportDescriptor.keyboardMouseConsumer();
  final buffer = StringBuffer()
    ..writeln('// GENERATED FILE — do not edit by hand.')
    ..writeln('// Source of truth: lib/core/hid/report_descriptor.dart')
    ..writeln('// Regenerate with: dart run tool/gen_descriptor_kt.dart')
    ..writeln('package tw.keylink.app')
    ..writeln()
    ..writeln('/** HID report descriptor: keyboard(1) + mouse(2) + consumer(3) + LED output(4). */')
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

  const path =
      'android/app/src/main/kotlin/tw/keylink/app/HidDescriptor.kt';
  File(path).writeAsStringSync(buffer.toString());
  stdout.writeln('Wrote $path (${bytes.length} bytes)');
}