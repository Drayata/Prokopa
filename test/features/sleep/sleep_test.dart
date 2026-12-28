import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prokopa/app/navbar.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/data/database.dart';
import 'package:prokopa/data/sleep_repository.dart';
import 'package:prokopa/domain/enums.dart';
import 'package:prokopa/features/sleep/sleep_chart.dart';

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

  Future<List<Sleep>> all() => db.select(db.sleeps).get();

  testWidgets('dari kosong: catat tidur semalam', (tester) async {
    await open(tester);
    expect(find.text('Belum ada catatan tidur'), findsOneWidget);
    await tester.tap(find.byTooltip('Catat jam tidur'));
    await tester.pumpAndSettle();
    expect(find.text('23–24 Desember'), findsOneWidget);
    expect(find.text('8j 00m'), findsOneWidget);

    await tester.tap(find.byTooltip('Mulai tidur 5 menit lebih awal'));
    await tester.tap(find.byTooltip('Bangun 5 menit lebih lambat'));
    await tester.pump();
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

  testWidgets('tombol 5 menit melewati tengah malam dua arah', (tester) async {
    await seed(24, _at(0, 0), _at(23, 55));
    await open(tester);
    await tester.tap(find.byTooltip('Catat jam tidur'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mulai tidur 5 menit lebih awal'));
    await tester.pump();
    // Jam tidur dan bangun sama, jadi belum bisa disimpan.
    expect(find.text('23.55'), findsNWidgets(2));
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip('Bangun 5 menit lebih lambat'));
    await tester.pump();
    expect(find.text('00.00'), findsOneWidget);
    expect(find.text('0j 05m'), findsOneWidget);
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
    await tester.tap(find.byTooltip('Bangun 5 menit lebih lambat'));
    await tester.tap(find.text('Malam sebelumnya'));
    await tester.pumpAndSettle();
    expect(find.text('22–23 Desember'), findsOneWidget);
    await tester.tap(find.byTooltip('Bangun 5 menit lebih awal'));
    await tester.pump();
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
      expect(
        tester.getSize(find.byTooltip('Mulai tidur 5 menit lebih awal')).height,
        greaterThanOrEqualTo(44),
      );
    });
  }
}
