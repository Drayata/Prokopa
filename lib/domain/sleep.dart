const minutesPerDay = 1440;
const _noon = 720;

/// Jam tidur dan bangun dalam menit sejak pukul 00.00.
typedef SleepTimes = ({int bed, int wake});

int sleepDuration({required int bed, required int wake}) =>
    (wake - bed) % minutesPerDay;

/// Dihitung sejak pukul 12.00 siang supaya jam tidur sebelum dan sesudah
/// tengah malam bisa dirata-ratakan. Null kalau tidak ada catatan.
({int duration, int bed, int wake})? averageSleep(Iterable<SleepTimes> nights) {
  if (nights.isEmpty) return null;
  var startSum = 0, durationSum = 0;
  for (final (:bed, :wake) in nights) {
    startSum += (bed - _noon) % minutesPerDay;
    durationSum += sleepDuration(bed: bed, wake: wake);
  }
  int clock(int sum) => ((sum / nights.length).round() + _noon) % minutesPerDay;
  return (
    duration: (durationSum / nights.length).round(),
    bed: clock(startSum),
    wake: clock(startSum + durationSum),
  );
}
