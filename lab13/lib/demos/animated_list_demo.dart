import 'package:flutter/material.dart';

import 'shopping_list_demo.dart';

class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  static const _duration = Duration(milliseconds: 300);
  final _listKey = GlobalKey<AnimatedListState>();
  final _items = <int>[1, 2, 3];
  int _next = 4;

  void _add() {
    final list = _listKey.currentState;
    if (list == null) {
      return;
    }
    _items.insert(0, _next++);
    list.insertItem(0, duration: _duration);
  }

  void _remove(int item) {
    final list = _listKey.currentState;
    final index = _items.indexOf(item);
    if (list == null || index < 0) {
      return;
    }
    final removed = _items.removeAt(index);
    list.removeItem(
      index,
      (context, animation) => _buildItem(removed, animation, removing: true),
      duration: _duration,
    );
  }

  Widget _buildItem(
    int item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    return SizeTransition(
      key: ValueKey('demo-item-$item'),
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          child: ListTile(
            title: Text('Item $item'),
            trailing: removing
                ? null
                : IconButton(
                    key: ValueKey('delete-item-$item'),
                    tooltip: 'Delete Item $item',
                    onPressed: () => _remove(item),
                    icon: const Icon(Icons.delete_outline),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '10 · Animated list',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ShoppingListDemo(),
                ),
              );
            },
            child: const Text('Shopping list'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: AnimatedList(
              key: _listKey,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              initialItemCount: _items.length,
              itemBuilder: (context, index, animation) =>
                  _buildItem(_items[index], animation),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('demo-add'),
        onPressed: _add,
        tooltip: 'Add item',
        child: const Icon(Icons.add),
      ),
    );
  }
}
