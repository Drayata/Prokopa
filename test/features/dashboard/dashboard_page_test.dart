import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prokopa/app/navbar.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/data/database.dart';
import 'package:prokopa/data/habit_repository.dart';
import 'package:prokopa/data/journal_repository.dart';
import 'package:prokopa/data/settings_repository.dart';
import 'package:prokopa/data/sleep_repository.dart';
import 'package:prokopa/domain/enums.dart';

import '../../support.dart';

CalendarDate _dec(int day) => CalendarDate(2026, 12, day);

void main() {
  late AppDatabase db;
  late TestClock clock;
  late HabitRepository habits;
  late JournalRepository journals;

  setUp(() {
    db = memoryDatabase();
    addTearDown(db.close);
    clock = TestClock();
    habits = HabitRepository(db, () => clock.now);
    journals = JournalRepository(db, () => clock.now);
  });

  Future<T> at<T>(DateTime time, Future<T> Function() action) async {
    final now = clock.now;
    clock.now = time;
    final result = await action();
    clock.now = now;
    return result;
  }

  Future<int> seed(String name, DateTime from, List<DateTime> done) async {
    final id = await at(
      from,
      () => habits.create(name: name, category: HabitCategory.mind),
    );
    for (final day in done) {
      await at(
        day,
        () => habits.setDone(id, CalendarDate.fromDateTime(day), done: true),
      );
    }
    return id;
  }

  List<DateTime> december(int from, int to) => [
    for (var day = from; day <= to; day++) DateTime(2026, 12, day, 9),
  ];

  Future<void> open(
    WidgetTester tester, {
    // Tinggi supaya semua kartu ikut dibangun.
    Size size = const Size(390, 1600),
  }) => pumpApp(tester, database: db, clock: clock, size: size);

  Finder tab(String label) => find.descendant(
    of: find.byType(Navbar),
    matching: find.bySemanticsLabel(label),
  );

  testWidgets('kosong: ajakan membuat habit, tanpa panah bulan', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Belum ada habit'), findsOneWidget);
    expect(find.text('Catat'), findsOneWidget);
    expect(find.text('Satu kalimat pun cukup'), findsOneWidget);
    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.byTooltip('Bulan sebelumnya'), findsNothing);
    expect(find.text('Per habit'), findsNothing);

    await tester.tap(find.text('Buat habit'));
    await tester.pumpAndSettle();
    expect(find.text('Habit baru'), findsOneWidget);
  });

  testWidgets('angka sama dengan halaman Habit dan ikut berubah', (
    tester,
  ) async {
    await seed('Meditasi', DateTime(2026, 12, 1), december(1, 24));
    await seed('Olahraga', DateTime(2026, 12, 1), december(1, 22));
    await seed('Membaca', DateTime(2026, 12, 24), []);
    await open(tester);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('1:3 habit selesai'), findsOneWidget);
    expect(find.text('24/24'), findsOneWidget);
    expect(find.text('22/24'), findsOneWidget);
    expect(find.text('0/1'), findsOneWidget);
    expect(
      find.bySemanticsLabel('24 Desember, 1 dari 3 habit'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('23 Desember, 1 dari 2 habit'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Buka daftar habit'));
    await tester.pumpAndSettle();
    expect(find.text('1 dari 3 selesai'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    await tester.tap(find.text('Olahraga'));
    await tester.pumpAndSettle();
    expect(find.text('2 dari 3 selesai'), findsOneWidget);

    await tester.tap(tab('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('2:3 habit selesai'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('23/24'), findsOneWidget);
  });

  testWidgets('baris kemarin membuka tab Kemarin', (tester) async {
    await seed('Meditasi', DateTime(2026, 12, 20), []);
    await open(tester);
    await tester.tap(find.text('1 habit kemarin belum dicatat'));
    await tester.pumpAndSettle();
    expect(find.text('Rabu, 23 Desember'), findsOneWidget);
    await tester.tap(find.text('Meditasi'));
    await tester.pumpAndSettle();
    await tester.tap(tab('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('1 habit kemarin belum dicatat'), findsNothing);
  });

  testWidgets('baris kemarin ditutup untuk tanggal itu saja', (tester) async {
    await seed('Meditasi', DateTime(2026, 12, 20), []);
    await open(tester);
    await tester.tap(find.byTooltip('Abaikan'));
    await tester.pumpAndSettle();
    expect(find.text('1 habit kemarin belum dicatat'), findsNothing);

    clock.now = DateTime(2026, 12, 25, 9);
    await tester.pump(const Duration(hours: 16));
    await tester.pumpAndSettle();
    expect(find.text('1 habit kemarin belum dicatat'), findsOneWidget);
  });

  testWidgets('ada habit tetapi tidak ada jadwal hari ini', (tester) async {
    final id = await seed('Meditasi', DateTime(2026, 12, 20), []);
    await habits.update(
      id,
      name: 'Meditasi',
      category: HabitCategory.mind,
      target: null,
      reminderMinutes: null,
      weekdays: 1,
    );
    await open(tester);
    expect(find.text('Tidak ada jadwal hari ini'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget, reason: 'hanya keterangan warna');
    expect(find.bySemanticsLabel('24 Desember'), findsOneWidget);
  });

  testWidgets('panah bulan berhenti di bulan data pertama dan bulan ini', (
    tester,
  ) async {
    final id = await seed('Meditasi', DateTime(2026, 10, 30), [
      DateTime(2026, 10, 31),
    ]);
    await at(DateTime(2026, 11, 11), () => habits.archive(id));
    await seed('Membaca', DateTime(2026, 12, 1), []);
    await open(tester);

    IconButton button(String tooltip) => tester.widget(
      find.ancestor(
        of: find.byTooltip(tooltip),
        matching: find.byType(IconButton),
      ),
    );
    expect(button('Bulan berikutnya').onPressed, isNull);
    expect(find.text('Meditasi'), findsNothing);

    await tester.tap(find.byTooltip('Bulan sebelumnya'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('0/10'), findsOneWidget);

    await tester.tap(find.byTooltip('Bulan sebelumnya'));
    await tester.pumpAndSettle();
    expect(find.text('Oktober 2026'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(button('Bulan sebelumnya').onPressed, isNull);

    await tester.tap(find.byTooltip('Bulan berikutnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bulan berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('Desember 2026'), findsOneWidget);
  });

  testWidgets('tidur, jurnal, mood, dan nama', (tester) async {
    await SettingsRepository(db).set(SettingKey.name, 'raka');
    await SleepRepository(db, () => clock.now).save(
      _dec(24),
      bedMinutes: 23 * 60 + 5,
      wakeMinutes: 6 * 60 + 9,
      quality: SleepQuality.fair,
    );
    await journals.save(_dec(23), (mood: Mood.good, title: '', body: ''));
    await journals.save(_dec(22), (mood: null, title: 'tanpa mood', body: ''));
    await open(tester);
    expect(find.text('Selamat pagi, raka'), findsOneWidget);
    expect(find.text('R'), findsOneWidget);
    expect(find.text('7j 04m'), findsOneWidget);
    expect(find.text('Terakhir: kemarin, Baik'), findsOneWidget);
    expect(find.text('rata-rata Baik'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('rata-rata Baik dari 1 jurnal')),
      findsOneWidget,
    );

    await journals.save(_dec(24), (mood: null, title: 'x', body: ''));
    await tester.pumpAndSettle();
    expect(find.text('Lihat jurnal hari ini'), findsOneWidget);
  });

  testWidgets('sapaan berganti saat jam berganti', (tester) async {
    clock.now = DateTime(2026, 12, 24, 10, 59);
    await open(tester);
    expect(find.text('Selamat pagi'), findsOneWidget);
    clock.now = DateTime(2026, 12, 24, 11, 0, 1);
    await tester.pump(const Duration(minutes: 2));
    await tester.pump();
    expect(find.text('Selamat siang'), findsOneWidget);
  });

  for (final width in [360.0, 430.0]) {
    testWidgets('rapi pada lebar $width dengan teks 2x', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await SettingsRepository(db).set(SettingKey.name, 'Raka Wijaya Kusuma P');
      await seed('Belajar pemrograman', DateTime(2026, 12, 1), december(1, 22));
      await SleepRepository(db, () => clock.now).save(
        _dec(24),
        bedMinutes: 0,
        wakeMinutes: 635,
        quality: SleepQuality.fair,
      );
      await journals.save(_dec(23), (mood: Mood.good, title: '', body: ''));
      await open(tester, size: Size(width, 2600));
      expect(tester.takeException(), isNull);
      expect(find.text('Per habit'), findsOneWidget);
    });
  }
}
