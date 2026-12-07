import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo> with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(vsync: this);
  late final AnimationController _drop = AnimationController(vsync: this);

  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation = const AlwaysStoppedAnimation(Alignment.center);
  bool _bounced = true;
  bool _flung = false;
  Size _area = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _dragAlignment = _animation.value);
      if (_flung && (_dragAlignment.x.abs() > 2.2 || _dragAlignment.y.abs() > 2.2)) {
        _flung = false;
        _controller.stop();
        Future.microtask(_comeBack);
      }
    });
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && _flung) {
        _flung = false;
        _runSpring(Offset.zero, _area);
      }
    });
    _drop.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_bounced) {
        _bounced = true;
        const spring = SpringDescription(mass: 1, stiffness: 400, damping: 6);
        _drop.animateWith(SpringSimulation(spring, 1, 1, -4));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation = _controller.drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    final velocity =
        Offset(pixelsPerSecond.dx / size.width, pixelsPerSecond.dy / size.height).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _release(Offset pixelsPerSecond, Size size) {
    if (pixelsPerSecond.distance < 1500) {
      _runSpring(pixelsPerSecond, size);
      return;
    }
    final v = Offset(pixelsPerSecond.dx / (size.width / 2), pixelsPerSecond.dy / (size.height / 2));
    final speed = v.distance;
    final direction = Alignment(v.dx / speed, v.dy / speed);
    _animation = _controller.drive(
      AlignmentTween(begin: _dragAlignment, end: _dragAlignment + direction),
    );
    _flung = true;
    _controller.animateWith(
      FrictionSimulation(0.2, 0, speed, tolerance: const Tolerance(velocity: 0.5)),
    );
  }

  void _comeBack() {
    if (!mounted) return;
    setState(() => _dragAlignment = const Alignment(0, -2.2));
    _runSpring(Offset.zero, _area);
  }

  void _dropBall() {
    _bounced = false;
    _drop.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring')),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final size = _area = box.biggest;
                return GestureDetector(
                  onPanDown: (_) {
                    _flung = false;
                    _controller.stop();
                  },
                  onPanUpdate: (details) => setState(() {
                    _dragAlignment += Alignment(
                      details.delta.dx / (size.width / 2),
                      details.delta.dy / (size.height / 2),
                    );
                  }),
                  onPanEnd: (details) => _release(details.velocity.pixelsPerSecond, size),
                  child: Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: const BoxDecoration(color: Colors.transparent),
                    child: Stack(
                      children: [
                        Center(
                          child: Icon(Icons.add, size: 40, color: scheme.outlineVariant),
                        ),
                        Align(
                          alignment: _dragAlignment,
                          child: const Card(
                            elevation: 6,
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: FlutterLogo(size: 96),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          top: 12,
                          child: Text('drag and let go, or flick it away',
                              style: TextStyle(color: scheme.onSurfaceVariant)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            height: 230,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(32),
                    border: Border(bottom: BorderSide(color: scheme.primary, width: 4)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, box) => AnimatedBuilder(
                      animation: _drop,
                      builder: (context, child) => Stack(
                        children: [
                          Positioned(
                            left: 8,
                            top: _drop.value * (box.maxHeight - 48),
                            child: child!,
                          ),
                        ],
                      ),
                      child: Container(
                        key: const Key('ball'),
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: Alignment(-0.4, -0.4),
                            colors: [Color(0xFFFFD08A), Color(0xFFF97316)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Gravity, then a bounce',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'GravitySimulation(2.0, 0, 1, 0) drops the ball, '
                        'a SpringSimulation bounces it on the floor.',
                        style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _dropBall,
                        icon: const Icon(Icons.arrow_downward),
                        label: const Text('Drop'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
