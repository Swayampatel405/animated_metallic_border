# animated_metallic_border

A liquid-metal animated border for any Flutter widget: flowing reflections, a
soft glow and specular highlights. Pure Dart, no shaders, no dependencies
beyond Flutter.

Use it to draw attention to premium cards, avatars, upgrade buttons and badges
without writing a `CustomPainter`.

<!-- TODO: add a GIF of the example app and link it with an absolute URL. -->

## Features

- Gold, silver and bronze palettes, or your own colors and stops.
- Rounded rectangles, pills, circles and individual corner radii.
- Adjustable band width, outline width, gap and glow.
- Speed, reverse, pause and resume, or a completely still border.
- Holds still when the system asks to disable animations.
- Animating repaints only the border; your child is not rebuilt or repainted.
- Takes no layout space and does not intercept gestures.

## Installation

The package is not on pub.dev yet. Add it from GitHub:

```yaml
dependencies:
  animated_metallic_border:
    git:
      url: https://github.com/Swayampatel405/animated_metallic_border.git
```

Then run `flutter pub get`.

## Basic usage

```dart
import 'package:animated_metallic_border/animated_metallic_border.dart';

AnimatedMetallicBorder(
  child: Container(
    padding: const EdgeInsets.all(20),
    child: const Text('Premium'),
  ),
)
```

The border is painted **over** the edge of the child and adds no size. With the
default widths it covers the outer 5 logical pixels, so give content that close
to the edge some padding. The glow extends a few pixels outside the widget, so
an ancestor that clips tightly will cut it off.

## Configuration

```dart
AnimatedMetallicBorder(
  borderWidth: 2,
  borderRadius: BorderRadius.circular(20),
  speed: 0.75,
  palette: const MetallicPalette(
    outlineColor: Color(0xFF8A6D1D),
    colors: [Color(0xFF2A1C05), Color(0xFFB8860B), Color(0xFFFFF1A8)],
  ),
  child: const MyWidget(),
)
```

Circle or pill: use a large radius.

```dart
AnimatedMetallicBorder(
  borderRadius: const BorderRadius.all(Radius.circular(999)),
  padding: const EdgeInsets.all(5),
  child: const CircleAvatar(radius: 36),
)
```

### Palettes

| Palette | Use |
|---|---|
| `MetallicPalette.gold` | Warm gold, the default |
| `MetallicPalette.silver` | Cool silver |
| `MetallicPalette.bronze` | Reddish bronze |
| `MetallicPalette(...)` | Your own `colors`, `outlineColor` and optional `stops` |

```dart
AnimatedMetallicBorder(
  palette: MetallicPalette.silver,
  child: const MyWidget(),
)
```

### `AnimatedMetallicBorder`

| Property | Default | Description |
|---|---|---|
| `child` | required | Widget to surround |
| `borderRadius` | circular 24 | Radius of the outside edge |
| `borderWidth` | `2.5` | Width of the animated band |
| `outlineWidth` | `borderWidth` | Width of the static outer line, `0` removes it |
| `gap` | `0` | Space between outline and band |
| `palette` | `MetallicPalette.gold` | Colors |
| `animate` | `true` | `false` freezes the current frame |
| `speed` | `1` | Speed multiplier |
| `reverse` | `false` | Run the motion backwards |
| `respectReducedMotion` | `true` | Hold still if animations are disabled |
| `glowIntensity` | `1` | Glow strength, `0` disables it |
| `inwardGlow` | `true` | Let the glow spread over the child |
| `showShadow` | `true` | Dark edge under the outline |
| `backgroundColor` | none | Fill behind the child and padding |
| `padding` | zero | Space around the child |
| `clipChild` | `true` | Clip the child to `borderRadius` |

### `MetallicPalette`

| Property | Description |
|---|---|
| `colors` | Two or more colors, from wave trough (dark) to crest (bright) |
| `stops` | Optional positions for `colors`, ascending within 0 to 1 |
| `outlineColor` | Color of the static outer line |

The colors are not laid out around the border. Every point has a moving wave
height, and `colors` maps that height to a color.

## Animation behavior

The motion is several overlapping waves with different periods, so there is no
single loop duration or easing curve. Control it with `speed` and `reverse`.

The ticker pauses with `TickerMode` (for example on covered routes). A border
that is scrolled out of view but still built keeps animating.

In widget tests, `pumpAndSettle()` never completes while a border is animating.
Use `pump(duration)` or set `animate: false`.

## Performance

Each frame computes 200 color samples and draws a blurred stroke per border.
This suits a handful of highlighted elements, not every row of a long list.

## Accessibility

The border is decorative and adds no semantics. When
`MediaQueryData.disableAnimations` is true it stays still, unless you set
`respectReducedMotion: false`. Do not use the border as the only way to convey
that something is premium or selected.

## Platforms

| Platform | Status |
|---|---|
| Android | Run on a physical device (Android 16, Impeller) |
| iOS, macOS, web | Example builds; not yet run |
| Windows, Linux | Not tested |

## Example app

The [example](example) directory has a gallery of variants and a playground
with live controls.

```sh
git clone https://github.com/Swayampatel405/animated_metallic_border.git
cd animated_metallic_border/example
flutter run
```

## Testing

```sh
flutter test
flutter test --exclude-tags golden   # outside macOS
```

The golden images were rendered on macOS.

## Links

- [Repository](https://github.com/Swayampatel405/animated_metallic_border)
- [Issue tracker](https://github.com/Swayampatel405/animated_metallic_border/issues)

## License

MIT. See [LICENSE](LICENSE).
