import 'package:material_ui/material_ui.dart';

/// Path SVG 24 × 24 yang disalin dari `design/sumber/`.
abstract final class AppIcons {
  static const dashboard =
      'M5 4h5a1 1 0 0 1 1 1v7a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V5a1 1 0 0 1 1'
      '-1zM15 4h4a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-4a1 1 0 0 1-1-1V5a1 1 0 '
      '0 1 1-1zM15 12h4a1 1 0 0 1 1 1v6a1 1 0 0 1-1 1h-4a1 1 0 0 1-1-1v-6'
      'a1 1 0 0 1 1-1zM5 16h5a1 1 0 0 1 1 1v2a1 1 0 0 1-1 1H5a1 1 0 0 1-1'
      '-1v-2a1 1 0 0 1 1-1z';
  static const habit =
      'M12 3.500a8.500 8.500 0 1 0 0 17 8.500 8.500 0 0 0 0-17zM8.300 12.'
      '300l2.600 2.600 4.900-5.300';
  static const journal =
      'M12 6.500C10 5 7 4.500 4 5v13c3-.5 6 0 8 1.500 2-1.500 5-2 8-1.500'
      'V5c-3-.5-6 0-8 1.500zM12 6.500v13';
  static const sleep =
      'M20 14.500A8 8 0 1 1 9.500 4a6.500 6.500 0 0 0 10.500 10.500z';
  static const arrowUpRight = 'M7 17L17 7M9 7h8v8';
  static const chevronLeft = 'M15 5l-7 7 7 7';
  static const chevronRight = 'M9 5l7 7-7 7';
  static const pencil = 'M4 20l1-4L16.500 4.500l3 3L8 19zM14 7l3 3';
  static const chevronDown = 'M5 9l7 7 7-7';
  static const search =
      'M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM16.200 16.200L20 20';
  static const minus = 'M5 12h14';
  static const plus = 'M12 5v14M5 12h14';
  static const close = 'M6 6l12 12M18 6L6 18';
  static const check = 'M5 12.500l4.500 4.500L19 7.500';
  static const more = 'M5.500 12h.01M12 12h.01M18.500 12h.01';
  static const archive = 'M4 7.500h16V20H4zM3 4h18v3.500H3zM9.500 11.500h5';
  static const export =
      'M12 15V4M7.500 8.500L12 4l4.500 4.500M4 15v3.500A1.500 1.500 0 0 0 '
      '5.500 20h13a1.500 1.500 0 0 0 1.500-1.500V15';
  static const import =
      'M12 4v11M7.500 10.500L12 15l4.500-4.500M4 15v3.500A1.500 1.500 0 0 0 '
      '5.500 20h13a1.500 1.500 0 0 0 1.500-1.500V15';
  static const settings =
      'M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM19.4 15a1.65 1.65 0 0 0 .33 1.8'
      '2l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 '
      '0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-'
      '.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0'
      ' 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1'
      '.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0'
      ' 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 '
      '1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3'
      'a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 '
      '0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1'
      '.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 '
      '2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z';
  static const trash =
      'M5 7h14M9.500 7V4.500h5V7M6.500 7l1 13h9l1-13M10 11v5.500M14 11v5.500';
}

class StrokeIcon extends StatelessWidget {
  const StrokeIcon(
    this.data, {
    super.key,
    required this.color,
    this.size = 24,
    this.strokeWidth = 1.7,
  });

  final String data;
  final Color color;
  final double size;

  /// Dalam satuan viewBox 24 × 24, sama seperti di file desain.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _StrokeIconPainter(data, color, strokeWidth),
    );
  }
}

class _StrokeIconPainter extends CustomPainter {
  _StrokeIconPainter(this.data, this.color, this.strokeWidth);

  final String data;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(
      parseSvgPath(data),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_StrokeIconPainter oldDelegate) =>
      data != oldDelegate.data ||
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth;
}

final _token = RegExp(r'[A-Za-z]|-?(?:\d*\.\d+|\d+)');

/// shortcut: hanya perintah M L H V C Q A Z, tambah S dan T kalau ada ikon yang
/// memakainya.
Path parseSvgPath(String data) {
  final tokens = [for (final match in _token.allMatches(data)) match[0]!];
  final path = Path();
  var next = 0;
  var command = '';
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  double number() => double.parse(tokens[next++]);

  while (next < tokens.length) {
    final isCommand = double.tryParse(tokens[next]) == null;
    if (isCommand) command = tokens[next++];
    final relative = command == command.toLowerCase();
    final originX = relative ? x : 0.0;
    final originY = relative ? y : 0.0;

    switch (command.toUpperCase()) {
      case 'M':
        path.moveTo(x = originX + number(), y = originY + number());
        startX = x;
        startY = y;
        // Pasangan angka berikutnya setelah M dibaca sebagai garis.
        command = relative ? 'l' : 'L';
      case 'L':
        path.lineTo(x = originX + number(), y = originY + number());
      case 'H':
        path.lineTo(x = originX + number(), y);
      case 'V':
        path.lineTo(x, y = originY + number());
      case 'C':
        path.cubicTo(
          originX + number(),
          originY + number(),
          originX + number(),
          originY + number(),
          x = originX + number(),
          y = originY + number(),
        );
      case 'Q':
        path.quadraticBezierTo(
          originX + number(),
          originY + number(),
          x = originX + number(),
          y = originY + number(),
        );
      case 'A':
        final radius = Radius.elliptical(number(), number());
        final rotation = number();
        final largeArc = number() == 1;
        final clockwise = number() == 1;
        path.arcToPoint(
          Offset(x = originX + number(), y = originY + number()),
          radius: radius,
          rotation: rotation,
          largeArc: largeArc,
          clockwise: clockwise,
        );
      case 'Z' when isCommand:
        path.close();
        x = startX;
        y = startY;
      default:
        throw FormatException('Path SVG tidak didukung: $command', data);
    }
  }
  return path;
}
