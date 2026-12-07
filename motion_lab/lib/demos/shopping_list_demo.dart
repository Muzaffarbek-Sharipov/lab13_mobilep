import 'package:flutter/material.dart';

class Entry {
  Entry(this.name, this.note);
  final String name;
  final String note;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  static const _duration = Duration(milliseconds: 350);

  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _input = TextEditingController();
  final _items = [
    Entry('Milk', '2 litres'),
    Entry('Bread', 'whole wheat'),
    Entry('Apples', 'green ones'),
    Entry('Rice', '1 kg'),
  ];
  bool _grid = false;
  bool _clearing = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final name = _input.text.trim();
    if (name.isEmpty) return;
    setState(() => _items.insert(0, Entry(name, 'just added')));
    if (_grid) {
      _gridKey.currentState!.insertItem(0, duration: _duration);
    } else {
      _listKey.currentState!.insertItem(0, duration: _duration);
    }
    _input.clear();
  }

  void _remove(Entry entry) {
    final index = _items.indexOf(entry);
    if (index < 0) return;
    setState(() => _items.removeAt(index));
    Widget gone(BuildContext context, Animation<double> animation) =>
        _buildItem(entry, animation, removing: true);
    if (_grid) {
      _gridKey.currentState!.removeItem(index, gone, duration: _duration);
    } else {
      _listKey.currentState!.removeItem(index, gone, duration: _duration);
    }
  }

  Future<void> _clearAll() async {
    setState(() => _clearing = true);
    while (_items.isNotEmpty && mounted) {
      _remove(_items.first);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    if (mounted) setState(() => _clearing = false);
  }

  Widget _buildItem(Entry entry, Animation<double> animation, {bool removing = false}) {
    final tile = _ItemTile(
      entry: entry,
      compact: _grid,
      removing: removing,
      onRemove: () => _remove(entry),
    );
    if (removing) {
      return FadeTransition(
        opacity: animation,
        child: SizeTransition(sizeFactor: animation, child: tile),
      );
    }
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: FadeTransition(opacity: animation, child: tile),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: _grid ? 'Show as list' : 'Show as grid',
            onPressed: () => setState(() => _grid = !_grid),
            icon: Icon(_grid ? Icons.view_agenda_outlined : Icons.grid_view),
          ),
          TextButton(
            onPressed: _items.isEmpty || _clearing ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _add(),
                    decoration: InputDecoration(
                      hintText: 'Add an item…',
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: _grid
                ? AnimatedGrid(
                    key: _gridKey,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    initialItemCount: _items.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.9,
                    ),
                    itemBuilder: (context, i, animation) => _buildItem(_items[i], animation),
                  )
                : AnimatedList(
                    key: _listKey,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    initialItemCount: _items.length,
                    itemBuilder: (context, i, animation) => _buildItem(_items[i], animation),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Container(
                key: ValueKey(_items.isEmpty),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: scheme.primary, width: 1.5),
                ),
                child: Text(
                  _items.isEmpty
                      ? 'Nothing to buy. Add something above.'
                      : '${_items.length} ${_items.length == 1 ? 'item' : 'items'}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.entry,
    required this.removing,
    required this.onRemove,
    this.compact = false,
  });

  final Entry entry;
  final bool compact;
  final bool removing;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final faded = removing ? scheme.outline : null;
    return Card(
      color: removing ? scheme.surfaceContainerLowest : scheme.surfaceContainerLow,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: ListTile(
        contentPadding: compact ? const EdgeInsets.only(left: 14, right: 2) : null,
        leading: compact ? null : Icon(Icons.circle_outlined, color: scheme.outline),
        title: Text(
          entry.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w600, color: faded),
        ),
        subtitle: Text(
          removing ? 'removing…' : entry.note,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: faded),
        ),
        trailing: removing
            ? null
            : IconButton(
                tooltip: 'Remove ${entry.name}',
                onPressed: onRemove,
                icon: const Icon(Icons.close),
              ),
      ),
    );
  }
}
