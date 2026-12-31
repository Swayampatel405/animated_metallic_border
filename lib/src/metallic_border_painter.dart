import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'metallic_palette.dart';

/// Paints one frame of the metallic border at [time] seconds.
///
/// Repaints whenever [time] changes, without rebuilding any widget.
class MetallicBorderPainter extends CustomPainter {
  /// Creates a painter. Not part of the public API.
  MetallicBorderPainter({
    required this.time,
    required this.borderRadius,
    required this.outlineWidth,
    required this.gap,
    required this.borderWidth,
    required this.palette,
    required this.showShadow,
    required this.glowIntensity,
    required this.inwardGlow,
  }) : super(repaint: time);

  /// Animation position in seconds.
  final ValueListenable<double> time;

  /// Radius of the outside edge.
  final BorderRadius borderRadius;

  /// Width of the static outer line.
  final double outlineWidth;

  /// Space between the outer line and the animated band.
  final double gap;

  /// Width of the animated band.
  final double borderWidth;

  /// Colors.
  final MetallicPalette palette;

  /// Whether a dark edge is drawn under the outer line.
  final bool showShadow;

  /// Glow strength; 0 disables it.
  final double glowIntensity;

  /// Whether the glow may spread over the child.
  final bool inwardGlow;

  static const int _samples = 200;
  static const double _glowOpacity = 0.2;
  static const Color _noShine = Color(0x00FFFFFF);
  static const Color _shadowColor = Color(0x7F000000);

  static final List<double> _sweepStops = List<double>.generate(
    _samples,
    (i) => i / (_samples - 1),
  );

  // 13-point Gaussian-like smoothing kernel (sigma^2 = 6).
  static const List<double> _weights = [
    0.049787068367863944,
    0.12451447144412296,
    0.26359713811572677,
    0.4723665527410147,
    0.7165313105737893,
    0.9200444146293233,
    1.0,
    0.9200444146293233,
    0.7165313105737893,
    0.4723665527410147,
    0.26359713811572677,
    0.12451447144412296,
    0.049787068367863944,
  ];
  static const double _weightSum = 6.0936819117436825;

  // Scratch buffers, reused every frame.
  final Float64List _raw = Float64List(_samples);
  final Float64List _smooth = Float64List(_samples);
  final List<Color> _colors = List<Color>.filled(_samples, _noShine);
  final List<Color> _glow = List<Color>.filled(_samples, _noShine);
  final List<Color> _shine = List<Color>.filled(_samples, _noShine);

  // The rounded rectangle [inset] logical pixels inside the widget.
  RRect _inset(Size size, double inset) {
    Radius shrink(Radius r) => Radius.circular(math.max(0.0, r.x - inset));
    return RRect.fromRectAndCorners(
      Rect.fromLTWH(
        inset,
        inset,
        size.width - inset * 2,
        size.height - inset * 2,
      ),
      topLeft: shrink(borderRadius.topLeft),
      topRight: shrink(borderRadius.topRight),
      bottomLeft: shrink(borderRadius.bottomLeft),
      bottomRight: shrink(borderRadius.bottomRight),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final RRect outline = _inset(size, outlineWidth / 2);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // A zero stroke width means "hairline" to Skia, so skip instead.
    if (outlineWidth > 0) {
      if (showShadow) {
        canvas.drawRRect(
          outline,
          paint
            ..strokeWidth = outlineWidth + 0.8
            ..color = _shadowColor,
        );
      }
      canvas.drawRRect(
        outline,
        paint
          ..strokeWidth = outlineWidth
          ..color = palette.outlineColor,
      );
    }

    final double bandInset = outlineWidth + gap + borderWidth / 2;
    final RRect band = _inset(size, bandInset);
    final Rect bandRect = band.outerRect;
    if (borderWidth <= 0 || bandRect.width <= 0 || bandRect.height <= 0) return;

    canvas.drawRRect(
      band,
      paint
        ..strokeWidth = borderWidth
        ..color = palette.colors.first,
    );

    _computeColors(time.value);

    if (glowIntensity > 0) {
      canvas.save();
      if (!inwardGlow) {
        canvas.clipPath(
          Path.combine(
            PathOperation.difference,
            Path()..addRRect(outline),
            Path()..addRRect(_inset(size, bandInset + borderWidth / 2)),
          ),
        );
      }
      // The glow opacity is baked into the gradient colors. Impeller does not
      // reliably apply a ColorFilter on top of shader + maskFilter.
      canvas.drawRRect(
        band,
        paint
          ..strokeWidth = borderWidth + 4.5
          ..shader = SweepGradient(
            colors: _glow,
            stops: _sweepStops,
          ).createShader(bandRect)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0),
      );
      canvas.restore();
    }

    canvas.drawRRect(
      band,
      paint
        ..strokeWidth = borderWidth
        ..shader = SweepGradient(
          colors: _colors,
          stops: _sweepStops,
        ).createShader(bandRect)
        ..maskFilter = null,
    );

    canvas.drawRRect(
      band,
      paint
        ..strokeWidth = borderWidth + 1.2
        ..shader = SweepGradient(
          colors: _shine,
          stops: _sweepStops,
        ).createShader(bandRect),
    );
  }

  // Interfering waves -> smoothing -> normalise -> map onto the palette.
  void _computeColors(double t) {
    final double phaseA = t * 2.0 * math.pi / 4.5;
    final double phaseB = -(t * 2.0 * math.pi / 6.0);
    final double breathe = 0.5 + 0.5 * math.sin(t * 2.0 * math.pi / 9.0);
    final double breatheScale = 0.7 + 0.3 * breathe;

    for (int i = 0; i < _samples; i++) {
      final double angle = i / _samples * 2.0 * math.pi;
      final double warp =
          math.sin(angle * 2.0 + t * 1.5) * 0.35 +
          math.sin(angle * 4.0 - t * 0.8) * 0.15;
      final double a = angle + warp;
      final double wA =
          math.sin(a * 4.0 - phaseA) * 0.6 +
          math.sin(a * 8.0 - phaseA * 1.7) * 0.4;
      final double wB =
          math.sin(a * 5.0 - phaseB) * 0.6 +
          math.sin(a * 11.0 - phaseB * 1.3) * 0.4;
      _raw[i] = ((wA * 0.55) + (wB * 0.45) + (wA * wB * 0.3)) * breatheScale;
    }

    double minV = double.infinity;
    double maxV = double.negativeInfinity;
    for (int i = 0; i < _samples; i++) {
      double sum = 0.0;
      for (int k = -6; k <= 6; k++) {
        sum += _raw[(i + k) % _samples] * _weights[k + 6];
      }
      final double v = sum / _weightSum;
      _smooth[i] = v;
      if (v < minV) minV = v;
      if (v > maxV) maxV = v;
    }
    final double range = (maxV - minV).clamp(0.001, double.infinity);

    for (int i = 0; i < _samples; i++) {
      double norm = (_smooth[i] - minV) / range;
      norm = norm * norm * (3.0 - 2.0 * norm);

      final Color color = colorAt(norm);
      _colors[i] = color;
      _glow[i] = color.withValues(
        alpha: (color.a * _glowOpacity * glowIntensity).clamp(0.0, 1.0),
      );
      _shine[i] = norm > 0.7
          ? Color.lerp(
              _noShine,
              const Color(0xFFFFFFFF).withValues(alpha: 0.9),
              math.pow((norm - 0.7) / 0.3, 2.5).toDouble(),
            )!
          : _noShine;
    }
  }

  /// The palette color for a wave height between 0 and 1.
  @visibleForTesting
  Color colorAt(double value) {
    final List<Color> colors = palette.colors;
    final List<double>? stops = palette.stops;
    double stopAt(int i) => stops == null ? i / (colors.length - 1) : stops[i];

    if (value <= stopAt(0)) return colors.first;
    for (int i = 1; i < colors.length; i++) {
      final double end = stopAt(i);
      if (value < end) {
        final double start = stopAt(i - 1);
        return Color.lerp(
          colors[i - 1],
          colors[i],
          (value - start) / (end - start),
        )!;
      }
    }
    return colors.last;
  }

  @override
  bool shouldRepaint(MetallicBorderPainter old) =>
      old.time != time ||
      old.borderRadius != borderRadius ||
      old.outlineWidth != outlineWidth ||
      old.gap != gap ||
      old.borderWidth != borderWidth ||
      old.palette != palette ||
      old.showShadow != showShadow ||
      old.glowIntensity != glowIntensity ||
      old.inwardGlow != inwardGlow;
}
