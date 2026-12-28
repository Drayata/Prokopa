import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/widgets/stroke_icon.dart';

// Path dari `design/sumber/DaftarHabit.dc.html`, viewBox 32 × 36.
const _smallBody =
    'M16 6c1 5 8 8 8 16a8 8 0 0 1-16 0c0-4 2-6 3-9 1 2 2 3 3 3 1-3 1-7 2-10z';
const _smallCore = 'M16 17c.5 3 4 4 4 8a4 4 0 0 1-8 0c0-4 3.5-5 4-8z';
const _bigBody =
    'M16 2c1 6 5 7 6 12 1.5-1 2-3 2-5 3 4 4 8 4 12a12 12 0 0 1-24 0'
    'c0-5 2-8 4-11 0 3 1 4 2 5 1-5 5-7 6-13z';
const _bigCore = 'M16 13c1 5 6 6 6 12a6 6 0 0 1-12 0c0-6 5-7 6-12z';
const _heart = 'M16 21c.5 3 3 3 3 6a3 3 0 0 1-6 0c0-3 2.5-3 3-6z';
const _sparks = 'M5 6h.01M27 3h.01';

/// Api streak tingkat 1 sampai 4.
class Flame extends StatelessWidget {
  const Flame({super.key, required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final width = const [24.0, 30.0, 30.0, 36.0][level - 1];
    return SizedBox(
      width: 22,
      height: 44,
      child: OverflowBox(
        minWidth: 0,
        minHeight: 0,
        maxWidth: 36,
        child: CustomPaint(
          size: Size(width, width * 36 / 32),
          painter: _FlamePainter(level),
        ),
      ),
    );
  }
}

class _FlamePainter extends CustomPainter {
  _FlamePainter(this.level);

  final int level;

  @override
  void paint(Canvas canvas, Size size) {
    final (:outer, :inner, :glow) = AppColors.flames[level - 1];
    final isBig = level >= 3;
    final body = parseSvgPath(isBig ? _bigBody : _smallBody);
    canvas.scale(size.width / 32);
    if (glow != null) {
      canvas.drawPath(
        body,
        Paint()
          ..color = glow
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            level == 4 ? 4 : 2.5,
          ),
      );
    }
    canvas.drawPath(body, Paint()..color = outer);
    canvas.drawPath(
      parseSvgPath(isBig ? _bigCore : _smallCore),
      Paint()..color = inner,
    );
    if (level < 4) return;
    canvas.drawPath(
      parseSvgPath(_heart),
      Paint()..color = AppColors.flameHeart,
    );
    canvas.drawPath(
      parseSvgPath(_sparks),
      Paint()
        ..color = AppColors.flameSpark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_FlamePainter oldDelegate) => level != oldDelegate.level;
}
