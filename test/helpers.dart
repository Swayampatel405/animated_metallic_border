import 'package:animated_metallic_border/animated_metallic_border.dart';
import 'package:animated_metallic_border/src/metallic_border_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child, {bool disableAnimations = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: disableAnimations),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

const Widget box = SizedBox(width: 200, height: 100);

Finder get borderPaint => find.byWidgetPredicate(
  (w) => w is CustomPaint && w.foregroundPainter is MetallicBorderPainter,
);

MetallicBorderPainter painterOf(WidgetTester tester) =>
    tester.widget<CustomPaint>(borderPaint).foregroundPainter!
        as MetallicBorderPainter;

double timeOf(WidgetTester tester) => painterOf(tester).time.value;

/// Pumps the widget and delivers the ticker's zero-length first tick.
Future<void> start(
  WidgetTester tester,
  AnimatedMetallicBorder border, {
  bool disableAnimations = false,
}) async {
  await tester.pumpWidget(host(border, disableAnimations: disableAnimations));
  await tester.pump();
}
