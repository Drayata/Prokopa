import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prokopa/app/navbar.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/data/database.dart';
import 'package:prokopa/data/sleep_repository.dart';
import 'package:prokopa/domain/enums.dart';
import 'package:prokopa/features/sleep/sleep_chart.dart';
import 'package:prokopa/features/sleep/sleep_dial.dart';

import '../../support.dart';

CalendarDate _dec(int day) => CalendarDate(2026, 12, day);
int _at(int hour, int minute) => hour * 60 + minute;

void main() {
  late AppDatabase db;
  late TestClock clock;
  late SleepRepository sleeps;

  setUp(() {
    db = memoryDatabase();
    addTearDown(db.close);
    clock = TestClock();
    sleeps = SleepRepository(db, () => clock.now);
  });

  Future<void> seed(
    int day,
    int bed,
    int wake, [
    SleepQuality quality = SleepQuality.sound,
  ]) async {
    final now = clock.now;
    clock.now = DateTime(2026, 12, day, 9);
    await sleeps.save(
      _dec(day),
      bedMinutes: bed,
      wakeMinutes: wake,
      quality: quality,
    );
    clock.now = now;
  }

  /// Contoh rata-rata di SPEC bagian 8, untuk 18 sampai 24 Desember.
  Future<void> seedWeek() async {
    await seed(18, _at(23, 40), _at(6, 10));
    await seed(19, _at(0, 20), _at(7, 20));
    await seed(20, _at(0, 10), _at(8, 0));
    await seed(21, _at(23, 0), _at(6, 0));
    await seed(22, _at(23, 30), _at(5, 50));
    await seed(23, _at(22, 50), _at(6, 20));
    await seed(24, _at(23, 10), _at(6, 25));
  }

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    await pumpApp(tester, database: db, clock: clock, size: size);
    await tester.tap(
      find.descendant(
        of: find.byType(Navbar),
        matching: find.bySemanticsLabel('Tidur'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Offset onDial(WidgetTester tester, int minutes) =>
      tester.getCenter(find.byType(SleepDial)) +
      Offset.fromDirection(minutes / 1440 * 2 * pi - pi / 2, 118);

  /// Menggeser pegangan dari satu jam ke jam lain.
  Future<void> slide(WidgetTester tester, int from, int to) async {
    final gesture = await tester.startGesture(onDial(tester, from));
    await tester.pump();
    await gesture.moveTo(onDial(tester, to));
    await gesture.up();
    await tester.pump();
  }

  Future<List<Sleep>> all() => db.select(db.sleeps).get();

  testWidgets('dari kosong: catat tidur semalam', (tester) async {
    await open(tester);
    expect(find.text('Belum ada catatan tidur'), findsOneWidget);
    await tester.tap(find.byTooltip('Catat jam tidur'));
    await tester.pumpAndSettle();
    expect(find.text('23–24 Desember'), findsOneWidget);
    expect(find.text('8j 00m'), findsOneWidget);

    await slide(tester, _at(22, 0), _at(21, 55));
    await slide(tester, _at(6, 0), _at(6, 5));
    expect(find.text('21.55'), findsOneWidget);
    expect(find.text('06.05'), findsOneWidget);
    expect(find.text('8j 10m'), findsOneWidget);
    await tester.tap(find.text('Nyenyak'));
    await tester.tap(find.text('Simpan jam tidur'));
    await tester.pumpAndSettle();

    expect(find.text('Tadi malam'), findsOneWidget);
    expect(find.text('21.55 – 06.05'), findsOneWidget);
    expect(find.text('Rata-rata 1 malam'), findsOneWidget);
    final saved = (await all()).single;
    expect((saved.wakeDate, saved.quality), (_dec(24), SleepQuality.sound));
  });

  testWidgets('pegangan melewati tengah malam dua arah', (tester) async {
    await seed(24, _at(23, 0), _at(7, 0));
    await open(tester);
    await tester.tap(find.byTooltip('Catat jam tidur'));
    await tester.pumpAndSettle();
    await slide(tester, _at(23, 0), _at(1, 32));
    expect(find.text('01.30'), findsOneWidget);
    expect(find.text('5j 30m'), findsOneWidget);
    await slide(tester, _at(1, 30), _at(22, 40));
    expect(find.text('22.40'), findsOneWidget);
    expect(find.text('8j 20m'), findsOneWidget);
    // Tidak bisa berhenti tepat di pegangan lain.
    await slide(tester, _at(7, 0), _at(22, 40));
    expect(find.text('22.40'), findsOneWidget);
    expect(find.text('0j 00m'), findsNothing);
  });

  testWidgets('menggeser pegangan tidak menggulir halaman', (tester) async {
    await open(tester, size: const Size(390, 560));
    await tester.tap(find.byTooltip('Catat jam tidur'));
    await tester.pumpAndSettle();
    double top() => tester.getTopLeft(find.byType(SleepDial)).dy;
    final before = top();
    final gesture = await tester.startGesture(onDial(tester, _at(22, 0)));
    for (var i = 0; i < 6; i++) {
      await gesture.moveBy(const Offset(0, 15));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(top(), before);
    expect(find.text('22.00'), findsNothing);

    await tester.drag(find.text('target 8 jam'), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(top(), lessThan(before));
  });

  testWidgets('pegangan bisa diubah lewat pembaca layar', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    await tester.tap(find.byTooltip('Catat jam tidur'));
    await tester.pumpAndSettle();
    final handle = find.semantics.byLabel('Geser mulai tidur');
    expect(handle.evaluate().single.value, '22.00');
    tester.semantics.increase(handle);
    await tester.pump();
    expect(find.text('22.05'), findsOneWidget);
    tester.semantics.decrease(find.semantics.byLabel('Geser bangun'));
    await tester.pump();
    expect(find.text('05.55'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('rata-rata tujuh malam sesuai SPEC', (tester) async {
    await seedWeek();
    await open(tester);
    expect(find.text('18–24 Desember'), findsOneWidget);
    expect(find.text('7j 15m'), findsOneWidget);
    expect(find.text('23.10 – 06.25'), findsOneWidget);
    expect(find.text('Rata-rata 7 malam'), findsOneWidget);
    expect(find.text('7j 04m'), findsOneWidget);
    expect(find.text('23.31'), findsOneWidget);
    expect(find.text('06.35'), findsOneWidget);
  });

  testWidgets('memilih malam dengan ketuk, geser, dan pembaca layar', (
    tester,
  ) async {
    await seedWeek();
    await open(tester);
    await tester.tap(
      find.bySemanticsLabel('Jumat, 18 Desember, 23.40 sampai 06.10, 6j 30m'),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(find.text('Jumat, 18 Desember'), findsOneWidget);
    expect(find.text('6j 30m'), findsOneWidget);

    final chart = tester.getRect(find.byType(SleepChart));
    await tester.dragFrom(
      Offset(chart.left + 60, chart.center.dy),
      Offset(chart.width - 70, 0),
    );
    await tester.pump();
    expect(find.text('Tadi malam'), findsOneWidget);
  });

  testWidgets('malam kosong tidak ikut rata-rata', (tester) async {
    await seed(20, _at(23, 0), _at(7, 0));
    await seed(23, _at(1, 0), _at(7, 0));
    await open(tester);
    expect(find.text('Rata-rata 2 malam'), findsOneWidget);
    expect(find.text('7j 00m'), findsOneWidget);
    // Malam terakhir yang dicatat terpilih lebih dulu.
    expect(find.text('Rabu, 23 Desember'), findsOneWidget);
    await tester.tap(
      find.bySemanticsLabel('Selasa, 22 Desember, belum dicatat'),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(find.text('Belum dicatat'), findsOneWidget);
  });

  testWidgets('rentang 3 dan 30 hari', (tester) async {
    await seed(1, _at(23, 0), _at(7, 0));
    await open(tester);
    expect(find.text('Belum ada catatan di rentang ini'), findsOneWidget);
    await tester.tap(find.text('30 hari'));
    await tester.pump();
    expect(find.text('25 Nov – 24 Des'), findsOneWidget);
    expect(find.text('Rata-rata 1 malam'), findsOneWidget);
    expect(find.text('Selasa, 1 Desember'), findsOneWidget);
    await tester.tap(find.text('3 hari'));
    await tester.pump();
    expect(find.text('22–24 Desember'), findsOneWidget);
  });

  testWidgets('dua malam diedit lalu disimpan sekaligus', (tester) async {
    await seed(24, _at(23, 0), _at(7, 0), SleepQuality.restless);
    await open(tester);
    await tester.tap(find.byTooltip('Catat jam tidur'));
    await tester.pumpAndSettle();
    await slide(tester, _at(7, 0), _at(7, 5));
    await tester.tap(find.text('Malam sebelumnya'));
    await tester.pumpAndSettle();
    expect(find.text('22–23 Desember'), findsOneWidget);
    await slide(tester, _at(7, 0), _at(6, 55));
    await tester.tap(find.text('Simpan jam tidur'));
    await tester.pumpAndSettle();
    final saved = {for (final sleep in await all()) sleep.wakeDate: sleep};
    expect(saved[_dec(24)]!.wakeMinutes, _at(7, 5));
    expect(saved[_dec(24)]!.quality, SleepQuality.restless);
    expect(saved[_dec(23)]!.wakeMinutes, _at(6, 55));
  });

  testWidgets('mengetuk jam membuka pemilih waktu 24 jam', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Catat jam tidur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('22.00'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    expect(find.text('AM'), findsNothing);
    await tester.tap(find.text('OKE'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsNothing);
  });

  testWidgets('kartu tidur di Dashboard membuka catat', (tester) async {
    await pumpApp(tester, database: db, clock: clock);
    await tester.tap(find.text('Catat'));
    await tester.pumpAndSettle();
    expect(find.text('Catat tidur'), findsOneWidget);
  });

  for (final width in [360.0, 430.0]) {
    testWidgets('rapi pada lebar $width dengan teks 2x', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await seedWeek();
      // Tidur siang hari: sumbunya melebar jauh.
      await seed(24, _at(11, 0), _at(10, 0));
      await open(tester, size: Size(width, 844));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Catat jam tidur'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
