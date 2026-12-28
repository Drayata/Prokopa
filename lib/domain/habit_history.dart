import '../core/calendar_date.dart';

/// Bitmask jadwal: Senin 1, Selasa 2, sampai Minggu 64.
const everyDay = 127;

const habitNameMaxLength = 40;

/// Riwayat satu habit: jadwal per tanggal mulai berlaku dan tanggal selesai.
class HabitHistory {
  HabitHistory({
    required Map<CalendarDate, int> schedules,
    required this.doneDates,
  }) : _schedules = [
         for (final MapEntry(:key, :value) in schedules.entries)
           (from: key, weekdays: value),
       ]..sort((a, b) => b.from.compareTo(a.from));

  /// Terbaru lebih dulu.
  final List<({CalendarDate from, int weekdays})> _schedules;
  final Set<CalendarDate> doneDates;

  /// Null kalau habit belum ada pada tanggal itu.
  int? weekdaysOn(CalendarDate date) {
    for (final schedule in _schedules) {
      if (!schedule.from.isAfter(date)) return schedule.weekdays;
    }
    return null;
  }

  bool isScheduled(CalendarDate date) =>
      (weekdaysOn(date) ?? 0) & (1 << (date.weekday - 1)) != 0;

  bool isDone(CalendarDate date) => doneDates.contains(date);

  bool isCounted(CalendarDate date) => isScheduled(date) || isDone(date);

  int streak({required CalendarDate reference, required CalendarDate today}) {
    if (_schedules.isEmpty) return 0;
    final first = _schedules.last.from;
    var count = 0;
    for (var date = reference; !date.isBefore(first); date = date.addDays(-1)) {
      if (isDone(date)) {
        count++;
      } else if (isScheduled(date) && date != today) {
        break;
      }
    }
    return count;
  }

  /// Untuk bulan berjalan, dihitung sampai [today].
  Tally monthTally(int year, int month, {required CalendarDate today}) {
    var done = 0, counted = 0;
    for (
      var date = CalendarDate(year, month, 1);
      date.month == month && !date.isAfter(today);
      date = date.addDays(1)
    ) {
      if (isDone(date)) done++;
      if (isCounted(date)) counted++;
    }
    return Tally(done: done, counted: counted);
  }
}

Tally dailyTally(Iterable<HabitHistory> habits, CalendarDate date) => Tally(
  done: habits.where((habit) => habit.isDone(date)).length,
  counted: habits.where((habit) => habit.isCounted(date)).length,
);

class Tally {
  const Tally({required this.done, required this.counted});

  final int done;
  final int counted;

  /// Null kalau tidak ada yang dihitung: tampil netral, bukan 0%.
  int? get percent => counted == 0 ? null : (done * 100 / counted).round();

  /// Tingkat warna kalender 0 sampai 5. Dibandingkan dengan bilangan bulat
  /// supaya tidak salah karena pembulatan.
  int? get level {
    if (counted == 0) return null;
    if (done == 0) return 0;
    if (done == counted) return 5;
    if (done * 100 <= counted * 20) return 1;
    if (done * 100 <= counted * 40) return 2;
    if (done * 100 <= counted * 60) return 3;
    return 4;
  }
}

/// Tingkat api streak, 0 berarti tidak tampil.
int flameLevel(int streak) => switch (streak) {
  >= 30 => 4,
  >= 7 => 3,
  >= 4 => 2,
  >= 2 => 1,
  _ => 0,
};
