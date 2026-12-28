import 'dart:math';

const minutesPerDay = 1440;
const _noon = 720;

/// Jam tidur dan bangun dalam menit sejak pukul 00.00.
typedef SleepTimes = ({int bed, int wake});

int sleepDuration({required int bed, required int wake}) =>
    (wake - bed) % minutesPerDay;

/// Menit sejak pukul 12.00 siang, supaya tidur sebelum dan sesudah tengah malam
/// berurutan pada satu garis.
typedef SleepSpan = ({int start, int end});

SleepSpan sleepSpan(SleepTimes night) {
  final start = (night.bed - _noon) % minutesPerDay;
  return (
    start: start,
    end: start + sleepDuration(bed: night.bed, wake: night.wake),
  );
}

/// Kebalikan [SleepSpan]: menit sejak siang menjadi menit sejak pukul 00.00.
int clockFromNoon(int minutes) => (minutes + _noon) % minutesPerDay;

/// Null kalau tidak ada catatan.
({int duration, int bed, int wake})? averageSleep(Iterable<SleepTimes> nights) {
  if (nights.isEmpty) return null;
  var startSum = 0, endSum = 0;
  for (final (:start, :end) in nights.map(sleepSpan)) {
    startSum += start;
    endSum += end;
  }
  int mean(int sum) => (sum / nights.length).round();
  return (
    duration: mean(endSum - startSum),
    bed: clockFromNoon(mean(startSum)),
    wake: clockFromNoon(mean(endSum)),
  );
}

/// Minimal 22.00 sampai 08.00, melebar per 2 jam kalau ada tidur di luarnya.
SleepSpan sleepAxis(Iterable<SleepTimes> nights) {
  const step = 120;
  var start = 10 * 60, end = 20 * 60;
  for (final span in nights.map(sleepSpan)) {
    start = min(start, span.start ~/ step * step);
    end = max(end, (span.end / step).ceil() * step);
  }
  return (start: start, end: end);
}
