import 'dart:async';

import 'package:flutter/material.dart';

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingItem {
  const _ShoppingItem(this.id, this.name, this.detail);

  final int id;
  final String name;
  final String detail;
}

class _ShoppingListDemoState extends State<ShoppingListDemo>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 300);
  static const _clearInterval = Duration(milliseconds: 80);

  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _input = TextEditingController();
  final _items = <_ShoppingItem>[
    const _ShoppingItem(1, 'Milk', '2 litres'),
    const _ShoppingItem(2, 'Bread', 'whole wheat'),
    const _ShoppingItem(3, 'Apples', '6 pieces'),
    const _ShoppingItem(4, 'Rice', '1 kg'),
  ];

  late final AnimationController _removalClock;
  Timer? _clearTimer;
  int _nextId = 5;
  bool _showGrid = false;
  bool _isClearing = false;
  bool _hasOutgoing = false;

  @override
  void initState() {
    super.initState();
    // Keep the list mounted through the latest exit, including offscreen rows.
    _removalClock = AnimationController(vsync: this, duration: _duration)
      ..addStatusListener(_finishExits);
  }

  void _finishExits(AnimationStatus status) {
    if (!mounted || status != AnimationStatus.completed) {
      return;
    }
    setState(() {
      _hasOutgoing = false;
      if (_isClearing && _items.isEmpty) {
        _isClearing = false;
      }
    });
  }

  void _addItem() {
    final name = _input.text.trim();
    if (_isClearing || name.isEmpty) {
      return;
    }
    final list = _listKey.currentState;
    final grid = _gridKey.currentState;
    if (_showGrid ? grid == null : list == null) {
      return;
    }

    setState(() {
      _items.insert(0, _ShoppingItem(_nextId++, name, 'just added'));
    });
    if (_showGrid) {
      grid!.insertItem(0, duration: _duration);
    } else {
      list!.insertItem(0, duration: _duration);
    }
    _input.clear();
    FocusScope.of(context).unfocus();
  }

  bool _removeItem(int id, {bool fromClear = false}) {
    if (!mounted || (_isClearing && !fromClear)) {
      return false;
    }
    final index = _items.indexWhere((item) => item.id == id);
    final list = _listKey.currentState;
    final grid = _gridKey.currentState;
    if (index < 0 || (_showGrid ? grid == null : list == null)) {
      return false;
    }

    final removed = _items[index];
    final inGrid = _showGrid;
    setState(() {
      _items.removeAt(index);
      _hasOutgoing = true;
    });

    Widget removedBuilder(BuildContext context, Animation<double> animation) {
      return _buildItem(removed, animation, grid: inGrid, removing: true);
    }

    if (inGrid) {
      grid!.removeItem(index, removedBuilder, duration: _duration);
    } else {
      list!.removeItem(index, removedBuilder, duration: _duration);
    }
    _removalClock.forward(from: 0);
    return true;
  }

  void _clearAll() {
    if (_isClearing || _items.isEmpty) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _isClearing = true);
    _clearNext();
    if (_items.isNotEmpty && _isClearing) {
      _clearTimer = Timer.periodic(_clearInterval, (_) => _clearNext());
    }
  }

  void _clearNext() {
    if (!mounted || !_isClearing || _items.isEmpty) {
      _clearTimer?.cancel();
      _clearTimer = null;
      return;
    }

    final removed = _removeItem(_items.first.id, fromClear: true);
    if (_items.isEmpty || !removed) {
      _clearTimer?.cancel();
      _clearTimer = null;
    }
    if (!removed) {
      setState(() => _isClearing = false);
    }
  }

  @override
  void dispose() {
    _clearTimer?.cancel();
    _removalClock
      ..removeStatusListener(_finishExits)
      ..dispose();
    _input.dispose();
    super.dispose();
  }

  Widget _buildCard(
    _ShoppingItem item, {
    required bool grid,
    bool removing = false,
  }) {
    final removeButton = IconButton(
      key: ValueKey('shopping-delete-${item.id}'),
      tooltip: 'Remove ${item.name}',
      onPressed: removing || _isClearing ? null : () => _removeItem(item.id),
      icon: const Icon(Icons.close),
    );
    final detail = removing ? 'removing…' : item.detail;

    if (grid) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  removeButton,
                ],
              ),
              const SizedBox(height: 4),
              Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: removeButton,
      ),
    );
  }

  Widget _buildItem(
    _ShoppingItem item,
    Animation<double> animation, {
    required bool grid,
    bool removing = false,
  }) {
    final card = _buildCard(item, grid: grid, removing: removing);
    final faded = FadeTransition(opacity: animation, child: card);
    final Widget animated;
    if (removing) {
      animated = grid
          ? ScaleTransition(scale: animation, child: faded)
          : SizeTransition(sizeFactor: animation, child: faded);
    } else {
      final sliding = SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(animation),
        child: faded,
      );
      animated = grid
          ? sliding
          : SizeTransition(sizeFactor: animation, child: sliding);
    }
    return KeyedSubtree(
      key: ValueKey('shopping-item-${item.id}'),
      child: animated,
    );
  }

  Widget _buildItems() {
    if (_showGrid) {
      return AnimatedGrid(
        key: _gridKey,
        padding: const EdgeInsets.all(4),
        initialItemCount: _items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          mainAxisExtent: 132,
        ),
        itemBuilder: (context, index, animation) =>
            _buildItem(_items[index], animation, grid: true),
      );
    }
    return AnimatedList(
      key: _listKey,
      padding: const EdgeInsets.all(4),
      initialItemCount: _items.length,
      itemBuilder: (context, index, animation) =>
          _buildItem(_items[index], animation, grid: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _items.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          TextButton(
            key: const ValueKey('shopping-clear'),
            onPressed: _isClearing || _items.isEmpty ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('shopping-input'),
                          controller: _input,
                          enabled: !_isClearing,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _addItem(),
                          decoration: const InputDecoration(
                            hintText: 'Add an item…',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        key: const ValueKey('shopping-add'),
                        onPressed: _isClearing ? null : _addItem,
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.view_list),
                        label: Text('List'),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.grid_view),
                        label: Text('Grid'),
                      ),
                    ],
                    selected: {_showGrid},
                    showSelectedIcon: false,
                    onSelectionChanged: _isClearing || _hasOutgoing
                        ? null
                        : (selection) {
                            setState(() => _showGrid = selection.single);
                          },
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _buildItems(),
                        if (_items.isEmpty && !_hasOutgoing)
                          const IgnorePointer(
                            child: Center(
                              child: Text(
                                'Your shopping list is empty.',
                                key: ValueKey('shopping-empty'),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    count == 1 ? '1 item' : '$count items',
                    key: const ValueKey('shopping-count'),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
