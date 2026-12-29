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
import 'package:prokopa/data/reminder_notifications.dart';
import 'package:prokopa/data/reminder_sync.dart';
import 'package:prokopa/data/settings_repository.dart';
import 'package:prokopa/domain/reminder.dart';

AppDatabase memoryDatabase() => AppDatabase(
  // Tanpa ini drift meninggalkan timer yang membuat tes widget gagal.
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// Jam yang bisa dimajukan di tengah tes.
class TestClock {
  DateTime now = DateTime(2026, 12, 24, 9);
}

/// Mencatat jadwal terakhir, tanpa menyentuh Android.
class FakeNotifications implements ReminderNotifications {
  var granted = true;
  var requests = 0;
  var zone = 'Asia/Jakarta';
  var replaced = 0;
  List<Reminder> scheduled = [];

  @override
  Future<bool> requestPermission() async {
    requests++;
    return granted;
  }

  @override
  Future<String> timeZone() async => zone;

  @override
  Future<void> replaceAll(
    List<Reminder> reminders, {
    required DateTime now,
    required String timeZone,
  }) async {
    replaced++;
    scheduled = reminders;
  }
}

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  AppDatabase? database,
  TestClock? clock,
  BackupFiles files = const BackupFiles(),
  FakeNotifications? notifications,
  // Layar Mulai dilewati kecuali diminta.
  bool isFirstRun = false,
}) async {
  await initializeDateFormatting('id_ID');
  final db = database ?? memoryDatabase();
  if (database == null) addTearDown(db.close);
  final testClock = clock ?? TestClock();
  if (!isFirstRun) {
    await SettingsRepository(db).set(SettingKey.onboardingDone, 'true');
  }
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => testClock.now),
        backupFilesProvider.overrideWithValue(files),
        reminderNotificationsProvider.overrideWithValue(
          notifications ?? FakeNotifications(),
        ),
      ],
      child: const ProkopaApp(),
    ),
  );
  await tester.pumpAndSettle();
}
