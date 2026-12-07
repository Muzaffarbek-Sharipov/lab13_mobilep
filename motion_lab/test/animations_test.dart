import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/main.dart';

void main() {
  testWidgets('home lists the demos', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Motion Lab'), findsOneWidget);
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsWidgets);
  });
}
