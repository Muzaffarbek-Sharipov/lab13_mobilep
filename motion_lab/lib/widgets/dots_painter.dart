import 'dart:math' as math;

import 'package:flutter/material.dart';

class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final gap = size.width / 3;
    final maxRadius = math.min(gap, size.height) / 2 - 2;
    for (var i = 0; i < 3; i++) {
      final wave = math.sin((progress.value + i / 3) * 2 * math.pi);
      final radius = maxRadius * (0.55 + 0.45 * wave);
      canvas.drawCircle(
        Offset(gap * i + gap / 2, size.height / 2),
        radius,
        Paint()..color = color.withValues(alpha: 0.5 + 0.5 * (wave + 1) / 2),
      );
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
