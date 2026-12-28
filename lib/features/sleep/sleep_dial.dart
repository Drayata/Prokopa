import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/date_format.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../domain/sleep.dart';

const _size = 280.0;
const _center = Offset(_size / 2, _size / 2);
const _ringRadius = 118.0;

// Ikon di pegangan, berpusat di 0,0. Dari `design/sumber/CatatTidur.dc.html`.
final _moon = parseSvgPath(
  'M6.500 2.200A6.800 6.800 0 1 1-2.200-6.500 5.500 5.500 0 0 0 6.500 2.200z',
);
final _sun = parseSvgPath(
  'M0-8v1.500M0 6.500V8M-8 0h1.500M6.500 0H8M-5.600-5.600l1 1M4.600 4.600l1 1'
  'M-5.600 5.600l1-1M4.600-4.600l1-1',
)..addOval(Rect.fromCircle(center: Offset.zero, radius: 3.4));

/// Lingkaran 24 jam: pukul 00 di atas, pukul 12 di bawah.
class SleepDial extends StatelessWidget {
  const SleepDial({super.key, required this.times});

  final SleepTimes times;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (:bed, :wake) = times;
    final duration = formatDuration(sleepDuration(bed: bed, wake: wake));
    return Semantics(
      image: true,
      label:
          'Tidur dari ${formatClock(bed)} sampai ${formatClock(wake)}, '
          '$duration',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: CustomPaint(
          size: const Size.square(_size),
          painter: _DialPainter(
            times,
            text.bodyMedium!.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
          child: SizedBox.square(
            dimension: _size,
            child: Center(
              child: SizedBox(
                width: 112,
                height: 60,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(duration, style: text.headlineLarge),
                      Text(
                        'target 8 jam',
                        style: text.bodyMedium!.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.times, this.labelStyle);

  final SleepTimes times;
  final TextStyle labelStyle;

  static double _angle(int minutes) =>
      minutes / minutesPerDay * 2 * pi - pi / 2;

  static Offset _at(int minutes, double radius) =>
      _center + Offset.fromDirection(_angle(minutes), radius);

  @override
  void paint(Canvas canvas, Size size) {
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas
      ..drawCircle(_center, _ringRadius, stroke(AppColors.card, 38))
      ..drawCircle(_center, 138.5, stroke(AppColors.optionBorder, 1));
    for (var hour = 0; hour < 24; hour++) {
      canvas.drawLine(
        _at(hour * 60, 89.5),
        _at(hour * 60, 94.5),
        stroke(AppColors.dialTick, 1.5)..strokeCap = StrokeCap.butt,
      );
    }
    for (final hour in const [0, 6, 12, 18]) {
      final label = TextPainter(
        text: TextSpan(
          text: hour.toString().padLeft(2, '0'),
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, _at(hour * 60, 70) - label.size.center(Offset.zero));
    }

    final (:bed, :wake) = times;
    final duration = sleepDuration(bed: bed, wake: wake);
    if (duration > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: _center, radius: _ringRadius),
        _angle(bed),
        duration / minutesPerDay * 2 * pi,
        false,
        stroke(AppColors.dialArc, 34),
      );
    }

    void handle(int minutes, Color color, Path icon, Color iconColor) {
      final position = _at(minutes, _ringRadius);
      canvas
        ..drawCircle(position, 15, Paint()..color = color)
        ..drawPath(icon.shift(position), stroke(iconColor, 1.9));
    }

    handle(bed, AppColors.text, _moon, AppColors.dialMoon);
    handle(wake, AppColors.dialWake, _sun, AppColors.dialSun);
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) =>
      times != oldDelegate.times || labelStyle != oldDelegate.labelStyle;
}
