import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prokopa/app/navbar.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/data/database.dart';
import 'package:prokopa/data/habit_repository.dart';
import 'package:prokopa/domain/enums.dart';
import 'package:prokopa/features/habits/habit_row.dart';

import '../../support.dart';

CalendarDate _dec(int day) => CalendarDate(2026, 12, day);

void main() {
  late AppDatabase db;
  late TestClock clock;
  late HabitRepository habits;

  setUp(() {
    db = memoryDatabase();
    addTearDown(db.close);
    clock = TestClock();
    habits = HabitRepository(db, () => clock.now);
  });

  Future<int> seed(String name, {int createdOn = 20}) async {
    final now = clock.now;
    clock.now = DateTime(2026, 12, createdOn, 9);
    final id = await habits.create(name: name, category: HabitCategory.mind);
    clock.now = now;
    return id;
  }

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    await pumpApp(tester, database: db, clock: clock, size: size);
    await tester.tap(
      find.descendant(
        of: find.byType(Navbar),
        matching: find.bySemanticsLabel('Habit'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<HabitWithHistory> only() async =>
      (await habits.watchAll().first).single;

  FilledButton saveButton(WidgetTester tester) =>
      tester.widget(find.byType(FilledButton));

  testWidgets('dari kosong: buat habit lalu centang', (tester) async {
    await open(tester);
    expect(find.text('Belum ada habit'), findsOneWidget);

    await tester.tap(find.byTooltip('Tambah habit'));
    await tester.pumpAndSettle();
    expect(saveButton(tester).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Baca buku');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Belajar'));
    await tester.tap(find.text('Simpan habit'));
    await tester.pumpAndSettle();

    expect(find.text('Kamis, 24 Desember'), findsOneWidget);
    expect(find.text('0 dari 1 selesai'), findsOneWidget);
    expect(find.text('belum ada runtunan'), findsOneWidget);

    await tester.tap(find.text('Baca buku'));
    await tester.pumpAndSettle();
    expect(find.text('1 dari 1 selesai'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('1 hari beruntun'), findsOneWidget);
    expect((await only()).habit.category, HabitCategory.study);

    await tester.tap(find.text('Baca buku'));
    await tester.pumpAndSettle();
    expect(find.text('0 dari 1 selesai'), findsOneWidget);
  });

  testWidgets('tab Kemarin: titik, susulan, tanpa tombol tambah', (
    tester,
  ) async {
    await seed('Meditasi');
    await seed('Baru', createdOn: 24);
    await open(tester);
    final gap = find.bySemanticsLabel('Kemarin, ada yang belum dicatat');
    expect(gap, findsOneWidget);

    await tester.tap(gap);
    await tester.pumpAndSettle();
    expect(find.text('Rabu, 23 Desember'), findsOneWidget);
    expect(find.text('Baru'), findsNothing);
    expect(find.text('belum dicatat'), findsOneWidget);
    expect(find.byTooltip('Tambah habit'), findsNothing);

    await tester.tap(find.text('Meditasi'));
    await tester.pumpAndSettle();
    expect(gap, findsNothing);
    expect(find.text('1 hari beruntun'), findsOneWidget);
    final all = await habits.watchAll().first;
    expect(all.first.history.doneDates, {_dec(23)});
  });

  testWidgets('tahan 500 ms membuka edit tanpa mencentang', (tester) async {
    await seed('Meditasi');
    await open(tester);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Meditasi')),
    );
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Edit habit'), findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);
    expect((await only()).history.doneDates, isEmpty);
  });

  testWidgets('pembaca layar bisa mencentang dan membuka edit', (tester) async {
    await seed('Meditasi');
    await open(tester);
    final row = tester.getSemantics(find.byType(HabitRow));
    expect(
      row,
      isSemantics(label: 'Meditasi', hasCheckedState: true, isChecked: false),
    );

    tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
      row.id,
      SemanticsAction.longPress,
    );
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);
  });

  /// Nama habit di layar dari atas ke bawah.
  List<String> shown(WidgetTester tester) => [
    for (final row in tester.widgetList<HabitRow>(find.byType(HabitRow)))
      row.data.habit.name,
  ];

  Offset icon(WidgetTester tester, String name) {
    final row = find.ancestor(
      of: find.text(name),
      matching: find.byType(HabitRow),
    );
    return tester.getCenter(row) -
        Offset(tester.getSize(row).width / 2 - 36, 0);
  }

  Future<List<String>> stored() async => [
    for (final item in await habits.watchAll().first) item.habit.name,
  ];

  testWidgets('menggeser ikon memindahkan habit', (tester) async {
    for (final name in ['A', 'B', 'C']) {
      await seed(name);
    }
    await open(tester);
    final gesture = await tester.startGesture(icon(tester, 'A'));
    for (var i = 0; i < 9; i++) {
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(shown(tester), ['B', 'A', 'C']);
    expect(await stored(), ['B', 'A', 'C']);
    expect((await habits.watchAll().first).first.history.doneDates, isEmpty);

    // Urutan yang sama berlaku di tab Kemarin.
    await tester.tap(find.text('Kemarin'));
    await tester.pumpAndSettle();
    expect(shown(tester), ['B', 'A', 'C']);
  });

  testWidgets('ikon tetap bisa diketuk dan menahannya tidak membuka edit', (
    tester,
  ) async {
    await seed('A');
    await open(tester);
    await tester.tapAt(icon(tester, 'A'));
    await tester.pumpAndSettle();
    expect((await only()).history.doneDates, {_dec(24)});

    final gesture = await tester.startGesture(icon(tester, 'A'));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('Edit habit'), findsNothing);
    await gesture.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('menggeser di luar ikon menggulir halaman', (tester) async {
    for (var i = 0; i < 12; i++) {
      await seed('Habit $i');
    }
    await open(tester);
    final before = await stored();
    final top = tester.getTopLeft(find.text('Habit 2')).dy;
    await tester.drag(find.text('Habit 2'), const Offset(0, -120));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Habit 2')).dy, lessThan(top));
    expect(await stored(), before);
  });

  testWidgets('pembaca layar bisa memindahkan habit', (tester) async {
    await seed('A');
    await seed('B');
    await open(tester);
    final row = tester.getSemantics(find.text('A'));
    final actions = row.getSemanticsData().customSemanticsActionIds!;
    final down = actions.firstWhere(
      (id) => CustomSemanticsAction.getAction(id)!.label == 'Turunkan',
      orElse: () => fail(
        '${actions.map((id) => CustomSemanticsAction.getAction(id)!.label)}',
      ),
    );
    tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
      row.id,
      SemanticsAction.customAction,
      down,
    );
    await tester.pumpAndSettle();
    expect(await stored(), ['B', 'A']);
  });

  testWidgets('edit jadwal dan target', (tester) async {
    await seed('Meditasi');
    await open(tester);
    await tester.longPress(find.text('Meditasi'));
    await tester.pumpAndSettle();
    expect(find.text('Setiap hari'), findsOneWidget);

    for (final day in ['Selasa', 'Kamis', 'Sabtu', 'Minggu']) {
      await tester.tap(find.bySemanticsLabel(day));
      await tester.pump();
    }
    expect(find.text('3 hari per minggu'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '10 menit');
    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();

    final (:habit, :history) = await only();
    expect(habit.target, '10 menit');
    expect(history.weekdaysOn(_dec(24)), 1 | 4 | 16);
    expect(history.weekdaysOn(_dec(23)), 127);
    expect(find.text('Tidak ada jadwal hari ini'), findsOneWidget);
  });

  testWidgets('jadwal tanpa hari tidak bisa disimpan', (tester) async {
    await seed('Meditasi');
    await open(tester);
    await tester.longPress(find.text('Meditasi'));
    await tester.pumpAndSettle();
    for (final day in [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ]) {
      await tester.tap(find.bySemanticsLabel(day));
      await tester.pump();
    }
    expect(find.text('Pilih minimal satu hari'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('arsip: hilang dari hari ini, kemarin tetap bisa dicentang', (
    tester,
  ) async {
    await seed('Meditasi');
    await open(tester);
    await tester.longPress(find.text('Meditasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pilihan lain'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arsipkan'));
    await tester.pumpAndSettle();
    expect((await only()).habit.archivedOn, _dec(24));
    expect(find.text('Tidak ada jadwal hari ini'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(RegExp('^Kemarin')));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Meditasi'));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsNothing);
  });

  testWidgets('hapus permanen harus dikonfirmasi', (tester) async {
    await seed('Meditasi');
    await open(tester);
    await tester.longPress(find.text('Meditasi'));
    await tester.pumpAndSettle();

    Future<void> askDelete() async {
      await tester.tap(find.byTooltip('Pilihan lain'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus permanen'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Meditasi?'), findsOneWidget);
    }

    await askDelete();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(await habits.watchAll().first, hasLength(1));

    await askDelete();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(await habits.watchAll().first, isEmpty);
    expect(find.text('Belum ada habit'), findsOneWidget);
  });

  testWidgets('gagal menyimpan: layar tetap terbuka dengan pesan', (
    tester,
  ) async {
    await db.customStatement(
      'CREATE TRIGGER fail BEFORE INSERT ON habits '
      "BEGIN SELECT RAISE(ABORT, 'gagal'); END",
    );
    await open(tester);
    await tester.tap(find.byTooltip('Tambah habit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Baca buku');
    await tester.pump();
    await tester.tap(find.text('Simpan habit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
    expect(find.text('Baca buku'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('tengah malam memindahkan hari ini', (tester) async {
    final id = await seed('Meditasi');
    await habits.setDone(id, _dec(24), done: true);
    clock.now = DateTime(2026, 12, 24, 23, 59);
    await open(tester);
    expect(find.text('1 dari 1 selesai'), findsOneWidget);

    clock.now = DateTime(2026, 12, 25, 0, 0, 1);
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(find.text('Jumat, 25 Desember'), findsOneWidget);
    expect(find.text('0 dari 1 selesai'), findsOneWidget);
  });

  testWidgets('kembali ke aplikasi setelah tengah malam', (tester) async {
    await seed('Meditasi');
    await open(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    clock.now = DateTime(2026, 12, 26, 7);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Sabtu, 26 Desember'), findsOneWidget);
  });

  for (final width in [360.0, 430.0]) {
    testWidgets('rapi pada lebar $width dengan teks 2x', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await seed('Belajar pemrograman setiap pagi hari ya');
      await open(tester, size: Size(width, 844));
      expect(tester.takeException(), isNull);
      await tester.longPress(find.byType(HabitRow));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final day in ['Senin', 'Minggu']) {
        expect(
          tester.getSize(find.bySemanticsLabel(day)).width,
          greaterThanOrEqualTo(44),
        );
      }
      await tester.tap(find.byTooltip('Pilihan lain'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
