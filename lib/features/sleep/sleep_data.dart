import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/calendar_date.dart';
import '../../data/providers.dart';
import '../../domain/sleep.dart';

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
