import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme.bodyLarge!;
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedPadding(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              padding: EdgeInsets.all(_big ? 4 : 24),
              child: AnimatedContainer(
                key: const Key('box'),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                width: _big ? 220 : 100,
                height: _big ? 220 : 100,
                decoration: BoxDecoration(
                  color: _big ? Colors.teal : Colors.orange,
                  borderRadius: BorderRadius.circular(_big ? 48 : 8),
                  boxShadow: [
                    BoxShadow(
                      color: (_big ? Colors.teal : Colors.orange).withValues(alpha: 0.35),
                      blurRadius: _big ? 30 : 10,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            AnimatedOpacity(
              opacity: _big ? 1.0 : 0.2,
              duration: const Duration(milliseconds: 400),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 400),
                style: _big
                    ? text.copyWith(fontSize: 26, fontWeight: FontWeight.w800, color: scheme.primary)
                    : text.copyWith(fontSize: 16, fontWeight: FontWeight.w400, color: scheme.onSurface),
                child: const Text('Hello, motion!'),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 240,
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(22),
              ),
              child: AnimatedAlign(
                alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
                child: CircleAvatar(radius: 18, backgroundColor: scheme.primary),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.filledTonal(
                  onPressed: () => setState(() => _count--),
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 72,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: animation, child: child),
                      ),
                      child: Text(
                        '$_count',
                        key: ValueKey(_count),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => setState(() => _count++),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
