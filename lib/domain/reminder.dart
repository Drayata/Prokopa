import '../core/calendar_date.dart';
import 'habit_history.dart';

/// Satu pengingat mingguan. [weekday] Senin 1 sampai Minggu 7, [minutes] sejak
/// pukul 00.00.
typedef Reminder = ({String habitName, int weekday, int minutes});

/// Satu pengingat untuk tiap hari di jadwal yang berlaku pada [today]. Habit
/// yang diarsipkan berjadwal 0, jadi tidak menghasilkan apa pun.
List<Reminder> planReminders(
  Iterable<({String name, int? minutes, HabitHistory history})> habits, {
  required CalendarDate today,
}) => [
  for (final (:name, :minutes, :history) in habits)
    if (minutes != null)
      for (var weekday = 1; weekday <= 7; weekday++)
        if ((history.weekdaysOn(today) ?? 0) & (1 << (weekday - 1)) != 0)
          (habitName: name, weekday: weekday, minutes: minutes),
];

/// Waktu lokal berikutnya setelah [now].
DateTime nextOccurrence(Reminder reminder, {required DateTime now}) {
  var days = (reminder.weekday - now.weekday) % 7;
  DateTime at(int days) => DateTime(
    now.year,
    now.month,
    now.day + days,
    reminder.minutes ~/ 60,
    reminder.minutes % 60,
  );
  if (!at(days).isAfter(now)) days += 7;
  return at(days);
}
