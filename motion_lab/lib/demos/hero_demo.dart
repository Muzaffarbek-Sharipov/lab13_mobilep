import 'package:flutter/material.dart';

const _radius = BorderRadius.all(Radius.circular(28));

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const swatches = [
    ('Coral', Color(0xFFFF6B6B)),
    ('Mint', Color(0xFF2EC4B6)),
    ('Ocean', Color(0xFF3A86FF)),
    ('Sun', Color(0xFFFFBE0B)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, (name, color)) in swatches.indexed)
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HeroDetail(index: i, name: name, color: color),
              )),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'box-$i',
                    child: ClipRRect(borderRadius: _radius, child: Container(color: color)),
                  ),
                  Positioned(
                    left: 16,
                    bottom: 14,
                    child: Hero(
                      tag: 'title-$i',
                      child: Material(
                        color: Colors.transparent,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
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

class HeroDetail extends StatelessWidget {
  const HeroDetail({super.key, required this.index, required this.name, required this.color});

  final int index;
  final String name;
  final Color color;

  String get tag => 'box-$index';

  @override
  Widget build(BuildContext context) {
    final hex = color.toARGB32().toRadixString(16).substring(2).toUpperCase();
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Hero(
            tag: tag,
            child: ClipRRect(
              borderRadius: _radius,
              child: Container(height: 300, color: color),
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Hero(
              tag: 'title-$index',
              child: Material(
                color: Colors.transparent,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    name,
                    style: TextStyle(color: color, fontSize: 40, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text('#$hex', style: const TextStyle(fontFamily: 'monospace', fontSize: 16)),
          const SizedBox(height: 16),
          const Text('Same tag on two routes: Flutter flies the widget between them.'),
        ],
      ),
    );
  }
}
