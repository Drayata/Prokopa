import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/core/calendar_date.dart';

void main() {
  test('mengambil tanggal lokal, bukan UTC', () {
    expect(
      CalendarDate.fromDateTime(DateTime(2026, 12, 24, 0, 1)),
      CalendarDate(2026, 12, 24),
    );
    expect(
      CalendarDate.fromDateTime(DateTime(2026, 12, 24, 23, 59)),
      CalendarDate(2026, 12, 24),
    );
  });

  test('teks bolak-balik dan melewati batas bulan, tahun, kabisat', () {
    expect(CalendarDate.parse('2026-12-24').toString(), '2026-12-24');
    expect(CalendarDate(2026, 12, 31).addDays(1).toString(), '2027-01-01');
    expect(CalendarDate(2028, 3, 1).addDays(-1).toString(), '2028-02-29');
  });

  test('menolak teks yang bukan tanggal', () {
    for (final text in [
      '',
      '2026-1-2',
      '2026-02-30',
      '2026-13-01',
      '2026-12-24T00:00:00Z',
      ' 2026-12-24',
    ]) {
      expect(() => CalendarDate.parse(text), throwsFormatException);
    }
  });

  test('urutan dan nama hari', () {
    final thursday = CalendarDate(2026, 12, 24);
    expect(thursday.weekday, DateTime.thursday);
    expect(thursday.isBefore(thursday.addDays(1)), isTrue);
    expect(thursday.isAfter(thursday), isFalse);
  });
}
