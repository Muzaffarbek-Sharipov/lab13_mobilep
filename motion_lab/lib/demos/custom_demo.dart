import 'package:flutter/material.dart';

import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo> with TickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  late final AnimationController _dots =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  double _target = 0.75;

  @override
  void dispose() {
    _controller.dispose();
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Custom animation')),
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 260,
            child: CustomPaint(
              painter: WavePainter(_controller, Colors.teal.withValues(alpha: 0.35),
                  amplitude: 14, phase: 0.3),
              child: CustomPaint(
                painter: WavePainter(_controller, Colors.teal),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, -0.6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 200,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: _target),
                    duration: const Duration(milliseconds: 1400),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => CustomPaint(
                      painter: RingPainter(
                        value,
                        color: Colors.teal,
                        track: scheme.surfaceContainerHighest,
                      ),
                      child: Center(
                        child: Text(
                          '${(value * 100).round()}%',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SegmentedButton<double>(
                  segments: const [
                    ButtonSegment(value: 0.25, label: Text('25')),
                    ButtonSegment(value: 0.5, label: Text('50')),
                    ButtonSegment(value: 0.75, label: Text('75')),
                    ButtonSegment(value: 1.0, label: Text('100')),
                  ],
                  selected: {_target},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() => _target = s.first),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: 90,
                  height: 30,
                  child: CustomPaint(painter: DotsPainter(_dots, scheme.primary)),
                ),
                const SizedBox(height: 8),
                Text('loading…', style: TextStyle(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
