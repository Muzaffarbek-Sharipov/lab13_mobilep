import 'package:flutter/material.dart';

class ImplicitChainDemo extends StatefulWidget {
  const ImplicitChainDemo({super.key});

  @override
  State<ImplicitChainDemo> createState() => _ImplicitChainDemoState();
}

class _ImplicitChainDemoState extends State<ImplicitChainDemo> {
  static const _durations = [500, 500, 700, 400, 400];
  static const _names = ['hidden', 'opacity', 'width', 'radius', 'colour'];

  int _step = 0;
  bool _forward = true;

  Duration get _duration => Duration(milliseconds: _durations[_step]);

  void _play() => setState(() {
        if (_step == 0) {
          _forward = true;
          _step = 1;
        } else if (_step == 4) {
          _forward = false;
          _step = 3;
        }
      });

  void _next() {
    if (_forward && _step < 4) {
      setState(() => _step++);
    } else if (!_forward && _step > 0) {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered, implicit only')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (i, name) in _names.indexed)
                  ChoiceChip(
                    label: Text(name),
                    selected: i == _step,
                    showCheckmark: false,
                    onSelected: (_) {},
                  ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: AnimatedOpacity(
                opacity: _step >= 1 ? 1 : 0,
                duration: const Duration(milliseconds: 500),
                onEnd: _next,
                child: AnimatedContainer(
                  key: const Key('chain-box'),
                  duration: _duration,
                  curve: Curves.easeOut,
                  width: _step >= 2 ? 200 : 50,
                  height: 150,
                  onEnd: _next,
                  decoration: BoxDecoration(
                    color: _step >= 4 ? Colors.orange : Colors.indigo,
                    borderRadius: BorderRadius.circular(_step >= 3 ? 75 : 4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _play,
        child: Icon(_step == 4 ? Icons.replay : Icons.play_arrow),
      ),
    );
  }
}
