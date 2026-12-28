import 'package:intl/intl.dart';

import 'calendar_date.dart';

/// Contoh: "Kamis, 24 Desember".
String formatWeekday(CalendarDate date) => _format('EEEE, d MMMM', date);

/// Contoh: "24 Desember".
String formatDay(CalendarDate date) => _format('d MMMM', date);

/// Contoh: "24 Desember", ditambah tahun kalau bukan tahun ini.
String formatPastDay(CalendarDate date, {required CalendarDate today}) =>
    _format(date.year == today.year ? 'd MMMM' : 'd MMMM y', date);

/// Contoh: "24 Des".
String formatShortDay(CalendarDate date) => _format('d MMM', date);

/// Contoh: "Kam".
String formatShortWeekday(CalendarDate date) => _format('EEE', date);

/// Contoh: "21.40".
String formatTime(DateTime time) => DateFormat('HH.mm').format(time);

/// Contoh: "18–24 Desember", atau "25 Nov – 24 Des" kalau beda bulan.
String formatDayRange(CalendarDate from, CalendarDate to) =>
    from.firstOfMonth == to.firstOfMonth
    ? '${from.day}–${formatDay(to)}'
    : '${formatShortDay(from)} – ${formatShortDay(to)}';

/// Menit sejak pukul 00.00. Contoh: "06.25".
String formatClock(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}.'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// Contoh: "Desember 2026".
String formatMonth(CalendarDate date) => _format('MMMM y', date);

/// Contoh: "7j 04m".
String formatDuration(int minutes) =>
    '${minutes ~/ 60}j ${(minutes % 60).toString().padLeft(2, '0')}m';

String _format(String pattern, CalendarDate date) => DateFormat(
  pattern,
  'id_ID',
).format(DateTime(date.year, date.month, date.day));
