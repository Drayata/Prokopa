import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prokopa/app/navbar.dart';

import '../support.dart';

const _titles = ['Dashboard', 'Habit', 'Jurnal', 'Tidur'];

Finder _tab(String label) => find.descendant(
  of: find.byType(Navbar),
  matching: find.bySemanticsLabel(label),
);

void main() {
  testWidgets('membuka Dashboard lalu berpindah ke tiap tab', (tester) async {
    await pumpApp(tester);
    expect(find.text('Selamat pagi'), findsOneWidget);

    for (final title in _titles.reversed) {
      await tester.tap(_tab(title));
      await tester.pumpAndSettle();
      expect(
        find.text(title == 'Dashboard' ? 'Selamat pagi' : title),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(_tab(title)),
        isSemantics(label: title, isButton: true, isSelected: true),
      );
    }
  });

  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('rapi pada lebar $width dengan teks 2x', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, size: Size(width, 844));

      for (final title in _titles) {
        final size = tester.getSize(_tab(title));
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('judul berada tepat di bawah bilah status', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 40);
    await pumpApp(tester);
    await tester.tap(_tab('Jurnal'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Jurnal')), const Offset(20, 48));
  });

  testWidgets('navbar berada di atas jarak aman bawah sistem', (tester) async {
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    await pumpApp(tester);
    expect(
      tester.getRect(find.byType(Navbar)),
      const Rect.fromLTRB(28, 844 - 48 - 24 - 72, 390 - 28, 844 - 48 - 24),
    );
  });

  testWidgets('pil langsung pindah kalau animasi dikurangi', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester);
    await tester.tap(_tab('Tidur'));
    await tester.pump();
    await tester.pump();
    final align = find.descendant(
      of: find.byType(AnimatedAlign),
      matching: find.byType(Align),
    );
    expect(tester.widget<Align>(align).alignment, Alignment.centerRight);
  });
}
