import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/core/widgets/circle_button.dart';
import 'package:prokopa/data/backup_files.dart';
import 'package:prokopa/data/backup_repository.dart';
import 'package:prokopa/data/database.dart';
import 'package:prokopa/data/habit_repository.dart';
import 'package:prokopa/data/journal_repository.dart';
import 'package:prokopa/data/settings_repository.dart';
import 'package:prokopa/domain/enums.dart';

import '../../support.dart';

class _FakeFiles implements BackupFiles {
  /// File yang akan dipilih. Null berarti batal.
  Uint8List? toPick;
  var accept = true;
  final saved = <String, Uint8List>{};

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    if (accept) saved[fileName] = bytes;
    return accept;
  }

  @override
  Future<Uint8List?> pick() async => toPick;
}

void main() {
  late AppDatabase db;
  late TestClock clock;
  late _FakeFiles files;
  late FakeNotifications notifications;
  late HabitRepository habits;

  setUp(() {
    // Impor menyimpan salinan di samping database, jadi perlu file sungguhan.
    final folder = Directory.systemTemp.createTempSync('prokopa_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase(File('${folder.path}/prokopa.sqlite')),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    clock = TestClock();
    files = _FakeFiles();
    notifications = FakeNotifications();
    habits = HabitRepository(db, () => clock.now);
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    await pumpApp(
      tester,
      database: db,
      clock: clock,
      size: size,
      files: files,
      notifications: notifications,
    );
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<String?> setting(SettingKey key) async => (await (db.select(
    db.settings,
  )..where((s) => s.key.equals(key.column))).getSingleOrNull())?.value;

  testWidgets('nama disimpan saat kembali dan tampil di sapaan', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), '  Raka  ');
    await tester.pump();
    expect(find.text('R'), findsOneWidget);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat pagi, Raka'), findsOneWidget);
  });

  testWidgets('nama kosong kembali ke nama sebelumnya', (tester) async {
    await SettingsRepository(db).set(SettingKey.name, 'Raka');
    await open(tester);
    await tester.enterText(find.byType(TextField), 'R');
    await tester.enterText(find.byType(TextField), ' ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Raka'), findsOneWidget);
    expect(await setting(SettingKey.name), 'Raka');
  });

  testWidgets('nama paling panjang 20 huruf', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'a' * 20);
    await tester.enterText(find.byType(TextField), 'a' * 21);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(await setting(SettingKey.name), 'a' * 20);
  });

  testWidgets('habit diarsipkan bisa dipulihkan', (tester) async {
    final id = await habits.create(
      name: 'Gitar',
      category: HabitCategory.hobby,
    );
    await habits.archive(id);
    await open(tester);
    expect(find.text('1 habit'), findsOneWidget);
    await tap(tester, 'Habit diarsipkan');
    expect(find.text('sejak 24 Desember'), findsOneWidget);
    await tap(tester, 'Pulihkan');
    expect(find.text('Tidak ada habit yang diarsipkan.'), findsOneWidget);
    await tap(tester, 'Tutup');
    expect(find.text('Tidak ada'), findsOneWidget);
    expect((await db.select(db.habits).get()).single.archivedOn, isNull);
  });

  testWidgets('ekspor setelah peringatan, batal tidak dicatat', (tester) async {
    await open(tester);
    await tap(tester, 'Ekspor data');
    expect(find.textContaining('Isinya termasuk jurnal'), findsOneWidget);
    await tap(tester, 'Batal');
    expect(files.saved, isEmpty);

    files.accept = false;
    await tap(tester, 'Ekspor data');
    await tap(tester, 'Simpan');
    expect(find.text('Simpan semua data ke satu file'), findsOneWidget);

    files.accept = true;
    await tap(tester, 'Ekspor data');
    await tap(tester, 'Simpan');
    expect(files.saved.keys, ['prokopa-2026-12-24.json']);
    expect(find.text('Terakhir: hari ini, 24 Desember'), findsOneWidget);
  });

  testWidgets('impor mengganti data dan nama di layar', (tester) async {
    final other = memoryDatabase();
    addTearDown(other.close);
    await SettingsRepository(other).set(SettingKey.name, 'Sari');
    await HabitRepository(
      other,
      () => clock.now,
    ).create(name: 'Dari backup', category: HabitCategory.mind);
    files.toPick = (await BackupRepository(
      other,
      () => clock.now,
    ).export()).bytes;
    await habits.create(name: 'Lama', category: HabitCategory.mind);

    await open(tester);
    await tap(tester, 'Impor data');
    expect(find.text('Ganti data di HP ini?'), findsOneWidget);
    await tap(tester, 'Pilih file');
    expect(find.text('Dipulihkan hari ini, 24 Desember'), findsOneWidget);
    expect(find.text('Sari'), findsOneWidget);
    expect((await db.select(db.habits).get()).single.name, 'Dari backup');
  });

  testWidgets('impor yang membawa pengingat meminta izin', (tester) async {
    final id = await habits.create(name: 'Lari', category: HabitCategory.sport);
    await habits.update(
      id,
      name: 'Lari',
      category: HabitCategory.sport,
      target: null,
      reminderMinutes: 390,
      weekdays: 127,
    );
    files.toPick = (await BackupRepository(db, () => clock.now).export()).bytes;
    await habits.delete(id);
    notifications.granted = false;
    await open(tester);
    await tap(tester, 'Impor data');
    await tap(tester, 'Pilih file');
    expect(notifications.requests, 1);
    expect(notifications.scheduled, hasLength(7));
    expect(find.textContaining('Data sudah dipulihkan.'), findsOneWidget);
  });

  testWidgets('file yang ditolak memberi pesan dan data tetap', (tester) async {
    await JournalRepository(
      db,
      () => clock.now,
    ).save(CalendarDate(2026, 12, 24), (mood: null, title: 'Tetap', body: ''));
    await open(tester);
    await tap(tester, 'Impor data');
    await tap(tester, 'Pilih file');
    expect(find.text('Pulihkan dari file backup'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    files.toPick = utf8.encode('{"app":"prokopa","formatVersion":2}');
    await tap(tester, 'Impor data');
    await tap(tester, 'Pilih file');
    expect(find.textContaining('Prokopa yang lebih baru'), findsOneWidget);
    expect((await db.select(db.journals).get()).single.title, 'Tetap');
  });

  for (final width in [360.0, 430.0]) {
    testWidgets('rapi pada lebar $width dengan teks 2x', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await SettingsRepository(db).set(SettingKey.name, 'W' * 20);
      for (final name in ['A' * 40, 'Gitar', 'Lari', 'Baca', 'Tulis']) {
        await habits.archive(
          await habits.create(name: name, category: HabitCategory.hobby),
        );
      }
      await open(tester, size: Size(width, 844));
      await tap(tester, 'Habit diarsipkan');
      expect(tester.takeException(), isNull);
      await tap(tester, 'Tutup');
      await tap(tester, 'Ekspor data');
      expect(tester.takeException(), isNull);
      expect(find.byType(CircleButton), findsWidgets);
    });
  }
}
