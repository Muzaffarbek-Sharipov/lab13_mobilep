import 'package:flutter/material.dart';

import 'implicit_chain_demo.dart';

class StaggeredDemo extends StatefulWidget {
  const StaggeredDemo({super.key});

  @override
  State<StaggeredDemo> createState() => _StaggeredDemoState();
}

class _StaggeredDemoState extends State<StaggeredDemo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2));

  late final Animation<double> _opacity = Tween<double>(begin: 0, end: 1).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.25)),
  );
  late final Animation<double> _width = Tween<double>(begin: 50, end: 200).animate(
    CurvedAnimation(parent: _controller, curve: const Interval(0.25, 0.6, curve: Curves.easeOut)),
  );
  late final Animation<BorderRadius?> _radius = BorderRadiusTween(
    begin: BorderRadius.circular(4),
    end: BorderRadius.circular(75),
  ).animate(CurvedAnimation(parent: _controller, curve: const Interval(0.6, 0.8)));
  late final Animation<Color?> _color = ColorTween(begin: Colors.indigo, end: Colors.orange)
      .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.8, 1.0)));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered animation')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Opacity(
                  opacity: _opacity.value,
                  child: Container(
                    key: const Key('stagger-box'),
                    width: _width.value,
                    height: 150,
                    decoration: BoxDecoration(color: _color.value, borderRadius: _radius.value),
                  ),
                ),
              ),
            ),
          ),
          _Timeline(controller: _controller),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const StaggeredListDemo())),
                  icon: const Icon(Icons.view_list),
                  label: const Text('List entrance'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const ImplicitChainDemo())),
                  icon: const Icon(Icons.link),
                  label: const Text('Implicit only'),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller.isCompleted ? _controller.reverse() : _controller.forward(),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.controller});

  final AnimationController controller;

  static const _steps = [
    ('opacity', 0.0, 0.25),
    ('width', 0.25, 0.6),
    ('radius', 0.6, 0.8),
    ('colour', 0.8, 1.0),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) => Column(
            children: [
              for (final (name, from, to) in _steps)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      SizedBox(width: 64, child: Text(name, style: const TextStyle(fontSize: 12))),
                      Expanded(
                        child: Stack(
                          children: [
                            Container(height: 10, color: scheme.surfaceContainerHighest),
                            FractionallySizedBox(
                              widthFactor: to,
                              child: Container(
                                height: 10,
                                margin: EdgeInsets.only(left: (box.maxWidth - 64) * from),
                                decoration: BoxDecoration(
                                  color: controller.value >= from && controller.value <= to
                                      ? scheme.primary
                                      : scheme.primary.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                            Positioned(
                              left: (box.maxWidth - 66) * controller.value,
                              child: Container(width: 2, height: 10, color: scheme.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class StaggeredListDemo extends StatefulWidget {
  const StaggeredListDemo({super.key});

  @override
  State<StaggeredListDemo> createState() => _StaggeredListDemoState();
}

class _StaggeredListDemoState extends State<StaggeredListDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  static const _planets = [
    ('Mercury', 'closest to the sun', Icons.brightness_7),
    ('Venus', 'hottest planet', Icons.local_fire_department),
    ('Earth', 'you are here', Icons.public),
    ('Mars', 'the red one', Icons.terrain),
    ('Jupiter', 'biggest of all', Icons.blur_circular),
  ];

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staggered entrance'),
        actions: [
          IconButton(
            onPressed: () => _controller.forward(from: 0),
            icon: const Icon(Icons.replay),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (i, (name, info, icon)) in _planets.indexed)
            SlideTransition(
              position: Tween(begin: const Offset(-1.2, 0), end: Offset.zero).animate(
                CurvedAnimation(
                  parent: _controller,
                  curve: Interval(i * 0.1, i * 0.1 + 0.5, curve: Curves.easeOut),
                ),
              ),
              child: Card(
                child: ListTile(
                  leading: Icon(icon),
                  title: Text(name),
                  subtitle: Text(info),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
