import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/domain/sleep.dart';

int _at(int hour, int minute) => hour * 60 + minute;

void main() {
  test('durasi melewati tengah malam', () {
    expect(sleepDuration(bed: _at(23, 40), wake: _at(6, 10)), 390);
    expect(sleepDuration(bed: _at(0, 20), wake: _at(7, 20)), 420);
  });

  test('rata-rata contoh SPEC', () {
    final average = averageSleep([
      (bed: _at(23, 40), wake: _at(6, 10)),
      (bed: _at(0, 20), wake: _at(7, 20)),
      (bed: _at(0, 10), wake: _at(8, 0)),
      (bed: _at(23, 0), wake: _at(6, 0)),
      (bed: _at(23, 30), wake: _at(5, 50)),
      (bed: _at(22, 50), wake: _at(6, 20)),
      (bed: _at(23, 10), wake: _at(6, 25)),
    ])!;
    expect(average.duration, 7 * 60 + 4);
    expect(average.bed, _at(23, 31));
    expect(average.wake, _at(6, 35));
  });

  test('tanpa catatan tidak ada rata-rata', () {
    expect(averageSleep([]), isNull);
  });

  group('sumbu grafik', () {
    ({int from, int to}) axis(List<SleepTimes> nights) {
      final (:start, :end) = sleepAxis(nights);
      return (from: clockFromNoon(start), to: clockFromNoon(end));
    }

    test('minimal 22.00 sampai 08.00', () {
      expect(axis([]), (from: _at(22, 0), to: _at(8, 0)));
      expect(axis([(bed: _at(23, 0), wake: _at(6, 0))]), (
        from: _at(22, 0),
        to: _at(8, 0),
      ));
      expect(axis([(bed: _at(22, 0), wake: _at(8, 0))]), (
        from: _at(22, 0),
        to: _at(8, 0),
      ));
    });

    test('melebar per 2 jam', () {
      expect(axis([(bed: _at(21, 55), wake: _at(8, 5))]), (
        from: _at(20, 0),
        to: _at(10, 0),
      ));
      expect(axis([(bed: _at(3, 0), wake: _at(12, 30))]), (
        from: _at(22, 0),
        to: _at(14, 0),
      ));
    });
  });

  test('posisi tidur dihitung sejak siang', () {
    expect(sleepSpan((bed: _at(23, 40), wake: _at(6, 10))), (
      start: 700,
      end: 1090,
    ));
    expect(sleepSpan((bed: _at(0, 20), wake: _at(7, 20))), (
      start: 740,
      end: 1160,
    ));
  });
}
