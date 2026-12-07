import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

import 'home_screen.dart';
import 'theme.dart';
import 'widgets/phone_frame.dart';

void main() {
  timeDilation = 1.0;
  runApp(const MotionLabApp());
}

class MotionLabApp extends StatelessWidget {
  const MotionLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'Motion Lab',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: mode,
        themeAnimationDuration: Duration.zero,
        builder: (context, child) => PhoneFrame(child: child!),
        home: const HomeScreen(),
      ),
    );
  }
}
