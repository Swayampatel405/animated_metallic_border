import 'dart:ui' as ui;

import 'package:animated_metallic_border/animated_metallic_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_scene.dart';
import 'helpers.dart';

void main() {
  group('draw calls', () {
    Future<void> pump(WidgetTester tester, AnimatedMetallicBorder border) =>
        tester.pumpWidget(host(border));

    testWidgets('default draws six strokes in order', (tester) async {
      await pump(tester, const AnimatedMetallicBorder(child: box));
      expect(
        borderPaint,
        paints
          ..rrect() // shadow
          ..rrect() // outline
          ..rrect() // band base
          ..rrect() // glow
          ..rrect() // band
          ..rrect(), // highlights
      );
      expect(borderPaint, paintsExactlyCountTimes(#drawRRect, 6));
      expect(borderPaint, isNot(paints..clipPath()));
    });

    testWidgets('each option removes its own layer', (tester) async {
      await pump(
        tester,
        const AnimatedMetallicBorder(showShadow: false, child: box),
      );
      expect(borderPaint, paintsExactlyCountTimes(#drawRRect, 5));

      await pump(
        tester,
        const AnimatedMetallicBorder(glowIntensity: 0, child: box),
      );
      expect(borderPaint, paintsExactlyCountTimes(#drawRRect, 5));

      await pump(
        tester,
        const AnimatedMetallicBorder(outlineWidth: 0, child: box),
      );
      expect(borderPaint, paintsExactlyCountTimes(#drawRRect, 4));

      await pump(
        tester,
        const AnimatedMetallicBorder(borderWidth: 0, child: box),
      );
      expect(borderPaint, paintsExactlyCountTimes(#drawRRect, 0));
    });

    testWidgets('inwardGlow: false clips the glow', (tester) async {
      await pump(
        tester,
        const AnimatedMetallicBorder(inwardGlow: false, child: box),
      );
      expect(borderPaint, paints..clipPath());
    });
  });

  group('pixels', () {
    // RGBA of the pixel at [point] of the widget, rendered on white.
    Future<List<int>> pixel(
      WidgetTester tester,
      AnimatedMetallicBorder border,
      Offset point,
    ) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        host(
          RepaintBoundary(
            key: key,
            child: ColoredBox(color: Colors.white, child: border),
          ),
        ),
      );
      return (await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        final offset = (point.dy.round() * image.width + point.dx.round()) * 4;
        image.dispose();
        return data!.buffer.asUint8List(offset, 4).toList();
      }))!;
    }

    const child = ColoredBox(color: Color(0xFF0000FF), child: box);

    testWidgets('child stays visible in the middle', (tester) async {
      final rgba = await pixel(
        tester,
        const AnimatedMetallicBorder(child: child),
        const Offset(100, 50),
      );
      expect(rgba, [0, 0, 255, 255]);
    });

    testWidgets('outline is painted over the child edge', (tester) async {
      final rgba = await pixel(
        tester,
        const AnimatedMetallicBorder(glowIntensity: 0, child: child),
        const Offset(100, 1),
      );
      expect(rgba, [0x7E, 0x60, 0x38, 255]);
    });

    testWidgets('child is clipped to the radius unless disabled', (
      tester,
    ) async {
      const corner = Offset(1, 1);
      expect(
        await pixel(
          tester,
          const AnimatedMetallicBorder(glowIntensity: 0, child: child),
          corner,
        ),
        [255, 255, 255, 255],
      );
      expect(
        await pixel(
          tester,
          const AnimatedMetallicBorder(
            glowIntensity: 0,
            clipChild: false,
            child: child,
          ),
          corner,
        ),
        [0, 0, 255, 255],
      );
    });

    testWidgets('backgroundColor fills behind the padding', (tester) async {
      final rgba = await pixel(
        tester,
        const AnimatedMetallicBorder(
          glowIntensity: 0,
          backgroundColor: Color(0xFF00FF00),
          padding: EdgeInsets.all(20),
          child: box,
        ),
        const Offset(10, 60),
      );
      expect(rgba, [0, 255, 0, 255]);
    });
  });

  // The reference images were rendered with the original implementation this
  // package was extracted from, not with the package itself.
  testWidgets('default rendering matches the reference images', (tester) async {
    await tester.pumpWidget(
      goldenScene(
        (radius, width, child) => AnimatedMetallicBorder(
          borderRadius: radius,
          borderWidth: width,
          child: child,
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(sceneKey),
      matchesGoldenFile('goldens/default_start.png'),
    );
    await tester.pump(const Duration(milliseconds: 2500));
    await expectLater(
      find.byKey(sceneKey),
      matchesGoldenFile('goldens/default_2500ms.png'),
    );
  }, tags: 'golden');
}
