import 'package:animated_metallic_border/animated_metallic_border.dart';
import 'package:flutter/material.dart';

void main() => runApp(const ExampleApp());

/// Root of the example.
class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AnimatedMetallicBorder',
      theme: ThemeData.dark(),
      home: const DefaultTabController(length: 2, child: _Home()),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Metallic borders'),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Gallery'),
            Tab(text: 'Playground'),
          ],
        ),
      ),
      body: const SafeArea(
        child: TabBarView(children: [_Gallery(), _Playground()]),
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        _Demo('Default', AnimatedMetallicBorder(child: _Label('Premium'))),
        _Demo(
          'Gold',
          AnimatedMetallicBorder(
            palette: MetallicPalette.gold,
            child: _Label('Gold member'),
          ),
        ),
        _Demo(
          'Silver',
          AnimatedMetallicBorder(
            palette: MetallicPalette.silver,
            child: _Label('Silver member'),
          ),
        ),
        _Demo(
          'Bronze',
          AnimatedMetallicBorder(
            palette: MetallicPalette.bronze,
            child: _Label('Bronze member'),
          ),
        ),
        _Demo(
          'Custom palette',
          AnimatedMetallicBorder(
            palette: MetallicPalette(
              outlineColor: Color(0xFF2B3A67),
              colors: [
                Color(0xFF0B1026),
                Color(0xFF3D6BFF),
                Color(0xFFB388FF),
                Color(0xFFE8F0FF),
              ],
              stops: [0, 0.4, 0.75, 1],
            ),
            child: _Label('Sapphire'),
          ),
        ),
        _Demo(
          'Thin (1.2)',
          AnimatedMetallicBorder(borderWidth: 1.2, child: _Label('Thin')),
        ),
        _Demo(
          'Thick (5) with a gap',
          AnimatedMetallicBorder(
            borderWidth: 5,
            outlineWidth: 2,
            gap: 3,
            child: _Label('Thick'),
          ),
        ),
        _Demo(
          'Square corners',
          AnimatedMetallicBorder(
            borderRadius: BorderRadius.zero,
            child: _Label('Radius 0'),
          ),
        ),
        _Demo(
          'Individual corners',
          AnimatedMetallicBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(40),
              bottomRight: Radius.circular(40),
              topRight: Radius.circular(8),
              bottomLeft: Radius.circular(8),
            ),
            child: _Label('Leaf'),
          ),
        ),
        _Demo(
          'Circle',
          AnimatedMetallicBorder(
            borderRadius: BorderRadius.all(Radius.circular(999)),
            padding: EdgeInsets.all(5),
            child: CircleAvatar(
              radius: 36,
              child: Icon(Icons.person, size: 36),
            ),
          ),
        ),
        _Demo(
          'Pill button (tappable)',
          AnimatedMetallicBorder(
            borderRadius: BorderRadius.all(Radius.circular(999)),
            child: _PillButton(),
          ),
        ),
        _Demo(
          'Animation disabled',
          AnimatedMetallicBorder(animate: false, child: _Label('Still')),
        ),
        _Demo(
          'Half speed',
          AnimatedMetallicBorder(speed: 0.5, child: _Label('0.5x')),
        ),
        _Demo(
          'Triple speed, reversed',
          AnimatedMetallicBorder(
            speed: 3,
            reverse: true,
            child: _Label('3x reverse'),
          ),
        ),
        _Demo(
          'No glow over the child',
          AnimatedMetallicBorder(
            inwardGlow: false,
            showShadow: false,
            backgroundColor: Colors.white,
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock, color: Colors.black87),
                SizedBox(width: 8),
                Text('Unlock', style: TextStyle(color: Colors.black87)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Demo extends StatelessWidget {
  const _Demo(this.title, this.child);

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF17171A),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        child: Text(text, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton();

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
      ),
      onPressed: () => ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tapped'))),
      child: const Text('Upgrade'),
    );
  }
}

class _Settings {
  const _Settings({
    this.palette = MetallicPalette.gold,
    this.width = 2.5,
    this.radius = 24,
    this.speed = 1,
    this.glow = 1,
    this.animate = true,
    this.reverse = false,
  });

  final MetallicPalette palette;
  final double width;
  final double radius;
  final double speed;
  final double glow;
  final bool animate;
  final bool reverse;

  _Settings copyWith({
    MetallicPalette? palette,
    double? width,
    double? radius,
    double? speed,
    double? glow,
    bool? animate,
    bool? reverse,
  }) {
    return _Settings(
      palette: palette ?? this.palette,
      width: width ?? this.width,
      radius: radius ?? this.radius,
      speed: speed ?? this.speed,
      glow: glow ?? this.glow,
      animate: animate ?? this.animate,
      reverse: reverse ?? this.reverse,
    );
  }
}

class _Playground extends StatefulWidget {
  const _Playground();

  @override
  State<_Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<_Playground> {
  final ValueNotifier<_Settings> _settings = ValueNotifier(const _Settings());

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<_Settings>(
      valueListenable: _settings,
      builder: (context, s, _) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: AnimatedMetallicBorder(
                palette: s.palette,
                borderWidth: s.width,
                borderRadius: BorderRadius.circular(s.radius),
                speed: s.speed,
                glowIntensity: s.glow,
                animate: s.animate,
                reverse: s.reverse,
                child: const SizedBox(
                  width: 260,
                  height: 150,
                  child: ColoredBox(
                    color: Color(0xFF17171A),
                    child: Center(child: Text('Preview')),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SegmentedButton<MetallicPalette>(
              segments: const [
                ButtonSegment(value: MetallicPalette.gold, label: Text('Gold')),
                ButtonSegment(
                  value: MetallicPalette.silver,
                  label: Text('Silver'),
                ),
                ButtonSegment(
                  value: MetallicPalette.bronze,
                  label: Text('Bronze'),
                ),
              ],
              selected: {s.palette},
              onSelectionChanged: (v) =>
                  _settings.value = s.copyWith(palette: v.first),
            ),
            _slider(
              'Border width',
              s.width,
              0.5,
              8,
              (v) => _settings.value = s.copyWith(width: v),
            ),
            _slider(
              'Corner radius',
              s.radius,
              0,
              75,
              (v) => _settings.value = s.copyWith(radius: v),
            ),
            _slider(
              'Speed',
              s.speed,
              0,
              4,
              (v) => _settings.value = s.copyWith(speed: v),
            ),
            _slider(
              'Glow',
              s.glow,
              0,
              3,
              (v) => _settings.value = s.copyWith(glow: v),
            ),
            SwitchListTile(
              title: const Text('Animate'),
              value: s.animate,
              onChanged: (v) => _settings.value = s.copyWith(animate: v),
            ),
            SwitchListTile(
              title: const Text('Reverse'),
              value: s.reverse,
              onChanged: (v) => _settings.value = s.copyWith(reverse: v),
            ),
          ],
        );
      },
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text('$label: ${value.toStringAsFixed(1)}'),
        Slider(value: value, min: min, max: max, onChanged: onChanged),
      ],
    );
  }
}
