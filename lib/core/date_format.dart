import 'package:intl/intl.dart';

import 'calendar_date.dart';

/// Contoh: "Kamis, 24 Desember".
String formatWeekday(CalendarDate date) => _format('EEEE, d MMMM', date);

/// Contoh: "24 Desember".
String formatDay(CalendarDate date) => _format('d MMMM', date);

/// Contoh: "Desember 2026".
String formatMonth(CalendarDate date) => _format('MMMM y', date);

/// Contoh: "7j 04m".
String formatDuration(int minutes) =>
    '${minutes ~/ 60}j ${(minutes % 60).toString().padLeft(2, '0')}m';

String _format(String pattern, CalendarDate date) => DateFormat(
  pattern,
  'id_ID',
).format(DateTime(date.year, date.month, date.day));
