import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Memuat font asli supaya lebar teks di tes sama dengan di HP.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final bytes = File('assets/fonts/RedHatDisplay.ttf').readAsBytesSync();
  final font = FontLoader('Red Hat Display')
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await font.load();
  await testMain();
}
