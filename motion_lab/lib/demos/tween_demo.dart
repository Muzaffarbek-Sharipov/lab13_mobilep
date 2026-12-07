import 'dart:math' as math;

import 'package:flutter/material.dart';

const curves = <String, Curve>{
  'linear': Curves.linear,
  'easeIn': Curves.easeIn,
  'easeOutCubic': Curves.easeOutCubic,
  'elasticOut': Curves.elasticOut,
  'bounceOut': Curves.bounceOut,
};

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  void _run(Curve curve) => setState(() {
        _curve = curve;
        _target = _target == 0 ? 1 : 0;
      });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<Color?>(
              tween: ColorTween(begin: Colors.grey, end: _target == 0 ? Colors.grey : Colors.teal),
              duration: const Duration(seconds: 1),
              builder: (context, color, child) => Container(
                width: 320,
                height: 160,
                decoration: BoxDecoration(
                  color: color?.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: color ?? Colors.grey, width: 2),
                ),
                child: child,
              ),
              child: Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: _target),
                  duration: const Duration(seconds: 1),
                  curve: _curve,
                  builder: (context, value, child) => Transform.translate(
                    offset: Offset(value * 160 - 80, 0),
                    child: Transform.rotate(angle: value * 2 * math.pi, child: child),
                  ),
                  child: const FlutterLogo(size: 80),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text('curve shape', style: TextStyle(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            SizedBox(
              width: 200,
              height: 120,
              child: CustomPaint(painter: _CurvePlot(_curve, scheme.primary, scheme.outlineVariant)),
            ),
          ],
        ),
      ),
      floatingActionButton: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<Curve>(
                value: _curve,
                underline: const SizedBox(),
                items: [
                  for (final e in curves.entries)
                    DropdownMenuItem(value: e.value, child: Text(e.key)),
                ],
                onChanged: (c) => _run(c!),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _run(_curve),
                icon: const Icon(Icons.play_arrow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurvePlot extends CustomPainter {
  _CurvePlot(this.curve, this.color, this.gridColor);

  final Curve curve;
  final Color color;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final top = size.height * 0.2;
    final h = size.height * 0.6;
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, top + h), Offset(size.width, top + h), grid);
    canvas.drawLine(Offset(0, top), Offset(size.width, top), grid);

    final path = Path()..moveTo(0, top + h);
    for (var i = 1; i <= 100; i++) {
      final t = i / 100;
      path.lineTo(t * size.width, top + h - curve.transform(t) * h);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CurvePlot old) => old.curve != curve || old.color != color;
}
