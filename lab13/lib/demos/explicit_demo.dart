import 'package:flutter/material.dart';

class ExplicitDemo extends StatefulWidget {
  const ExplicitDemo({super.key});

  @override
  State<ExplicitDemo> createState() => _ExplicitDemoState();
}

class _ExplicitDemoState extends State<ExplicitDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _turns;
  AnimationStatus _status = AnimationStatus.dismissed;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _turns = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.addStatusListener(_onStatusChanged);
  }

  void _onStatusChanged(AnimationStatus status) {
    setState(() {
      _status = status;
    });
  }

  void _scrub(double value) {
    _controller.stop();
    _controller.value = value;
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatusChanged);
    _turns.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('5 · Explicit')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Play, stop, or scrub the rotation.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 180,
                  child: Center(
                    child: RotationTransition(
                      turns: _turns,
                      child: const FlutterLogo(
                        key: ValueKey('explicit-logo'),
                        size: 120,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final percent = (_controller.value * 100).round();
                    return Column(
                      children: [
                        Text(
                          '$percent %',
                          key: const ValueKey('explicit-percentage'),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Slider(
                          key: const ValueKey('explicit-slider'),
                          value: _controller.value,
                          label: '$percent %',
                          onChangeStart: (_) => _controller.stop(),
                          onChanged: _scrub,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Status: ${_status.name}',
                  key: const ValueKey('explicit-status'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () => _controller.forward(),
                      child: const Text('Forward'),
                    ),
                    FilledButton(
                      onPressed: () => _controller.reverse(),
                      child: const Text('Reverse'),
                    ),
                    FilledButton(
                      onPressed: () => _controller.repeat(),
                      child: const Text('Repeat'),
                    ),
                    FilledButton(
                      onPressed: () => _controller.repeat(reverse: true),
                      child: const Text('Repeat reverse'),
                    ),
                    OutlinedButton(
                      onPressed: () => _controller.stop(),
                      child: const Text('Stop'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
