import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prokopa/app/navbar.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/data/database.dart';
import 'package:prokopa/data/habit_repository.dart';
import 'package:prokopa/data/journal_repository.dart';
import 'package:prokopa/data/sleep_repository.dart';
import 'package:prokopa/domain/enums.dart';

import '../../support.dart';

CalendarDate _dec(int day) => CalendarDate(2026, 12, day);

void main() {
  late AppDatabase db;
  late TestClock clock;
  late JournalRepository journals;

  setUp(() {
    db = memoryDatabase();
    addTearDown(db.close);
    clock = TestClock();
    journals = JournalRepository(db, () => clock.now);
  });

  Future<void> seed(
    int day, {
    int? writtenOn,
    Mood? mood,
    String title = '',
    String body = '',
  }) async {
    final now = clock.now;
    clock.now = DateTime(2026, 12, writtenOn ?? day, 21, 40);
    await journals.save(_dec(day), (mood: mood, title: title, body: body));
    clock.now = now;
  }

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    await pumpApp(tester, database: db, clock: clock, size: size);
    await tester.tap(
      find.descendant(
        of: find.byType(Navbar),
        matching: find.bySemanticsLabel('Jurnal'),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Bukan watchDrafts: pendengar kedua pada stream yang sedang dijeda halaman
  // di belakang membuat tes menggantung.
  Future<List<JournalDraft>> drafts() => db.select(db.journalDrafts).get();

  Future<void> tapAdd(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Tulis jurnal'));
    await tester.pumpAndSettle();
  }

  Finder field(String hint) =>
      find.ancestor(of: find.text(hint), matching: find.byType(TextField));

  /// Meniru aplikasi dimatikan: pohon widget dibuang lalu dibangun ulang.
  Future<void> restart(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await open(tester);
  }

  testWidgets('dari kosong: tulis, simpan, baca', (tester) async {
    await open(tester);
    expect(find.text('Belum ada jurnal'), findsOneWidget);
    await tapAdd(tester);
    expect(find.text('Bagaimana harimu?'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    await tester.tap(find.bySemanticsLabel('Baik'));
    await tester.enterText(field('Judul'), 'Pagi yang tenang');
    await tester.enterText(field('Tulis apa saja'), 'Udara masih dingin.');
    await tester.pump();
    expect(find.text('3 kata'), findsOneWidget);
    await tester.tap(find.text('Simpan jurnal'));
    await tester.pumpAndSettle();

    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.text('Lanjutkan draf'), findsNothing);
    await tester.tap(find.text('Pagi yang tenang'));
    await tester.pumpAndSettle();
    expect(find.text('Baik, ditulis pukul 09.00'), findsOneWidget);
    expect(find.text('Udara masih dingin.'), findsOneWidget);
    expect(await drafts(), isEmpty);
  });

  testWidgets('draf bertahan setelah aplikasi ditutup', (tester) async {
    await open(tester);
    await tapAdd(tester);
    await tester.enterText(field('Tulis apa saja'), 'Belum selesai');
    await tester.pump(const Duration(milliseconds: 600));
    await restart(tester);

    await tester.tap(find.text('Lanjutkan draf'));
    await tester.pumpAndSettle();
    expect(find.text('Belum selesai'), findsOneWidget);
    await tester.tap(find.text('Simpan jurnal'));
    await tester.pumpAndSettle();
    expect((await journals.find(_dec(24)))?.body, 'Belum selesai');
  });

  testWidgets('draf langsung ditulis saat aplikasi ditinggalkan', (
    tester,
  ) async {
    await open(tester);
    await tapAdd(tester);
    await tester.enterText(field('Tulis apa saja'), 'Terburu-buru');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect((await journals.findDraft(_dec(24)))?.body, 'Terburu-buru');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets('menutup dengan perubahan meminta konfirmasi', (tester) async {
    await open(tester);
    await tapAdd(tester);
    await tester.enterText(field('Judul'), 'Coba');
    await tester.pump(const Duration(milliseconds: 600));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Buang tulisan ini?'), findsOneWidget);
    await tester.tap(find.text('Lanjut menulis'));
    await tester.pumpAndSettle();
    expect(find.text('Coba'), findsOneWidget);

    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buang'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada jurnal'), findsOneWidget);
    expect(await drafts(), isEmpty);
  });

  testWidgets('menutup tanpa perubahan tidak bertanya', (tester) async {
    await open(tester);
    await tapAdd(tester);
    await tester.enterText(field('Judul'), 'Coba');
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada jurnal'), findsOneWidget);
  });

  testWidgets('susulan: pilih tanggal, draf per tanggal, label ditulis', (
    tester,
  ) async {
    await seed(23, title: 'Sudah ada');
    await open(tester);
    await tapAdd(tester);
    await tester.enterText(field('Judul'), 'Untuk hari ini');

    Future<void> openPicker() async {
      await tester.tap(find.bySemanticsLabel(RegExp('^Ganti tanggal')));
      await tester.pumpAndSettle();
    }

    await openPicker();
    expect(find.bySemanticsLabel('Kamis, 17 Desember'), findsOneWidget);
    expect(find.bySemanticsLabel('Rabu, 16 Desember'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Minggu, 20 Desember'));
    await tester.pumpAndSettle();
    expect(find.text('Bagaimana hari itu?'), findsOneWidget);
    expect(find.text('0 kata, ditulis 24 Des'), findsOneWidget);
    expect(find.text('Untuk hari ini'), findsNothing);
    await tester.enterText(field('Judul'), 'Susulan');
    await tester.pump();

    await openPicker();
    await tester.tap(find.bySemanticsLabel('Kamis, 24 Desember'));
    await tester.pumpAndSettle();
    expect(find.text('Untuk hari ini'), findsOneWidget);

    await openPicker();
    await tester.tap(find.bySemanticsLabel('Rabu, 23 Desember, sudah ditulis'));
    await tester.pumpAndSettle();
    expect(find.text('Sudah ada'), findsOneWidget);
    expect(find.byTooltip('Edit jurnal'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Lanjutkan draf'), findsNWidgets(2));
    await tester.tap(find.text('Minggu, 20 Desember'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan jurnal'));
    await tester.pumpAndSettle();
    expect(find.text('ditulis 24 Des'), findsOneWidget);
  });

  testWidgets('tombol + memilih hari kosong terdekat', (tester) async {
    await seed(24, title: 'Hari ini');
    await seed(23, title: 'Kemarin');
    await open(tester);
    await tapAdd(tester);
    expect(find.text('Selasa, 22 Desember'), findsOneWidget);
  });

  testWidgets('jurnal lama bisa diedit, tanggalnya tetap', (tester) async {
    await seed(1, mood: Mood.heavy, title: 'Lama', body: 'isi');
    await open(tester);
    await tester.tap(find.text('Lama'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit jurnal'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('^Ganti tanggal')), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'Baru');
    await tester.pump();
    await tester.tap(find.text('Simpan jurnal'));
    await tester.pumpAndSettle();
    expect(find.text('Baru'), findsOneWidget);
    expect(find.text('Berat, ditulis pukul 21.40'), findsOneWidget);
  });

  testWidgets('baca: habit, tidur, sebelumnya, berikutnya', (tester) async {
    clock.now = DateTime(2026, 12, 23, 9);
    final habits = HabitRepository(db, () => clock.now);
    final id = await habits.create(name: 'A', category: HabitCategory.mind);
    await habits.create(name: 'B', category: HabitCategory.mind);
    await habits.setDone(id, _dec(23), done: true);
    await SleepRepository(db, () => clock.now).save(
      _dec(23),
      bedMinutes: 1380,
      wakeMinutes: 390,
      quality: SleepQuality.fair,
    );
    clock.now = DateTime(2026, 12, 24, 9);
    await seed(19, writtenOn: 21, title: 'Pertama');
    await seed(23, title: 'Kedua');
    await open(tester);
    await tester.tap(find.text('Kedua'));
    await tester.pumpAndSettle();
    expect(find.text('1 dari 2'), findsOneWidget);
    expect(find.text('7j 30m'), findsOneWidget);

    OutlinedButton step(String label) =>
        tester.widget(find.widgetWithText(OutlinedButton, label));
    expect(step('Berikutnya').onPressed, isNull);
    await tester.tap(find.text('Sebelumnya'));
    await tester.pumpAndSettle();
    expect(find.text('Pertama'), findsOneWidget);
    expect(find.text('ditulis 21 Des pukul 21.40'), findsOneWidget);
    expect(find.text('Tidak ada'), findsNWidgets(2));
    expect(step('Sebelumnya').onPressed, isNull);
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Desember 2026'), findsOneWidget);
  });

  testWidgets('cari judul dan isi, tombol kembali menutup pencarian', (
    tester,
  ) async {
    await seed(22, title: 'Kurang tidur', body: 'Badan berat');
    await seed(23, title: 'Hari pelan', body: 'Baca buku di teras');
    await open(tester);
    await tester.tap(find.byTooltip('Cari jurnal'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'TERAS');
    await tester.pumpAndSettle();
    expect(find.text('Hari pelan'), findsOneWidget);
    expect(find.text('Kurang tidur'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada jurnal yang cocok'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Kurang tidur'), findsOneWidget);
  });

  testWidgets('draf lewat 7 hari tetap bisa dibuka tetapi tidak disimpan', (
    tester,
  ) async {
    await journals.saveDraft(_dec(16), (mood: null, title: 'Tua', body: ''));
    await open(tester);
    await tester.tap(find.text('Lanjutkan draf'));
    await tester.pumpAndSettle();
    expect(find.text('Tua'), findsOneWidget);
    expect(find.textContaining('Batas 7 hari sudah lewat'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('kartu jurnal di Dashboard membuka tulis lalu baca', (
    tester,
  ) async {
    await pumpApp(tester, database: db, clock: clock);
    await tester.tap(find.text('Tulis jurnal hari ini'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Judul'), 'Dari dashboard');
    await tester.pump();
    await tester.tap(find.text('Simpan jurnal'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Navbar),
        matching: find.bySemanticsLabel('Dashboard'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat jurnal hari ini'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Edit jurnal'), findsOneWidget);
  });

  for (final width in [360.0, 430.0]) {
    testWidgets('rapi pada lebar $width, teks 2x, dan keyboard terbuka', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await seed(
        19,
        writtenOn: 21,
        mood: Mood.happy,
        title: 'Semua habit selesai hari ini',
        body: 'Awal minggu yang rapi. ' * 20,
      );
      await open(tester, size: Size(width, 844));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Semua habit selesai hari ini'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      await tapAdd(tester);
      await tester.tap(find.bySemanticsLabel(RegExp('^Ganti tanggal')));
      await tester.pumpAndSettle();
      final day = tester.getSize(find.bySemanticsLabel('Kamis, 17 Desember'));
      expect(day.width, greaterThanOrEqualTo(44));
      await tester.tap(find.bySemanticsLabel('Kamis, 24 Desember'));
      await tester.pumpAndSettle();

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await tester.enterText(field('Tulis apa saja'), 'baris\n' * 40);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byType(FilledButton)).bottom,
        lessThanOrEqualTo(844 - 300),
      );
    });
  }
}
