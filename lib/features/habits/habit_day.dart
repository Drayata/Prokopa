import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calendar_date.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../domain/habit_history.dart';

enum HabitTab { yesterday, today }

typedef HabitRowData = ({Habit habit, bool done, int streak, bool isDaily});

/// Isi halaman Habit pada satu tanggal.
class HabitDay {
  const HabitDay({required this.date, required this.rows, required this.tally});

  final CalendarDate date;

  /// Habit yang terjadwal, ditambah yang sudah dicentang di luar jadwal.
  final List<HabitRowData> rows;
  final Tally tally;

  int get missing => tally.counted - tally.done;
}

/// Tab yang terbuka di halaman Habit. Dashboard juga mengubahnya.
final habitTabProvider = NotifierProvider<HabitTabNotifier, HabitTab>(
  HabitTabNotifier.new,
);

class HabitTabNotifier extends Notifier<HabitTab> {
  @override
  HabitTab build() => HabitTab.today;

  void select(HabitTab tab) => state = tab;
}

final habitDayProvider = Provider.family<AsyncValue<HabitDay>, HabitTab>((
  ref,
  tab,
) {
  final today = ref.watch(todayProvider);
  final date = tab == HabitTab.today ? today : today.addDays(-1);
  return ref
      .watch(habitsProvider)
      .whenData(
        (habits) => HabitDay(
          date: date,
          rows: [
            for (final (:habit, :history) in habits)
              if (history.isCounted(date))
                (
                  habit: habit,
                  done: history.isDone(date),
                  streak: history.streak(reference: date, today: today),
                  isDaily: history.weekdaysOn(today) == everyDay,
                ),
          ],
          tally: dailyTally(habits.map((h) => h.history), date),
        ),
      );
});

/// Hasil habit pada tanggal mana pun.
final habitTallyProvider = Provider.autoDispose.family<Tally?, CalendarDate>(
  (ref, date) => switch (ref.watch(habitsProvider).value) {
    null => null,
    final habits => dailyTally(habits.map((h) => h.history), date),
  },
);
