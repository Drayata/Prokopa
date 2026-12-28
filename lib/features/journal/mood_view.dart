import 'package:flutter/widgets.dart';

import '../../core/widgets/stroke_icon.dart';
import '../../domain/enums.dart';

extension MoodView on Mood {
  String get label => switch (this) {
    Mood.heavy => 'Berat',
    Mood.sluggish => 'Lesu',
    Mood.neutral => 'Biasa',
    Mood.good => 'Baik',
    Mood.happy => 'Senang',
  };

  /// Bentuk mulut dari `design/sumber/TulisJurnal.dc.html`.
  String get _mouth => switch (this) {
    Mood.heavy => 'M8 16.800q4-4.500 8 0',
    Mood.sluggish => 'M8.500 16q3.500-2.200 7 0',
    Mood.neutral => 'M8.500 15.200h7',
    Mood.good => 'M8.500 14.500q3.500 2.800 7 0',
    Mood.happy => 'M8 13.800q4 5.500 8 0',
  };
}

class MoodFace extends StatelessWidget {
  const MoodFace(this.mood, {super.key, required this.color, this.size = 18});

  final Mood mood;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        StrokeIcon(
          'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z${mood._mouth}',
          color: color,
          size: size,
          strokeWidth: 1.8,
        ),
        StrokeIcon(
          'M9 10v.01M15 10v.01',
          color: color,
          size: size,
          strokeWidth: 2.6,
        ),
      ],
    );
  }
}
