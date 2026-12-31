import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The colors of an `AnimatedMetallicBorder`.
///
/// The animated band is not colored by position around the border. Each point
/// has a moving "wave height", and [colors] maps that height to a color: the
/// first color is the trough (usually darkest) and the last is the crest
/// (usually brightest).
@immutable
class MetallicPalette {
  /// Creates a palette.
  ///
  /// [colors] needs at least two entries. [stops], if given, must have the same
  /// length as [colors] and ascend within 0 to 1.
  const MetallicPalette({
    required this.colors,
    required this.outlineColor,
    this.stops,
  });

  /// Warm gold. The default.
  static const MetallicPalette gold = MetallicPalette(
    outlineColor: Color(0xFF7E6038),
    colors: [Color(0xFF231312), Color(0xFFF8CA3C), Color(0xFFFEF3DA)],
  );

  /// Cool silver.
  static const MetallicPalette silver = MetallicPalette(
    outlineColor: Color(0xFF6E7278),
    colors: [Color(0xFF1C1D21), Color(0xFFC9CED6), Color(0xFFFFFFFF)],
  );

  /// Reddish bronze.
  static const MetallicPalette bronze = MetallicPalette(
    outlineColor: Color(0xFF6B4226),
    colors: [Color(0xFF1F0F0A), Color(0xFFCD7F32), Color(0xFFF6D2B0)],
  );

  /// Colors of the animated band, from wave trough to wave crest.
  final List<Color> colors;

  /// Position of each of [colors] in the 0 to 1 wave height range.
  ///
  /// Evenly spaced when null.
  final List<double>? stops;

  /// Color of the static line around the outside of the animated band.
  final Color outlineColor;

  /// Asserts that [colors] and [stops] are usable. Always returns true.
  bool debugAssertIsValid() {
    assert(
      colors.length >= 2,
      'MetallicPalette.colors needs 2 or more colors.',
    );
    assert(() {
      final List<double>? s = stops;
      if (s == null) return true;
      if (s.length != colors.length) return false;
      for (int i = 0; i < s.length; i++) {
        if (s[i] < 0 || s[i] > 1) return false;
        if (i > 0 && s[i] < s[i - 1]) return false;
      }
      return true;
    }(), 'MetallicPalette.stops must match colors and ascend within 0..1.');
    return true;
  }

  @override
  bool operator ==(Object other) =>
      other is MetallicPalette &&
      other.outlineColor == outlineColor &&
      listEquals(other.colors, colors) &&
      listEquals(other.stops, stops);

  @override
  int get hashCode => Object.hash(
    outlineColor,
    Object.hashAll(colors),
    stops == null ? null : Object.hashAll(stops!),
  );
}
