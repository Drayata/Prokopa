import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/domain/enums.dart';
import 'package:prokopa/domain/mood.dart';
import 'package:prokopa/features/dashboard/greeting.dart';

void main() {
  test('sapaan mengikuti jam', () {
    for (final (from, to, text) in [
      (4, 10, 'Selamat pagi'),
      (11, 14, 'Selamat siang'),
      (15, 17, 'Selamat sore'),
      (18, 23, 'Selamat malam'),
      (0, 3, 'Selamat malam'),
    ]) {
      for (var hour = from; hour <= to; hour++) {
        expect(greeting(hour), text, reason: 'jam $hour');
      }
    }
  });

  test('rata-rata mood', () {
    expect(averageMood([]), isNull);
    expect(averageMood([Mood.heavy, Mood.happy]), Mood.neutral);
    expect(averageMood([Mood.good, Mood.good, Mood.happy]), Mood.good);
  });
}
