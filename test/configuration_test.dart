import 'package:animated_metallic_border/animated_metallic_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('defaults', (tester) async {
    await tester.pumpWidget(host(const AnimatedMetallicBorder(child: box)));
    final p = painterOf(tester);
    expect(p.borderWidth, 2.5);
    expect(p.outlineWidth, 2.5);
    expect(p.gap, 0);
    expect(p.borderRadius, BorderRadius.circular(24));
    expect(p.palette, MetallicPalette.gold);
    expect(p.glowIntensity, 1);
    expect(p.inwardGlow, isTrue);
    expect(p.showShadow, isTrue);
  });

  test('the gold palette has the reference colors', () {
    expect(MetallicPalette.gold.outlineColor, const Color(0xFF7E6038));
    expect(MetallicPalette.gold.colors, const [
      Color(0xFF231312),
      Color(0xFFF8CA3C),
      Color(0xFFFEF3DA),
    ]);
    expect(MetallicPalette.gold.stops, isNull);
  });

  testWidgets('custom values reach the painter', (tester) async {
    const radius = BorderRadius.only(
      topLeft: Radius.circular(4),
      bottomRight: Radius.circular(30),
    );
    await tester.pumpWidget(
      host(
        const AnimatedMetallicBorder(
          borderRadius: radius,
          borderWidth: 4,
          outlineWidth: 1,
          gap: 3,
          palette: MetallicPalette.silver,
          glowIntensity: 0.5,
          inwardGlow: false,
          showShadow: false,
          child: box,
        ),
      ),
    );
    final p = painterOf(tester);
    expect(p.borderRadius, radius);
    expect(p.borderWidth, 4);
    expect(p.outlineWidth, 1);
    expect(p.gap, 3);
    expect(p.palette, MetallicPalette.silver);
    expect(p.glowIntensity, 0.5);
    expect(p.inwardGlow, isFalse);
    expect(p.showShadow, isFalse);
  });

  testWidgets('outlineWidth follows borderWidth', (tester) async {
    await tester.pumpWidget(
      host(const AnimatedMetallicBorder(borderWidth: 1.2, child: box)),
    );
    expect(painterOf(tester).outlineWidth, 1.2);
  });

  group('wave height to color', () {
    Future<Color Function(double)> mapper(
      WidgetTester tester,
      MetallicPalette palette,
    ) async {
      await tester.pumpWidget(
        host(AnimatedMetallicBorder(palette: palette, child: box)),
      );
      return painterOf(tester).colorAt;
    }

    testWidgets('default stops are even', (tester) async {
      final at = await mapper(tester, MetallicPalette.gold);
      final c = MetallicPalette.gold.colors;
      expect(at(0), c[0]);
      expect(at(0.25), Color.lerp(c[0], c[1], 0.5));
      expect(at(0.5), c[1]);
      expect(at(0.75), Color.lerp(c[1], c[2], 0.5));
      expect(at(1), c[2]);
    });

    testWidgets('custom stops and more colors', (tester) async {
      const colors = [
        Color(0xFF000000),
        Color(0xFFFF0000),
        Color(0xFF00FF00),
        Color(0xFF0000FF),
      ];
      final at = await mapper(
        tester,
        const MetallicPalette(
          outlineColor: Colors.black,
          colors: colors,
          stops: [0.2, 0.4, 0.4, 0.8],
        ),
      );
      expect(at(0.1), colors[0]);
      expect(at(0.3), Color.lerp(colors[0], colors[1], (0.3 - 0.2) / 0.2));
      expect(at(0.4), colors[2]);
      expect(at(0.9), colors[3]);
    });
  });

  group('validation', () {
    test('negative numbers are rejected', () {
      expect(
        () => AnimatedMetallicBorder(borderWidth: -1, child: box),
        throwsAssertionError,
      );
      expect(
        () => AnimatedMetallicBorder(speed: -1, child: box),
        throwsAssertionError,
      );
      expect(
        () => AnimatedMetallicBorder(glowIntensity: -1, child: box),
        throwsAssertionError,
      );
    });

    for (final (name, palette) in const [
      (
        'one color',
        MetallicPalette(outlineColor: Colors.black, colors: [Colors.red]),
      ),
      (
        'mismatched stops',
        MetallicPalette(
          outlineColor: Colors.black,
          colors: [Colors.red, Colors.blue],
          stops: [0],
        ),
      ),
      (
        'descending stops',
        MetallicPalette(
          outlineColor: Colors.black,
          colors: [Colors.red, Colors.blue],
          stops: [0.8, 0.2],
        ),
      ),
    ]) {
      testWidgets('palette with $name is rejected', (tester) async {
        await tester.pumpWidget(
          host(AnimatedMetallicBorder(palette: palette, child: box)),
        );
        expect(tester.takeException(), isAssertionError);
      });
    }
  });

  test('palettes compare by value', () {
    MetallicPalette make(Color last) => MetallicPalette(
      outlineColor: Colors.black,
      colors: [Colors.black, last],
      stops: [0, 1],
    );
    expect(make(Colors.white), make(Colors.white));
    expect(make(Colors.white).hashCode, make(Colors.white).hashCode);
    expect(make(Colors.white), isNot(make(Colors.red)));
  });

  testWidgets('repaints only when something changed', (tester) async {
    Future<void> pump(double width) => tester.pumpWidget(
      host(
        AnimatedMetallicBorder(animate: false, borderWidth: width, child: box),
      ),
    );
    await pump(2);
    final first = painterOf(tester);
    await pump(2.0 + 0);
    await pump(2);
    expect(painterOf(tester).shouldRepaint(first), isFalse);
    await pump(3);
    expect(painterOf(tester).shouldRepaint(first), isTrue);
  });
}
