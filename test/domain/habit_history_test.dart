import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/domain/habit_history.dart';

const _monWedFri = 1 | 4 | 16;

CalendarDate _dec(int day) => CalendarDate(2026, 12, day);

HabitHistory _history(Map<int, int> schedules, Iterable<int> done) =>
    HabitHistory(
      schedules: {
        for (final MapEntry(:key, :value) in schedules.entries)
          _dec(key): value,
      },
      doneDates: {for (final day in done) _dec(day)},
    );

List<int> _days(int from, int to) => [for (var d = from; d <= to; d++) d];

void main() {
  final today = _dec(24);

  group('streak', () {
    final cases =
        <String, (Map<int, int> schedules, List<int> done, int expected)>{
          'setiap hari, dicentang 14–24': ({1: everyDay}, _days(14, 24), 11),
          'dicentang 20–23, hari ini belum': ({1: everyDay}, _days(20, 23), 4),
          'dicentang 21–22, kemarin belum': ({1: everyDay}, [21, 22], 0),
          'kemarin dicentang susulan': ({1: everyDay}, [21, 22, 23], 3),
          'Sen Rab Jum, 16 belum': ({1: _monWedFri}, [18, 21, 23], 3),
          'Sen Rab Jum, 21 belum': ({1: _monWedFri}, [18, 23], 1),
          'jadwal berubah 21 Des': (
            {1: _monWedFri, 21: everyDay},
            [16, 18, 21, 22, 23, 24],
            6,
          ),
          'diarsipkan 11 Des, dipulihkan 23 Des': (
            {1: everyDay, 11: 0, 23: everyDay},
            [..._days(1, 10), 23],
            11,
          ),
          'dibuat hari ini, belum dicentang': ({24: everyDay}, [], 0),
        };
    for (final MapEntry(key: name, value: (schedules, done, expected))
        in cases.entries) {
      test(name, () {
        expect(
          _history(schedules, done).streak(reference: today, today: today),
          expected,
        );
      });
    }

    test('tanggal acuan kemarin, 20 belum', () {
      expect(
        _history({
          1: everyDay,
        }, _days(21, 23)).streak(reference: _dec(23), today: today),
        3,
      );
    });

    test('tanggal acuan kemarin tidak mendapat kelonggaran hari ini', () {
      expect(
        _history({
          1: everyDay,
        }, _days(20, 22)).streak(reference: _dec(23), today: today),
        0,
      );
    });

    test('centang di luar jadwal menambah hitungan', () {
      expect(
        _history(
          {1: _monWedFri},
          [21, 22, 23],
        ).streak(reference: today, today: today),
        3,
      );
    });
  });

  test('tingkat api naik pada 2, 4, 7, dan 30', () {
    expect([0, 1, 2, 3, 4, 6, 7, 29, 30, 100].map(flameLevel), [
      0,
      0,
      1,
      1,
      2,
      2,
      3,
      3,
      4,
      4,
    ]);
  });

  group('persentase dan tingkat warna', () {
    for (final (done, counted, percent, level) in [
      (3, 5, 60, 3),
      (1, 5, 20, 1),
      (1, 3, 33, 2),
      (4, 5, 80, 4),
      (2, 3, 67, 4),
      (5, 5, 100, 5),
      (0, 4, 0, 0),
      (2, 5, 40, 2),
      (0, 0, null, null),
    ]) {
      test('$done dari $counted', () {
        final tally = Tally(done: done, counted: counted);
        expect(tally.percent, percent);
        expect(tally.level, level);
      });
    }
  });

  test('habit yang dicentang di luar jadwal ikut dihitung', () {
    final habits = [
      _history({1: everyDay}, [24]),
      _history({1: everyDay}, [24]),
      _history({1: everyDay}, []),
      _history({1: everyDay}, []),
      _history({1: _monWedFri}, [24]),
      _history({1: _monWedFri}, []),
    ];
    final tally = dailyTally(habits, today);
    expect((tally.done, tally.counted, tally.level), (3, 5, 3));
  });

  group('per habit dalam sebulan', () {
    test('bulan berjalan dihitung sampai hari ini', () {
      final tally = _history({
        1: everyDay,
      }, _days(1, 22)).monthTally(2026, 12, today: today);
      expect((tally.done, tally.counted), (22, 24));
    });

    test('masa arsip dan masa sebelum dibuat tidak dihitung', () {
      final tally = _history({
        5: everyDay,
        11: 0,
      }, _days(5, 8)).monthTally(2026, 12, today: today);
      expect((tally.done, tally.counted), (4, 6));
    });

    test('bulan lalu dihitung penuh, bulan depan kosong', () {
      final history = HabitHistory(
        schedules: {CalendarDate(2026, 11, 1): everyDay},
        doneDates: {CalendarDate(2026, 11, 30), _dec(1)},
      );
      final november = history.monthTally(2026, 11, today: today);
      expect((november.done, november.counted), (1, 30));
      expect(history.monthTally(2027, 1, today: today).counted, 0);
    });
  });
}
