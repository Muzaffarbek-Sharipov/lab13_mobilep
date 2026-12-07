import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/shopping_list_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/demos/tween_demo.dart';
import 'package:motion_lab/demos/implicit_chain_demo.dart';
import 'package:motion_lab/main.dart';
import 'package:motion_lab/theme.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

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

  group('hero and lists', () {
    testWidgets('new item slides in and can be deleted', (tester) async {
      await tester.pumpWidget(app(const AnimatedListDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Item 4'), findsOneWidget);

      await tester.pumpAndSettle();
      final tile = find.ancestor(of: find.text('Item 4'), matching: find.byType(ListTile));
      await tester.tap(find.descendant(of: tile, matching: find.byIcon(Icons.delete)));
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('first box flies to its detail page', (tester) async {
      await tester.pumpWidget(app(const HeroDemo()));
      await tester.tap(find.byType(Hero).first);
      await tester.pumpAndSettle();
      expect(find.text('box-0'), findsOneWidget);
      expect(find.text('Coral'), findsOneWidget);
    });

    testWidgets('shopping list adds, counts and clears one by one', (tester) async {
      await tester.pumpWidget(app(const ShoppingListDemo()));
      expect(find.text('4 items'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Coffee');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('5 items'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove Milk'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('removing…'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Milk'), findsNothing);

      await tester.tap(find.text('Clear all'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('removing…'), findsWidgets);
      await tester.pumpAndSettle();
      expect(find.text('Nothing to buy. Add something above.'), findsOneWidget);
    });
  });

  group('custom', () {
    test('ring repaints only when the sweep changes', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    testWidgets('custom demo paints a wave for a second without errors', (tester) async {
      await tester.pumpWidget(app(const CustomDemo()));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is WavePainter),
        findsWidgets,
      );
    });

    testWidgets('ring animates up to 75 %', (tester) async {
      await tester.pumpWidget(app(const CustomDemo()));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('75%'), findsOneWidget);
      await tester.tap(find.text('100'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('100%'), findsOneWidget);
    });
  });

  group('stretch', () {
    testWidgets('theme switches with a circle that grows from the tap', (tester) async {
      addTearDown(() => themeMode.value = ThemeMode.light);
      await tester.pumpWidget(const MotionLabApp());
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.byIcon(Icons.dark_mode_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(ClipPath), findsOneWidget);
      expect(themeMode.value, ThemeMode.light);

      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.byType(ClipPath), findsNothing);
      expect(themeMode.value, ThemeMode.dark);
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    });

    testWidgets('implicit only chain reaches the same end state', (tester) async {
      await tester.pumpWidget(app(const ImplicitChainDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(const Key('chain-box'))).width, 200);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byKey(const Key('chain-box'))).width, 50);
    });

    testWidgets('a fast fling throws the card away and it comes back', (tester) async {
      await tester.pumpWidget(app(const PhysicsDemo()));
      final card = find.byType(Card);
      final home = tester.getCenter(card);

      await tester.fling(card, const Offset(300, 0), 3000);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getCenter(card).dx, greaterThan(home.dx + 150));

      await tester.pumpAndSettle();
      expect(tester.getCenter(card).dx, closeTo(home.dx, 1));
      expect(tester.getCenter(card).dy, closeTo(home.dy, 1));
    });
  });
}
