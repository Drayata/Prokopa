import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prokopa/app/navbar.dart';
import 'package:prokopa/data/database.dart';
import 'package:prokopa/data/habit_repository.dart';
import 'package:prokopa/domain/enums.dart';

import '../../support.dart';

void main() {
  late AppDatabase db;
  late TestClock clock;
  late HabitRepository habits;
  late FakeNotifications notifications;

  setUp(() {
    db = memoryDatabase();
    addTearDown(db.close);
    clock = TestClock();
    habits = HabitRepository(db, () => clock.now);
    notifications = FakeNotifications();
  });

  Future<int> seed({int? reminder, int weekdays = 127}) async {
    final id = await habits.create(name: 'Lari', category: HabitCategory.sport);
    await habits.update(
      id,
      name: 'Lari',
      category: HabitCategory.sport,
      target: null,
      reminderMinutes: reminder,
      weekdays: weekdays,
    );
    return id;
  }

  Future<void> openEdit(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    await pumpApp(
      tester,
      database: db,
      clock: clock,
      size: size,
      notifications: notifications,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(Navbar),
        matching: find.bySemanticsLabel('Habit'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Lari'));
    await tester.pumpAndSettle();
  }

  Future<void> toggle(WidgetTester tester) async {
    await tester.ensureVisible(find.byType(Switch).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
  }

  Future<int?> stored() async =>
      (await db.select(db.habits).get()).single.reminderMinutes;

  testWidgets('menyalakan pengingat, mengubah jam, lalu menjadwalkan', (
    tester,
  ) async {
    await seed(weekdays: 1 | 8);
    await openEdit(tester);
    expect(notifications.scheduled, isEmpty);
    expect(notifications.requests, 0);
    await toggle(tester);
    expect(notifications.requests, 1);
    expect(find.text('19.30'), findsOneWidget);

    await tester.ensureVisible(find.text('19.30'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pengingat 15 menit lebih lambat'));
    await tester.pump();
    expect(find.text('19.45'), findsOneWidget);
    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();
    expect(await stored(), 19 * 60 + 45);
    expect(notifications.scheduled, [
      (habitName: 'Lari', weekday: 1, minutes: 1185),
      (habitName: 'Lari', weekday: 4, minutes: 1185),
    ]);
  });

  testWidgets('izin ditolak mengembalikan sakelar dan memberi penjelasan', (
    tester,
  ) async {
    await seed();
    notifications.granted = false;
    await openEdit(tester);
    await toggle(tester);
    expect(tester.widget<Switch>(find.byType(Switch).last).value, isFalse);
    expect(find.textContaining('Izin notifikasi belum'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(await stored(), isNull);
  });

  testWidgets('pemilih waktu dibulatkan ke 15 menit', (tester) async {
    await seed(reminder: 7);
    await openEdit(tester);
    await tester.ensureVisible(find.text('00.07'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('00.07'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OKE'));
    await tester.pumpAndSettle();
    expect(find.text('00.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Pengingat 15 menit lebih awal'));
    await tester.pump();
    expect(find.text('23.45'), findsOneWidget);
  });

  testWidgets('jadwal mengikuti arsip, pulih, hapus, dan zona waktu', (
    tester,
  ) async {
    final id = await seed(reminder: 390);
    await pumpApp(
      tester,
      database: db,
      clock: clock,
      notifications: notifications,
    );
    expect(notifications.scheduled, hasLength(7));

    // Mencentang tidak mengubah jadwal, jadi tidak dijadwalkan ulang.
    final replaced = notifications.replaced;
    await habits.setDone(
      id,
      (await db.select(db.habits).get()).single.createdOn,
      done: true,
    );
    await tester.pumpAndSettle();
    expect(notifications.replaced, replaced);

    await habits.archive(id);
    await tester.pumpAndSettle();
    expect(notifications.scheduled, isEmpty);
    await habits.restore(id);
    await tester.pumpAndSettle();
    expect(notifications.scheduled, hasLength(7));

    final before = notifications.replaced;
    notifications.zone = 'Asia/Jayapura';
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(notifications.replaced, before + 1);

    await habits.delete(id);
    await tester.pumpAndSettle();
    expect(notifications.scheduled, isEmpty);
  });

  testWidgets('kartu pengingat rapi pada lebar 360 dengan teks 2x', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await seed(reminder: 390);
    await openEdit(tester, size: const Size(360, 844));
    await tester.ensureVisible(find.text('06.30'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byTooltip('Pengingat 15 menit lebih awal')).width,
      greaterThanOrEqualTo(44),
    );
  });
}
