import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prokopa/data/habit_repository.dart';
import 'package:prokopa/domain/enums.dart';

import '../../support.dart';

void main() {
  testWidgets('nama lalu habit pertama', (tester) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(tester, database: db, isFirstRun: true);
    expect(find.text('Maju sedikit, setiap hari.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' Raka ');
    await tester.tap(find.text('Buat habit pertama'));
    await tester.pumpAndSettle();
    expect(find.text('Habit baru'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Lari');
    await tester.pump();
    await tester.tap(find.text('Simpan habit'));
    await tester.pumpAndSettle();
    expect(find.text('0 dari 1 selesai'), findsOneWidget);
    final names = await (db.select(
      db.settings,
    )..where((s) => s.key.equals('name'))).get();
    expect(names.single.value, 'Raka');
  });

  testWidgets('nanti saja tanpa nama, dan hanya tampil sekali', (tester) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await pumpApp(tester, database: db, isFirstRun: true);
    await tester.tap(find.text('Nanti saja'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat pagi'), findsOneWidget);
    expect(find.text('Belum ada habit'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpApp(tester, database: db, isFirstRun: true);
    expect(find.text('Selamat pagi'), findsOneWidget);
  });

  testWidgets('HP yang sudah punya data tidak melihat layar Mulai', (
    tester,
  ) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await HabitRepository(
      db,
      () => TestClock().now,
    ).create(name: 'Lama', category: HabitCategory.mind);
    await pumpApp(tester, database: db, isFirstRun: true);
    expect(find.text('Selamat pagi'), findsOneWidget);
  });

  for (final width in [360.0, 430.0]) {
    testWidgets('rapi pada lebar $width, teks 2x, dan keyboard', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, size: Size(width, 700), isFirstRun: true);
      expect(tester.takeException(), isNull);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.showKeyboard(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byType(TextField)).bottom, lessThan(400));
    });
  }
}
