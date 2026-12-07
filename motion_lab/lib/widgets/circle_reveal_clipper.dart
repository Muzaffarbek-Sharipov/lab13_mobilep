import 'dart:math' as math;

import 'package:flutter/material.dart';

class CircleRevealClipper extends CustomClipper<Path> {
  CircleRevealClipper(this.center, this.progress) : super(reclip: progress);

  final Offset center;
  final Animation<double> progress;

  @override
  Path getClip(Size size) {
    final corners = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    final maxRadius = corners.map((c) => (c - center).distance).reduce(math.max);
    final radius = Curves.easeInOutCubic.transform(progress.value) * maxRadius;
    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(CircleRevealClipper oldClipper) => oldClipper.center != center;
}
