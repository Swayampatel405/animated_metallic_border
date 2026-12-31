import 'package:flutter/widgets.dart';

typedef BorderBuilder =
    Widget Function(BorderRadius radius, double width, Widget child);

const Key sceneKey = ValueKey<String>('scene');

Widget goldenScene(BorderBuilder border) {
  Widget box(double w, double h, double radius, double width) => Padding(
    padding: const EdgeInsets.all(16),
    child: border(
      BorderRadius.circular(radius),
      width,
      SizedBox(
        width: w,
        height: h,
        child: const ColoredBox(color: Color(0xFFF2F3F5)),
      ),
    ),
  );
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: RepaintBoundary(
        key: sceneKey,
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              box(220, 120, 24, 2.5),
              box(72, 72, 36, 1.5),
              box(180, 48, 999, 2.5),
            ],
          ),
        ),
      ),
    ),
  );
}
