import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo> with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  StateMachineController? _rive;
  SMITrigger? _bump;
  bool _liked = false;
  int _bumps = 0;

  @override
  void dispose() {
    _lottie.dispose();
    _rive?.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.forward();
    } else {
      _lottie.reverse();
    }
  }

  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(artboard, 'bumpy');
    if (controller == null) return;
    artboard.addController(controller);
    _rive = controller;
    _bump = controller.findInput<bool>('bump') as SMITrigger?;
  }

  void _hitBump() {
    _bump?.fire();
    setState(() => _bumps++);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(
            title: 'Lottie',
            subtitle: 'exported from After Effects as JSON',
            child: Column(
              children: [
                GestureDetector(
                  onTap: _toggleLike,
                  child: Lottie.asset(
                    'assets/lottie/heart.json',
                    controller: _lottie,
                    height: 180,
                    onLoaded: (composition) => _lottie.duration = composition.duration,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _toggleLike,
                      icon: Icon(_liked ? Icons.favorite : Icons.favorite_border),
                      label: Text(_liked ? 'Liked' : 'Like'),
                    ),
                    const SizedBox(width: 12),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) => SlideTransition(
                        position: Tween(begin: const Offset(0, 0.6), end: Offset.zero)
                            .animate(animation),
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                      child: Text(
                        '${_liked ? 42 : 41} likes',
                        key: ValueKey(_liked),
                        style: text.titleMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'Rive',
            subtitle: 'a .riv file with its own state machine',
            child: Column(
              children: [
                SizedBox(
                  height: 220,
                  child: GestureDetector(
                    onTap: _hitBump,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: RiveAnimation.asset(
                        'assets/rive/vehicles.riv',
                        fit: BoxFit.contain,
                        onInit: _onRiveInit,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: _hitBump,
                      icon: const Icon(Icons.bolt),
                      label: const Text('Bump the truck'),
                    ),
                    const SizedBox(width: 12),
                    Text('$_bumps bumps', style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.subtitle, required this.child});

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Center(child: child),
        ],
      ),
    );
  }
}
