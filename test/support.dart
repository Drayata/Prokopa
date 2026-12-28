import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:prokopa/app/app.dart';
import 'package:prokopa/core/clock.dart';
import 'package:prokopa/data/backup_files.dart';
import 'package:prokopa/data/database.dart';
import 'package:prokopa/data/providers.dart';

AppDatabase memoryDatabase() => AppDatabase(
  // Tanpa ini drift meninggalkan timer yang membuat tes widget gagal.
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// Jam yang bisa dimajukan di tengah tes.
class TestClock {
  DateTime now = DateTime(2026, 12, 24, 9);
}

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  AppDatabase? database,
  TestClock? clock,
  BackupFiles files = const BackupFiles(),
}) async {
  await initializeDateFormatting('id_ID');
  final db = database ?? memoryDatabase();
  if (database == null) addTearDown(db.close);
  final testClock = clock ?? TestClock();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => testClock.now),
        backupFilesProvider.overrideWithValue(files),
      ],
      child: const ProkopaApp(),
    ),
  );
  await tester.pumpAndSettle();
}
