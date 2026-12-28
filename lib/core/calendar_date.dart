/// Tanggal kalender lokal tanpa jam dan zona waktu.
class CalendarDate implements Comparable<CalendarDate> {
  CalendarDate(int year, int month, int day)
    : this._(DateTime.utc(year, month, day));

  CalendarDate.fromDateTime(DateTime local)
    : this(local.year, local.month, local.day);

  /// Hanya menerima `YYYY-MM-DD` yang benar-benar ada di kalender.
  factory CalendarDate.parse(String text) {
    final match = _pattern.firstMatch(text);
    if (match != null) {
      final date = CalendarDate(
        int.parse(match[1]!),
        int.parse(match[2]!),
        int.parse(match[3]!),
      );
      if (date.toString() == text) return date;
    }
    throw FormatException('Bukan tanggal YYYY-MM-DD', text);
  }

  const CalendarDate._(this._utc);

  static final _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  // UTC hanya untuk berhitung, supaya pergantian jam musim panas tidak
  // menggeser tanggal.
  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// Senin 1 sampai Minggu 7.
  int get weekday => _utc.weekday;

  int get daysInMonth => CalendarDate(year, month + 1, 0).day;

  CalendarDate get firstOfMonth => CalendarDate(year, month, 1);

  /// Hanya untuk tanggal 1, supaya tidak melompati bulan yang lebih pendek.
  CalendarDate addMonths(int months) {
    assert(day == 1);
    return CalendarDate(year, month + months, 1);
  }

  CalendarDate addDays(int days) => CalendarDate(year, month, day + days);

  bool isBefore(CalendarDate other) => compareTo(other) < 0;
  bool isAfter(CalendarDate other) => compareTo(other) > 0;

  @override
  int compareTo(CalendarDate other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is CalendarDate && _utc == other._utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => _utc.toIso8601String().substring(0, 10);
}
