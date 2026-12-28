import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/widgets/stroke_icon.dart';

// Gambar dari `design/sumber/Main.dc.html`, viewBox 312 × 184. Warnanya bagian
// dari ilustrasi, bukan warna tema.
const _viewWidth = 312.0;
const _viewHeight = 184.0;
const _arcBounds = Rect.fromLTRB(38, 30, 274, 222);

final _land = [
  (
    parseSvgPath(
      'M0 112L34 92L62 106L104 78L146 108L178 94L214 112L254 84L312 116V184'
      'H0Z',
    ),
    const Color(0xFF40584A),
  ),
  (
    parseSvgPath(
      'M0 124C50 108 104 112 156 122C208 132 262 112 312 122V184H0Z',
    ),
    const Color(0xFF2B4133),
  ),
  (
    parseSvgPath(
      'M168 124C176 132 206 134 196 144C184 156 140 156 150 184H214'
      'C196 166 226 154 222 142C218 131 184 132 172 124Z',
    ),
    const Color(0xFFC9B67F),
  ),
  (
    parseSvgPath('M0 142C44 128 96 134 140 152C158 160 160 172 156 184H0Z'),
    const Color(0xFF17251C),
  ),
  (
    parseSvgPath(
      'M312 138C276 134 238 146 224 160C216 168 216 176 218 184H312Z',
    ),
    const Color(0xFF1D2E23),
  ),
  (
    parseSvgPath('M270 142l7-22 7 22zM286 146l9-30 9 30zM256 150l5-16 5 16z'),
    const Color(0xFF142018),
  ),
];

final _dottedArc = () {
  final metric = (Path()..addArc(_arcBounds, pi, pi)).computeMetrics().single;
  final dots = Path();
  for (var at = 0.0; at < metric.length; at += 7) {
    dots.addPath(metric.extractPath(at, at + 1), Offset.zero);
  }
  return dots;
}();

class MountainPainter extends CustomPainter {
  MountainPainter({required this.progress, required this.showTrail});

  /// 0 sampai 1, posisi matahari di lengkungan.
  final double progress;
  final bool showTrail;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = max(size.width / _viewWidth, size.height / _viewHeight);
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(
        (size.width - _viewWidth * scale) / 2,
        (size.height - _viewHeight * scale) / 2,
      )
      ..scale(scale);

    void band(double top, double height, Color color) => canvas.drawRect(
      Rect.fromLTWH(0, top, _viewWidth, height),
      Paint()..color = color,
    );
    band(0, _viewHeight, const Color(0xFF3D5650));
    band(62, 60, const Color(0xFF5B7466));
    band(92, 40, const Color(0xFF8A9672));

    canvas.drawPath(
      _dottedArc,
      Paint()
        ..color = const Color(0x61F2F4EF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    // Di kedua ujung matahari tertutup gunung, jadi disisakan sedikit terlihat.
    final position = progress.clamp(0.09, 0.91);
    if (showTrail) {
      canvas.drawArc(
        _arcBounds,
        pi,
        pi * position,
        false,
        Paint()
          ..color = const Color(0xFFF6CF7C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
    final sun =
        _arcBounds.center +
        Offset(
          -cos(pi * position) * _arcBounds.width / 2,
          -sin(pi * position) * _arcBounds.height / 2,
        );
    canvas
      ..drawCircle(sun, 19, Paint()..color = const Color(0x47F6CF7C))
      ..drawCircle(sun, 11, Paint()..color = const Color(0xFFFBDD98));

    for (final (path, color) in _land) {
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(MountainPainter oldDelegate) =>
      progress != oldDelegate.progress || showTrail != oldDelegate.showTrail;
}
