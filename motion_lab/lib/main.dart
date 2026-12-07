import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

import 'home_screen.dart';

void main() {
  timeDilation = 1.0;
  runApp(const MotionLabApp());
}

final themeMode = ValueNotifier(ThemeMode.light);

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF0F766E),
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: brightness == Brightness.light
        ? const Color(0xFFF7F4EF)
        : const Color(0xFF10141A),
    appBarTheme: const AppBarTheme(centerTitle: false, scrolledUnderElevation: 0),
    cardTheme: const CardThemeData(elevation: 0),
  );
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
        home: const HomeScreen(),
      ),
    );
  }
}
