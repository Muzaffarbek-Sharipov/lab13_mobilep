import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/demos/tween_demo.dart';
import 'package:motion_lab/main.dart';

Widget app(Widget home) => MaterialApp(home: home);

void main() {
  testWidgets('home lists the demos', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Motion Lab'), findsOneWidget);
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsWidgets);
  });

  group('implicit and tween', () {
    testWidgets('box grows from 100 to 220 after a tap', (tester) async {
      await tester.pumpWidget(app(const ImplicitDemo()));
      final box = find.byKey(const Key('box'));
      expect(tester.getSize(box).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final middle = tester.getSize(box).width;
      expect(middle, greaterThan(100));
      expect(middle, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 220);
    });

    testWidgets('text fades in to full opacity', (tester) async {
      await tester.pumpWidget(app(const ImplicitDemo()));
      final fade = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value, closeTo(0.2, 0.001));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
    });

    testWidgets('counter swaps its number through AnimatedSwitcher', (tester) async {
      await tester.pumpWidget(app(const ImplicitDemo()));
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('0'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('0'), findsNothing);
    });

    testWidgets('curve picker lists five curves and runs the tween', (tester) async {
      await tester.pumpWidget(app(const TweenDemo()));
      await tester.tap(find.byType(DropdownButton<Curve>));
      await tester.pumpAndSettle();
      for (final name in curves.keys) {
        expect(find.text(name), findsWidgets);
      }
      await tester.tap(find.text('bounceOut').last);
      await tester.pumpAndSettle();
      final logo = tester.getCenter(find.byType(FlutterLogo));
      final stage = tester.getCenter(find.byType(Container).first);
      expect(logo.dx - stage.dx, closeTo(80, 1));
    });
  });

  group('explicit', () {
    testWidgets('forward is at 50 % after one of two seconds', (tester) async {
      await tester.pumpWidget(app(const ExplicitDemo()));
      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('50 %'), findsOneWidget);
      expect(find.text('status: forward'), findsOneWidget);
    });

    testWidgets('staggered box ends 200 wide', (tester) async {
      await tester.pumpWidget(app(const StaggeredDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(const Key('stagger-box'))).width, 200);
    });

    testWidgets('dropped ball reaches the floor and settles there', (tester) async {
      await tester.pumpWidget(app(const PhysicsDemo()));
      final ball = find.byKey(const Key('ball'));
      final start = tester.getTopLeft(ball).dy;
      await tester.tap(find.text('Drop'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.getTopLeft(ball).dy, greaterThan(start));
      await tester.pumpAndSettle();
      final floor = tester.getTopLeft(ball).dy;
      expect(floor - start, greaterThan(100));
    });
  });
}
