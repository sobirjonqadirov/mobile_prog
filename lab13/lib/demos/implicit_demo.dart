import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  void _animate() {
    setState(() {
      _big = !_big;
      _count++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('4 · Implicit animations')),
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
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SizedBox(
                      height: 280,
                      child: AnimatedPadding(
                        padding: EdgeInsets.all(_big ? 8 : 24),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeInOut,
                        child: AnimatedAlign(
                          alignment: _big
                              ? const Alignment(0.65, 0.5)
                              : const Alignment(-0.65, -0.5),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutBack,
                          child: AnimatedContainer(
                            key: const ValueKey('implicit-box'),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeInOut,
                            width: _big ? 220 : 100,
                            height: _big ? 220 : 100,
                            decoration: BoxDecoration(
                              color: _big ? Colors.teal : Colors.orange,
                              borderRadius: BorderRadius.circular(
                                _big ? 48 : 8,
                              ),
                            ),
                            child: const Icon(
                              Icons.auto_awesome,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  AnimatedOpacity(
                    key: const ValueKey('implicit-opacity'),
                    opacity: _big ? 1.0 : 0.2,
                    duration: const Duration(milliseconds: 400),
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeInOut,
                      style: TextStyle(
                        color: _big ? Colors.teal : Colors.orange,
                        fontSize: _big ? 24 : 18,
                        fontWeight: _big ? FontWeight.bold : FontWeight.normal,
                      ),
                      child: const Text(
                        'Hello, motion!',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Count',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    child: Text(
                      '$_count',
                      key: ValueKey<int>(_count),
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _animate,
        tooltip: 'Animate',
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
