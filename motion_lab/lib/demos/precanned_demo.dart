import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  Widget get _page => switch (_tab) {
        0 => const Inbox(key: ValueKey('inbox')),
        1 => const Starred(key: ValueKey('starred')),
        _ => const Onboarding(key: ValueKey('tour')),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pre-canned (Material motion)')),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          fillColor: Theme.of(context).scaffoldBackgroundColor,
          child: child,
        ),
        child: _page,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
          NavigationDestination(icon: Icon(Icons.explore), label: 'Tour'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  static const _mail = [
    ('Aziza', 'Lab 13 slides', 'I uploaded the animation slides, have a look before Thursday.'),
    ('Timur', 'Rive file', 'Found a free truck on the Rive community, it has a bump trigger.'),
    ('Kamola', 'Hero bug', 'Two heroes with the same tag on one screen... guess what happened.'),
    ('Javlon', 'Coffee?', 'Break after Part 3?'),
    ('Motion Lab', 'Welcome', 'Ten demos, one per kind of animation. Have fun.'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: _mail.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final (from, subject, body) = _mail[i];
        return OpenContainer(
          closedColor: scheme.surfaceContainerLow,
          openColor: Theme.of(context).scaffoldBackgroundColor,
          middleColor: scheme.surfaceContainerLow,
          closedElevation: 0,
          closedShape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
          closedBuilder: (context, open) => Material(
            type: MaterialType.transparency,
            child: ListTile(
              leading: CircleAvatar(child: Text(from[0])),
              title: Text(subject),
              subtitle: Text(from),
              onTap: open,
            ),
          ),
          openBuilder: (context, close) => Scaffold(
            appBar: AppBar(title: Text(subject)),
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(radius: 24, child: Text(from[0])),
                      const SizedBox(width: 12),
                      Text(from, style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(body, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 24),
                  Text('The tile grew into this page.',
                      style: TextStyle(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_border, size: 64),
          const SizedBox(height: 8),
          const Text('No starred messages'),
          const SizedBox(height: 20),
          FilledButton.tonalIcon(
            onPressed: () => showModal<void>(
              context: context,
              configuration: const FadeScaleTransitionConfiguration(),
              builder: (context) => AlertDialog(
                icon: const Icon(Icons.auto_awesome),
                title: const Text('Fade and scale'),
                content: const Text('This dialog came in with FadeScaleTransitionConfiguration.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Nice'),
                  ),
                ],
              ),
            ),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open a dialog'),
          ),
        ],
      ),
    );
  }
}

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  static const _steps = [
    (Icons.touch_app, 'Tap a demo', 'Every kind of animation has its own screen on the home list.'),
    (Icons.slow_motion_video, 'Slow it down', 'The 5× pill on the home screen sets timeDilation.'),
    (Icons.science, 'Break things', 'Change a curve, remove a dispose, see what happens.'),
  ];

  int _step = 0;
  bool _back = false;

  void _go(int step) => setState(() {
        _back = step < _step;
        _step = step;
      });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, title, text) = _steps[_step];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Expanded(
            child: PageTransitionSwitcher(
              reverse: _back,
              transitionBuilder: (child, primary, secondary) => SharedAxisTransition(
                animation: primary,
                secondaryAnimation: secondary,
                transitionType: SharedAxisTransitionType.horizontal,
                fillColor: Colors.transparent,
                child: child,
              ),
              child: Column(
                key: ValueKey(_step),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 56,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(icon, size: 52, color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: 28),
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(text, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          Row(
            children: [
              TextButton(
                onPressed: _step == 0 ? null : () => _go(_step - 1),
                child: const Text('Back'),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _steps.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _step ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _step ? scheme.primary : scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: _step == _steps.length - 1 ? () => _go(0) : () => _go(_step + 1),
                child: Text(_step == _steps.length - 1 ? 'Again' : 'Next'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
