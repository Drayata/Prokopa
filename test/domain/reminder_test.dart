import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/domain/habit_history.dart';
import 'package:prokopa/domain/reminder.dart';

CalendarDate _dec(int day) => CalendarDate(2026, 12, day);

HabitHistory _history(Map<CalendarDate, int> schedules) =>
    HabitHistory(schedules: schedules, doneDates: {});

void main() {
  test('satu pengingat per hari di jadwal yang berlaku', () {
    final plan = planReminders([
      (
        name: 'Lari',
        minutes: 390,
        // Jadwal lama setiap hari, sekarang Senin, Rabu, Jumat.
        history: _history({_dec(1): 127, _dec(20): 1 | 4 | 16}),
      ),
      (name: 'Tanpa', minutes: null, history: _history({_dec(1): 127})),
      (
        name: 'Arsip',
        minutes: 390,
        history: _history({_dec(1): 127, _dec(24): 0}),
      ),
    ], today: _dec(24));
    expect(plan, [
      for (final weekday in [1, 3, 5])
        (habitName: 'Lari', weekday: weekday, minutes: 390),
    ]);
  });

  test('waktu berikutnya selalu setelah sekarang', () {
    // 24 Desember 2026 hari Kamis.
    DateTime next(int weekday, DateTime now) => nextOccurrence((
      habitName: '',
      weekday: weekday,
      minutes: 9 * 60 + 15,
    ), now: now);
    expect(
      next(4, DateTime(2026, 12, 24, 9, 14)),
      DateTime(2026, 12, 24, 9, 15),
    );
    expect(
      next(4, DateTime(2026, 12, 24, 9, 15)),
      DateTime(2026, 12, 31, 9, 15),
    );
    expect(next(5, DateTime(2026, 12, 24, 20)), DateTime(2026, 12, 25, 9, 15));
    expect(next(3, DateTime(2026, 12, 31, 20)), DateTime(2027, 1, 6, 9, 15));
  });
}
