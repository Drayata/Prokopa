import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/core/widgets/stroke_icon.dart';

void main() {
  test('perintah relatif, absolut, dan berulang menghasilkan bentuk sama', () {
    const box = Rect.fromLTRB(2, 3, 8, 9);
    expect(parseSvgPath('M2 3H8V9H2Z').getBounds(), box);
    expect(parseSvgPath('m2 3h6v6h-6z').getBounds(), box);
    expect(parseSvgPath('M2 3 8 3 8 9 2 9z').getBounds(), box);
  });

  test('setelah Z, posisi kembali ke awal', () {
    final path = parseSvgPath('M2 2h4v4zl-1-1');
    expect(path.getBounds().topLeft, const Offset(1, 1));
  });

  test('busur dan angka rapat tanpa spasi terbaca', () {
    final circle = parseSvgPath(
      'M12 3.500a8.500 8.500 0 1 0 0 17 8.5 8.5 0 0 0 0-17z',
    );
    final bounds = circle.getBounds();
    expect(bounds.top, closeTo(3.5, 0.01));
    expect(bounds.bottom, closeTo(20.5, 0.01));
    expect(circle.contains(const Offset(4, 12)), isTrue);
    expect(circle.contains(const Offset(20, 12)), isTrue);
    expect(
      parseSvgPath('M1 1l.5.5-.5.5').getBounds(),
      const Rect.fromLTRB(1, 1, 1.5, 2),
    );
  });

  test('kurva kuadrat relatif sama dengan absolut', () {
    final relative = parseSvgPath('M8 14q4 6 8 0').getBounds();
    expect(relative, parseSvgPath('M8 14Q12 20 16 14').getBounds());
    expect(relative.right, 16);
  });

  test('perintah yang tidak didukung ditolak', () {
    expect(() => parseSvgPath('M0 0S1 1 2 2'), throwsFormatException);
    expect(() => parseSvgPath('M0 0h1z5'), throwsFormatException);
  });
}
