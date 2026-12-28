import 'enums.dart';

/// Null kalau tidak ada mood yang dicatat.
Mood? averageMood(Iterable<Mood> moods) {
  if (moods.isEmpty) return null;
  final sum = moods.fold(0, (total, mood) => total + mood.index);
  return Mood.values[(sum / moods.length).round()];
}
