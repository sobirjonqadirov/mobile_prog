import 'package:flutter/material.dart';

import 'staggered_list_demo.dart';

class StaggeredDemo extends StatefulWidget {
  const StaggeredDemo({super.key});

  @override
  State<StaggeredDemo> createState() => _StaggeredDemoState();
}

class _StaggeredDemoState extends State<StaggeredDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _width;
  late final Animation<BorderRadius?> _radius;
  late final Animation<Color?> _color;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _opacity = Tween<double>(
      begin: 0,
      end: 1,
    ).chain(CurveTween(curve: const Interval(0.0, 0.25))).animate(_controller);
    _width = Tween<double>(begin: 50, end: 200)
        .chain(
          CurveTween(curve: const Interval(0.25, 0.6, curve: Curves.easeOut)),
        )
        .animate(_controller);
    _radius = BorderRadiusTween(
      begin: BorderRadius.circular(4),
      end: BorderRadius.circular(75),
    ).chain(CurveTween(curve: const Interval(0.5, 0.8))).animate(_controller);
    _color = ColorTween(
      begin: Colors.indigo,
      end: Colors.orange,
    ).chain(CurveTween(curve: const Interval(0.75, 1.0))).animate(_controller);
  }

  void _toggle() {
    if (_controller.status == AnimationStatus.forward ||
        _controller.isCompleted) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('9 · Staggered')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 112),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SizedBox(
                      height: 220,
                      child: Center(
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) => Opacity(
                            opacity: _opacity.value,
                            child: Container(
                              key: const ValueKey('staggered-box'),
                              width: _width.value,
                              height: 150,
                              decoration: BoxDecoration(
                                color: _color.value,
                                borderRadius: _radius.value,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Fade, grow, round the corners, then change colour.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const StaggeredListDemo(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.view_list),
                    label: const Text('List entrance'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggle,
        tooltip: 'Play or reverse',
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
