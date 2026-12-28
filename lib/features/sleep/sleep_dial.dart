import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/date_format.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../domain/sleep.dart';

const _size = 280.0;
const _center = Offset(_size / 2, _size / 2);
const _ringRadius = 118.0;
const _step = 5;

/// Jarak sentuh dari pusat pegangan, lebih lebar dari gambarnya.
const _touchRadius = 28.0;

// Ikon di pegangan, berpusat di 0,0. Dari `design/sumber/CatatTidur.dc.html`.
final _moon = parseSvgPath(
  'M6.500 2.200A6.800 6.800 0 1 1-2.200-6.500 5.500 5.500 0 0 0 6.500 2.200z',
);
final _sun = parseSvgPath(
  'M0-8v1.500M0 6.500V8M-8 0h1.500M6.500 0H8M-5.600-5.600l1 1M4.600 4.600l1 1'
  'M-5.600 5.600l1-1M4.600-4.600l1-1',
)..addOval(Rect.fromCircle(center: Offset.zero, radius: 3.4));

double _angle(int minutes) => minutes / minutesPerDay * 2 * pi - pi / 2;

Offset _at(int minutes, double radius) =>
    _center + Offset.fromDirection(_angle(minutes), radius);

/// Kebalikan [_angle] untuk satu titik di lingkaran. Bisa negatif.
double _minutesAt(Offset position) =>
    ((position - _center).direction + pi / 2) / (2 * pi) * minutesPerDay;

/// Lingkaran 24 jam: pukul 00 di atas, pukul 12 di bawah. Pegangan bulan dan
/// matahari digeser untuk mengubah jam per 5 menit.
class SleepDial extends StatefulWidget {
  const SleepDial({
    super.key,
    required this.times,
    required this.onBedChanged,
    required this.onWakeChanged,
  });

  final SleepTimes times;
  final ValueChanged<int> onBedChanged;
  final ValueChanged<int> onWakeChanged;

  @override
  State<SleepDial> createState() => _SleepDialState();
}

class _SleepDialState extends State<SleepDial> {
  /// Pegangan yang sedang digeser. Null kalau tidak ada.
  bool? _draggingWake;

  /// Selisih jari dari pusat pegangan, supaya pegangan tidak melompat.
  var _grabOffset = 0.0;

  bool _isOnHandle(Offset position) =>
      _draggingWake == null &&
      min(_distance(position, wake: false), _distance(position, wake: true)) <=
          _touchRadius;

  int _minutes({required bool wake}) =>
      wake ? widget.times.wake : widget.times.bed;

  double _distance(Offset position, {required bool wake}) =>
      (position - _at(_minutes(wake: wake), _ringRadius)).distance;

  void _start(DragStartDetails details) {
    final position = details.localPosition;
    final wake =
        _distance(position, wake: true) <= _distance(position, wake: false);
    _draggingWake = wake;
    _grabOffset = _minutesAt(position) - _minutes(wake: wake);
  }

  void _update(DragUpdateDetails details) {
    final wake = _draggingWake;
    if (wake == null) return;
    final raw = _minutesAt(details.localPosition) - _grabOffset;
    _change((raw / _step).round() * _step % minutesPerDay, wake: wake);
  }

  void _change(int minutes, {required bool wake}) {
    // Jam tidur dan bangun tidak boleh sama.
    if (minutes == _minutes(wake: true) || minutes == _minutes(wake: false)) {
      return;
    }
    (wake ? widget.onWakeChanged : widget.onBedChanged)(minutes);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (:bed, :wake) = widget.times;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: RawGestureDetector(
        excludeFromSemantics: true,
        gestures: {
          _HandleDragRecognizer:
              GestureRecognizerFactoryWithHandlers<_HandleDragRecognizer>(
                () => _HandleDragRecognizer(_isOnHandle),
                (recognizer) => recognizer
                  ..dragStartBehavior = DragStartBehavior.down
                  ..onStart = _start
                  ..onUpdate = _update
                  ..onEnd = ((_) => _draggingWake = null)
                  ..onCancel = (() => _draggingWake = null),
              ),
        },
        child: CustomPaint(
          painter: _DialPainter(
            widget.times,
            text.bodyMedium!.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
          child: SizedBox.square(
            dimension: _size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 112,
                  height: 60,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      children: [
                        Text(
                          formatDuration(sleepDuration(bed: bed, wake: wake)),
                          style: text.headlineLarge,
                        ),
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
                _handleSemantics('Geser mulai tidur', wake: false),
                _handleSemantics('Geser bangun', wake: true),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Pegangan digambar di kanvas, jadi pembaca layar perlu simpul sendiri.
  Widget _handleSemantics(String label, {required bool wake}) {
    final minutes = _minutes(wake: wake);
    int shifted(int change) => (minutes + change) % minutesPerDay;
    return Positioned.fromRect(
      rect: Rect.fromCircle(
        center: _at(minutes, _ringRadius),
        radius: _touchRadius,
      ),
      child: Semantics(
        container: true,
        slider: true,
        label: label,
        value: formatClock(minutes),
        increasedValue: formatClock(shifted(_step)),
        decreasedValue: formatClock(shifted(-_step)),
        onIncrease: () => _change(shifted(_step), wake: wake),
        onDecrease: () => _change(shifted(-_step), wake: wake),
      ),
    );
  }
}

/// Langsung menang kalau sentuhan mulai di pegangan, supaya halaman tidak ikut
/// tergulir. Sentuhan di tempat lain dibiarkan untuk menggulir.
class _HandleDragRecognizer extends PanGestureRecognizer {
  _HandleDragRecognizer(this.isOnHandle);

  final bool Function(Offset position) isOnHandle;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      isOnHandle(event.localPosition) && super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.times, this.labelStyle);

  final SleepTimes times;
  final TextStyle labelStyle;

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
