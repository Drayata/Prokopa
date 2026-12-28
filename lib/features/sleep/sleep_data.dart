import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calendar_date.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/sleep.dart';

extension SleepQualityView on SleepQuality {
  String get label => switch (this) {
    SleepQuality.restless => 'Gelisah',
    SleepQuality.fair => 'Cukup',
    SleepQuality.sound => 'Nyenyak',
  };
}

extension SleepTimesOf on Sleep {
  SleepTimes get times => (bed: bedMinutes, wake: wakeMinutes);
}

/// Durasi dalam menit untuk tanggal bangun. Null kalau tidak dicatat.
final sleepDurationProvider = Provider.autoDispose.family<int?, CalendarDate>((
  ref,
  wakeDate,
) {
  final night = ref
      .watch(sleepsProvider)
      .value
      ?.where((sleep) => sleep.wakeDate == wakeDate)
      .firstOrNull;
  return night == null
      ? null
      : sleepDuration(bed: night.bedMinutes, wake: night.wakeMinutes);
});

/// Isi grafik untuk beberapa hari terakhir.
class SleepRange {
  SleepRange(this.nights)
    : average = averageSleep(nights.map((n) => n.times).nonNulls),
      axis = sleepAxis(nights.map((n) => n.times).nonNulls);

  /// Terlama lebih dulu, satu per tanggal bangun. Null kalau tidak dicatat.
  final List<({CalendarDate wakeDate, SleepTimes? times})> nights;
  final ({int duration, int bed, int wake})? average;
  final SleepSpan axis;

  int get recorded => nights.where((night) => night.times != null).length;
}

/// Parameternya jumlah hari, berakhir hari ini.
final sleepRangeProvider = Provider.autoDispose.family<SleepRange, int>((
  ref,
  days,
) {
  final today = ref.watch(todayProvider);
  final byDate = {
    for (final sleep in ref.watch(sleepsProvider).value ?? const <Sleep>[])
      sleep.wakeDate: sleep.times,
  };
  return SleepRange([
    for (var back = days - 1; back >= 0; back--)
      (wakeDate: today.addDays(-back), times: byDate[today.addDays(-back)]),
  ]);
});
