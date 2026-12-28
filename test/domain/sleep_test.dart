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
}
