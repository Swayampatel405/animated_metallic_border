import 'package:animated_metallic_border/animated_metallic_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('layout and child', () {
    testWidgets('shows the child and takes exactly its size', (tester) async {
      await tester.pumpWidget(
        host(const AnimatedMetallicBorder(child: Text('Premium'))),
      );
      expect(find.text('Premium'), findsOneWidget);
      expect(
        tester.getSize(find.byType(AnimatedMetallicBorder)),
        tester.getSize(find.text('Premium')),
      );
    });

    testWidgets('padding adds space around the child', (tester) async {
      await tester.pumpWidget(
        host(
          const AnimatedMetallicBorder(padding: EdgeInsets.all(10), child: box),
        ),
      );
      expect(
        tester.getSize(find.byType(AnimatedMetallicBorder)),
        const Size(220, 120),
      );
    });

    testWidgets('passes tight constraints through', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 320,
            height: 80,
            child: AnimatedMetallicBorder(child: Text('wide')),
          ),
        ),
      );
      expect(tester.getSize(find.text('wide')), const Size(320, 80));
    });

    testWidgets('works inside common layouts', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: const [
                Row(
                  children: [
                    AnimatedMetallicBorder(child: box),
                    Expanded(child: AnimatedMetallicBorder(child: box)),
                  ],
                ),
                Wrap(children: [AnimatedMetallicBorder(child: box)]),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    for (final size in const [
      Size.zero,
      Size(4, 4),
      Size(9, 40),
      Size(40, 40),
      Size(780, 40),
      Size(40, 580),
      Size(780, 580),
    ]) {
      testWidgets('renders at $size without errors', (tester) async {
        await tester.pumpWidget(
          host(AnimatedMetallicBorder(child: SizedBox.fromSize(size: size))),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('interaction', () {
    testWidgets('the child receives taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          AnimatedMetallicBorder(
            child: GestureDetector(
              onTap: () => taps++,
              child: const ColoredBox(color: Colors.blue, child: box),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(ColoredBox));
      expect(taps, 1);
    });

    testWidgets('does not block taps on widgets behind it', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          Stack(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: box,
              ),
              const AnimatedMetallicBorder(
                backgroundColor: Colors.red,
                child: box,
              ),
            ],
          ),
        ),
      );
      await tester.tapAt(tester.getCenter(find.byType(Stack)));
      expect(taps, 1);
    });
  });

  testWidgets('keeps the child State when options change', (tester) async {
    await tester.pumpWidget(
      host(const AnimatedMetallicBorder(child: _Stateful())),
    );
    final state = tester.state(find.byType(_Stateful));
    await tester.pumpWidget(
      host(
        const AnimatedMetallicBorder(
          backgroundColor: Colors.white,
          padding: EdgeInsets.all(8),
          clipChild: false,
          animate: false,
          child: _Stateful(),
        ),
      ),
    );
    expect(tester.state(find.byType(_Stateful)), same(state));
  });

  testWidgets('animating does not rebuild the child', (tester) async {
    var builds = 0;
    await start(
      tester,
      AnimatedMetallicBorder(
        child: Builder(
          builder: (_) {
            builds++;
            return box;
          },
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(builds, 1);
  });

  testWidgets('animating does not repaint the child', (tester) async {
    final painter = _CountingPainter();
    await start(
      tester,
      AnimatedMetallicBorder(
        child: CustomPaint(painter: painter, child: box),
      ),
    );
    final before = painter.paints;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(painter.paints, before);
  });

  group('animation', () {
    testWidgets('advances in real time by default', (tester) async {
      await start(tester, const AnimatedMetallicBorder(child: box));
      expect(timeOf(tester), 0);
      await tester.pump(const Duration(seconds: 1));
      expect(timeOf(tester), closeTo(1, 1e-9));
      await tester.pump(const Duration(seconds: 2));
      expect(timeOf(tester), closeTo(3, 1e-9));
    });

    testWidgets('does not jump back after an hour', (tester) async {
      await start(tester, const AnimatedMetallicBorder(child: box));
      await tester.pump(const Duration(hours: 1, seconds: 1));
      expect(timeOf(tester), closeTo(3601, 1e-6));
    });

    testWidgets('speed scales time and changes without a jump', (tester) async {
      await start(tester, const AnimatedMetallicBorder(speed: 2, child: box));
      await tester.pump(const Duration(seconds: 1));
      expect(timeOf(tester), closeTo(2, 1e-9));
      await tester.pumpWidget(
        host(const AnimatedMetallicBorder(speed: 0.5, child: box)),
      );
      expect(timeOf(tester), closeTo(2, 1e-9));
      await tester.pump(const Duration(seconds: 2));
      expect(timeOf(tester), closeTo(3, 1e-9));
    });

    testWidgets('reverse runs time backwards', (tester) async {
      await start(
        tester,
        const AnimatedMetallicBorder(reverse: true, child: box),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(timeOf(tester), closeTo(-1, 1e-9));
      expect(tester.takeException(), isNull);
    });

    testWidgets('stops and resumes from the same frame', (tester) async {
      await start(tester, const AnimatedMetallicBorder(child: box));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(
        host(const AnimatedMetallicBorder(animate: false, child: box)),
      );
      await tester.pump(const Duration(seconds: 5));
      expect(timeOf(tester), closeTo(1, 1e-9));
      expect(tester.binding.transientCallbackCount, 0);

      await start(tester, const AnimatedMetallicBorder(child: box));
      await tester.pump(const Duration(seconds: 1));
      expect(timeOf(tester), closeTo(2, 1e-9));
    });

    testWidgets('a static border schedules no frames', (tester) async {
      await tester.pumpWidget(
        host(const AnimatedMetallicBorder(animate: false, child: box)),
      );
      await tester.pumpAndSettle();
      expect(timeOf(tester), 0);
    });

    testWidgets('speed 0 schedules no frames', (tester) async {
      await tester.pumpWidget(
        host(const AnimatedMetallicBorder(speed: 0, child: box)),
      );
      await tester.pumpAndSettle();
      expect(timeOf(tester), 0);
    });

    testWidgets('honours reduced motion', (tester) async {
      await start(
        tester,
        const AnimatedMetallicBorder(child: box),
        disableAnimations: true,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(timeOf(tester), 0);
      expect(tester.binding.transientCallbackCount, 0);

      // Turning the setting off at runtime starts the animation.
      await tester.pumpWidget(host(const AnimatedMetallicBorder(child: box)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(timeOf(tester), closeTo(1, 1e-9));
    });

    testWidgets('can ignore reduced motion', (tester) async {
      await start(
        tester,
        const AnimatedMetallicBorder(respectReducedMotion: false, child: box),
        disableAnimations: true,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(timeOf(tester), closeTo(1, 1e-9));
    });

    testWidgets('pauses while TickerMode is off', (tester) async {
      Widget tree(bool enabled) => host(
        TickerMode(
          enabled: enabled,
          child: const AnimatedMetallicBorder(child: box),
        ),
      );
      await tester.pumpWidget(tree(false));
      await tester.pump(const Duration(seconds: 1));
      expect(timeOf(tester), 0);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('disposes cleanly while animating', (tester) async {
      await start(tester, const AnimatedMetallicBorder(child: box));
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
      expect(tester.binding.transientCallbackCount, 0);
    });
  });
}

class _CountingPainter extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_CountingPainter old) => false;
}

class _Stateful extends StatefulWidget {
  const _Stateful();

  @override
  State<_Stateful> createState() => _StatefulState();
}

class _StatefulState extends State<_Stateful> {
  @override
  Widget build(BuildContext context) => box;
}
