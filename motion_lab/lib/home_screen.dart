import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

import 'demos/animated_list_demo.dart';
import 'demos/custom_demo.dart';
import 'demos/designer_demo.dart';
import 'demos/explicit_demo.dart';
import 'demos/hero_demo.dart';
import 'demos/implicit_demo.dart';
import 'demos/physics_demo.dart';
import 'demos/precanned_demo.dart';
import 'demos/staggered_demo.dart';
import 'demos/tween_demo.dart';
import 'widgets/wave_painter.dart';

enum Family {
  implicit('implicit', Color(0xFF14B8A6)),
  controller('controller', Color(0xFFF59E0B)),
  designer('designer', Color(0xFFEC4899));

  const Family(this.label, this.color);
  final String label;
  final Color color;
}

class Demo {
  const Demo(this.title, this.api, this.icon, this.family, this.builder);
  final String title;
  final String api;
  final IconData icon;
  final Family family;
  final WidgetBuilder builder;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static final demos = <Demo>[
    Demo('1 · Tween', 'Tween<double>, ColorTween', Icons.linear_scale, Family.implicit,
        (_) => const TweenDemo()),
    Demo('2 · Physics', 'SpringSimulation', Icons.sports_baseball_outlined, Family.controller,
        (_) => const PhysicsDemo()),
    Demo('3 · Pre-canned', 'OpenContainer, FadeThrough', Icons.auto_awesome_motion_outlined,
        Family.controller, (_) => const PrecannedDemo()),
    Demo('4 · Implicit', 'AnimatedContainer, AnimatedOpacity', Icons.crop_square_rounded,
        Family.implicit, (_) => const ImplicitDemo()),
    Demo('5 · Explicit', 'AnimationController', Icons.rotate_right, Family.controller,
        (_) => const ExplicitDemo()),
    Demo('6 · Custom', 'CustomPainter', Icons.waves, Family.controller,
        (_) => const CustomDemo()),
    Demo('7 · Lottie / Rive', 'Lottie.asset, RiveAnimation', Icons.favorite_border,
        Family.designer, (_) => const DesignerDemo()),
    Demo('8 · Shared element', 'Hero', Icons.flight_takeoff, Family.controller,
        (_) => const HeroDemo()),
    Demo('9 · Staggered', 'Interval', Icons.stacked_bar_chart, Family.controller,
        (_) => const StaggeredDemo()),
    Demo('10 · Animated list', 'AnimatedList, AnimatedGrid', Icons.playlist_add, Family.controller,
        (_) => const AnimatedListDemo()),
  ];

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();
  late final AnimationController _wave =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  @override
  void dispose() {
    _entrance.dispose();
    _wave.dispose();
    super.dispose();
  }

  void _toggleSlowMotion() {
    setState(() => timeDilation = timeDilation == 1.0 ? 5.0 : 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final demos = HomeScreen.demos;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Header(
              wave: _wave,
              slow: timeDilation > 1,
              onSlowMotion: _toggleSlowMotion,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverList.builder(
              itemCount: demos.length,
              itemBuilder: (context, i) {
                final start = i * 0.06;
                final curved = CurvedAnimation(
                  parent: _entrance,
                  curve: Interval(start, start + 0.45, curve: Curves.easeOutCubic),
                );
                return FadeTransition(
                  opacity: curved,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0.25, 0), end: Offset.zero)
                        .animate(curved),
                    child: _DemoCard(demo: demos[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.wave, required this.slow, required this.onSlowMotion});

  final Animation<double> wave;
  final bool slow;
  final VoidCallback onSlowMotion;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: dark
                      ? const [Color(0xFF134E4A), Color(0xFF111827)]
                      : const [Color(0xFF0F766E), Color(0xFF1E1B4B)],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 44,
            child: CustomPaint(
              painter: WavePainter(wave, Colors.white.withValues(alpha: 0.07),
                  amplitude: 8, phase: 0.35),
              child: CustomPaint(
                painter: WavePainter(wave, Colors.white.withValues(alpha: 0.1), amplitude: 6),
              ),
            ),
          ),
          _content(context),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 20, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Motion Lab',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
              ),
              _Pill(
                icon: slow ? Icons.slow_motion_video : Icons.speed,
                label: slow ? '5×' : '1×',
                onTap: onSlowMotion,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Ten kinds of animation, one screen each',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 15),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            children: [
              for (final f in Family.values)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(backgroundColor: f.color, radius: 4),
                      const SizedBox(width: 6),
                      Text(f.label, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.16),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({required this.demo});

  final Demo demo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = demo.family.color;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: demo.builder)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(demo.icon, color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(demo.title,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        demo.api,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(demo.family.label,
                      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: theme.colorScheme.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
