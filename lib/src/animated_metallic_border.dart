import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'metallic_border_painter.dart';
import 'metallic_palette.dart';

/// Draws an animated liquid-metal border over [child].
///
/// ```dart
/// AnimatedMetallicBorder(
///   child: Padding(
///     padding: EdgeInsets.all(20),
///     child: Text('Premium'),
///   ),
/// )
/// ```
///
/// The border is painted on top of the child's edges and takes no layout space,
/// so the widget is exactly the size of [child] plus [padding]. Give the child
/// at least `outlineWidth + gap + borderWidth` of inner padding (5 logical
/// pixels by default) if its content reaches the edges. The soft glow extends a
/// few pixels outside the widget.
class AnimatedMetallicBorder extends StatefulWidget {
  /// Creates an animated metallic border around [child].
  const AnimatedMetallicBorder({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.borderWidth = 2.5,
    this.outlineWidth,
    this.gap = 0,
    this.palette = MetallicPalette.gold,
    this.animate = true,
    this.speed = 1,
    this.reverse = false,
    this.respectReducedMotion = true,
    this.glowIntensity = 1,
    this.inwardGlow = true,
    this.showShadow = true,
    this.backgroundColor,
    this.padding = EdgeInsets.zero,
    this.clipChild = true,
  }) : assert(borderWidth >= 0),
       assert(outlineWidth == null || outlineWidth >= 0),
       assert(gap >= 0),
       assert(speed >= 0, 'Use reverse: true to run backwards.'),
       assert(glowIntensity >= 0);

  /// The widget to surround.
  final Widget child;

  /// Corner radii of the outside edge. Corners may differ.
  ///
  /// For a pill or a circle pass a large radius such as
  /// `BorderRadius.circular(999)`. Elliptical radii use their horizontal value
  /// for the border.
  final BorderRadius borderRadius;

  /// Width of the animated band.
  final double borderWidth;

  /// Width of the static line outside the animated band.
  ///
  /// Defaults to [borderWidth]. Use 0 to remove the line.
  final double? outlineWidth;

  /// Space between the static line and the animated band.
  final double gap;

  /// Colors of the border.
  final MetallicPalette palette;

  /// Whether the reflections move.
  ///
  /// Setting this to false freezes the current frame; setting it back to true
  /// continues from there.
  final bool animate;

  /// Playback speed multiplier. 1 is normal, 0 freezes.
  final double speed;

  /// Whether the motion runs backwards in time.
  final bool reverse;

  /// Whether to hold a still frame when the platform asks to disable
  /// animations (`MediaQueryData.disableAnimations`).
  final bool respectReducedMotion;

  /// Strength of the soft glow. 1 is normal, 0 disables it.
  final double glowIntensity;

  /// Whether the glow may spread inwards over the child.
  final bool inwardGlow;

  /// Whether to draw a dark edge under the static line.
  final bool showShadow;

  /// Optional fill behind [child] and [padding].
  final Color? backgroundColor;

  /// Space between the widget's edge and [child].
  final EdgeInsetsGeometry padding;

  /// Whether [child] is clipped to [borderRadius].
  final bool clipChild;

  @override
  State<AnimatedMetallicBorder> createState() => _AnimatedMetallicBorderState();
}

class _AnimatedMetallicBorderState extends State<AnimatedMetallicBorder>
    with SingleTickerProviderStateMixin {
  // Seconds of animation played. A notifier so only the border repaints.
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  bool _disableAnimations = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _syncTicker();
  }

  @override
  void didUpdateWidget(AnimatedMetallicBorder oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final Duration delta = elapsed - _lastTick;
    _lastTick = elapsed;
    final double seconds =
        delta.inMicroseconds / Duration.microsecondsPerSecond;
    _time.value += seconds * widget.speed * (widget.reverse ? -1 : 1);
  }

  void _syncTicker() {
    final bool shouldRun =
        widget.animate &&
        widget.speed > 0 &&
        !(_disableAnimations && widget.respectReducedMotion);
    if (shouldRun == _ticker.isActive) return;
    if (shouldRun) {
      _lastTick = Duration.zero;
      _ticker.start();
    } else {
      _ticker.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.palette.debugAssertIsValid());
    final Color? background = widget.backgroundColor;

    return RepaintBoundary(
      child: CustomPaint(
        foregroundPainter: MetallicBorderPainter(
          time: _time,
          borderRadius: widget.borderRadius,
          outlineWidth: widget.outlineWidth ?? widget.borderWidth,
          gap: widget.gap,
          borderWidth: widget.borderWidth,
          palette: widget.palette,
          showShadow: widget.showShadow,
          glowIntensity: widget.glowIntensity,
          inwardGlow: widget.inwardGlow,
        ),
        // The tree shape is the same for every configuration, so the child
        // keeps its State when options change.
        child: ClipRRect(
          borderRadius: widget.borderRadius,
          clipBehavior: widget.clipChild ? Clip.antiAlias : Clip.none,
          child: CustomPaint(
            painter: background == null
                ? null
                : _BackgroundPainter(background, widget.borderRadius),
            child: Padding(
              padding: widget.padding,
              child: RepaintBoundary(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

// Fills the shape without claiming hit tests, unlike DecoratedBox/ColoredBox.
class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter(this.color, this.borderRadius);

  final Color color;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    borderRadius.toRRect(Offset.zero & size),
    Paint()..color = color,
  );

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_BackgroundPainter old) =>
      old.color != color || old.borderRadius != borderRadius;
}
