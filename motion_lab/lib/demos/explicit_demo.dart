import 'package:flutter/material.dart';

class ExplicitDemo extends StatefulWidget {
  const ExplicitDemo({super.key});

  @override
  State<ExplicitDemo> createState() => _ExplicitDemoState();
}

class _ExplicitDemoState extends State<ExplicitDemo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );
  late final Animation<double> _turns =
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

  AnimationStatus _status = AnimationStatus.dismissed;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) => setState(() => _status = status));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Explicit animation')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.surfaceContainerHigh,
                  border: Border.all(color: scheme.primary.withValues(alpha: 0.3), width: 6),
                ),
                child: RotationTransition(
                  turns: _turns,
                  child: const Center(child: FlutterLogo(size: 110)),
                ),
              ),
              const SizedBox(height: 20),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => Column(
                  children: [
                    Text(
                      '${(_controller.value * 100).round()} %',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Slider(
                      value: _controller.value,
                      onChanged: (v) {
                        _controller.stop();
                        _controller.value = v;
                      },
                    ),
                  ],
                ),
              ),
              Chip(
                avatar: Icon(_statusIcon(_status), size: 18),
                label: Text('status: ${_status.name}'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: OverflowBar(
            alignment: MainAxisAlignment.center,
            spacing: 8,
            overflowSpacing: 8,
            overflowAlignment: OverflowBarAlignment.center,
            children: [
              FilledButton(onPressed: () => _controller.forward(), child: const Text('Forward')),
              FilledButton(onPressed: () => _controller.reverse(), child: const Text('Reverse')),
              FilledButton(onPressed: () => _controller.repeat(), child: const Text('Repeat')),
              FilledButton.tonal(
                onPressed: () => _controller.repeat(reverse: true),
                child: const Text('Ping-pong'),
              ),
              OutlinedButton(onPressed: () => _controller.stop(), child: const Text('Stop')),
            ],
          ),
        ),
      ),
    );
  }

  IconData _statusIcon(AnimationStatus status) => switch (status) {
        AnimationStatus.forward => Icons.fast_forward,
        AnimationStatus.reverse => Icons.fast_rewind,
        AnimationStatus.completed => Icons.flag,
        AnimationStatus.dismissed => Icons.restart_alt,
      };
}
