import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prokopa/app/theme.dart';

void main() {
  test('font variabel mengikuti FontWeight dari tema', () {
    double width(FontWeight weight) {
      final painter = TextPainter(
        text: TextSpan(
          text: 'Belajar koding',
          style: buildTheme().textTheme.titleMedium!.copyWith(
            fontWeight: weight,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      return painter.width;
    }

    final widths = [
      FontWeight.w400,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.w700,
    ].map(width).toList();
    expect(widths.toSet(), hasLength(4));
    expect(widths, orderedEquals([...widths]..sort()));
  });
}
