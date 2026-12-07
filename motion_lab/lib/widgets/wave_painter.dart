import 'dart:math' as math;

import 'package:flutter/material.dart';

class WavePainter extends CustomPainter {
  WavePainter(this.progress, this.color, {this.amplitude = 20, this.phase = 0})
      : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final double amplitude;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x++) {
      final y = size.height / 2 +
          math.sin((x / size.width + progress.value + phase) * 2 * math.pi) * amplitude;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.amplitude != amplitude;
}
