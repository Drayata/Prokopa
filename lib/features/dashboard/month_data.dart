import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calendar_date.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../data/habit_repository.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/habit_history.dart';
import '../../domain/mood.dart';

/// Isi kartu bulanan untuk satu bulan.
class MonthData {
  const MonthData({
    required this.days,
    required this.moods,
    required this.averageMood,
    required this.habits,
  });

  /// Tanggal 1 sampai hari terakhir yang sudah lewat, termasuk hari ini.
  final List<Tally> days;

  /// Kunci berupa tanggal 1 sampai 31. Hari tanpa mood tidak ada di sini.
  final Map<int, Mood> moods;
  final Mood? averageMood;
  final List<({String name, Tally tally})> habits;
}

/// Bulan pertama yang punya data. Null kalau belum ada habit dan jurnal.
final firstMonthProvider = Provider<CalendarDate?>((ref) {
  final dates = [
    for (final item
        in ref.watch(habitsProvider).value ?? const <HabitWithHistory>[])
      item.habit.createdOn,
    for (final journal
        in ref.watch(journalsProvider).value ?? const <Journal>[])
      journal.date,
  ];
  if (dates.isEmpty) return null;
  return dates.reduce((a, b) => a.isBefore(b) ? a : b).firstOfMonth;
});

/// Parameternya tanggal 1 pada bulan yang dipilih.
final monthDataProvider = Provider.autoDispose.family<MonthData, CalendarDate>((
  ref,
  month,
) {
  final today = ref.watch(todayProvider);
  final habits = ref.watch(habitsProvider).value ?? const <HabitWithHistory>[];
  final histories = [for (final item in habits) item.history];
  final moods = {
    for (final journal
        in ref.watch(journalsProvider).value ?? const <Journal>[])
      if (journal.date.firstOfMonth == month && journal.mood != null)
        journal.date.day: journal.mood!,
  };
  return MonthData(
    days: [
      for (
        var date = month;
        date.month == month.month && !date.isAfter(today);
        date = date.addDays(1)
      )
        dailyTally(histories, date),
    ],
    moods: moods,
    averageMood: averageMood(moods.values),
    habits: [
      for (final (:habit, :history) in habits)
        if (history.monthTally(month.year, month.month, today: today)
            case final tally when tally.counted > 0)
          (name: habit.name, tally: tally),
    ],
  );
});
