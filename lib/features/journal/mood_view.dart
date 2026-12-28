import '../../domain/enums.dart';

extension MoodView on Mood {
  String get label => switch (this) {
    Mood.heavy => 'Berat',
    Mood.sluggish => 'Lesu',
    Mood.neutral => 'Biasa',
    Mood.good => 'Baik',
    Mood.happy => 'Senang',
  };
}
