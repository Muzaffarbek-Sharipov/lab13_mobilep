import 'dart:math' as math;

import 'package:flutter/material.dart';

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width < 900) return child;

    final size = Size(412, math.min(892, media.size.height - 48));
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F766E), Color(0xFF1E1B4B)],
        ),
      ),
      child: Center(
        child: Container(
          width: size.width,
          height: size.height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: Colors.black, width: 6),
            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 40, offset: Offset(0, 20))],
          ),
          child: MediaQuery(
            data: media.copyWith(size: Size(size.width - 12, size.height - 12)),
            child: child,
          ),
        ),
      ),
    );
  }
}
