import 'dart:math' as math;

import 'package:flutter/material.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  static const _duration = Duration(seconds: 1);

  double _target = 0;
  Curve _curve = Curves.linear;

  void _run() {
    setState(() {
      _target = _target == 0 ? 1 : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('1 · Tween')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'Choose a curve, then run the animation. '
                  'Each run moves in the opposite direction.',
                ),
                const SizedBox(height: 16),
                const Text('Motion curve'),
                DropdownButton<Curve>(
                  key: const ValueKey('tween-curve-picker'),
                  value: _curve,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: Curves.linear,
                      child: Text('linear'),
                    ),
                    DropdownMenuItem(
                      value: Curves.easeIn,
                      child: Text('easeIn'),
                    ),
                    DropdownMenuItem(
                      value: Curves.easeOutCubic,
                      child: Text('easeOutCubic'),
                    ),
                    DropdownMenuItem(
                      value: Curves.elasticOut,
                      child: Text('elasticOut'),
                    ),
                    DropdownMenuItem(
                      value: Curves.bounceOut,
                      child: Text('bounceOut'),
                    ),
                  ],
                  onChanged: (curve) {
                    if (curve == null) {
                      return;
                    }
                    setState(() {
                      _curve = curve;
                    });
                  },
                ),
                const SizedBox(height: 24),
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: 400,
                      height: 220,
                      child: TweenAnimationBuilder<Color?>(
                        tween: ColorTween(
                          begin: Colors.grey,
                          end: _target == 0 ? Colors.grey : Colors.teal,
                        ),
                        duration: _duration,
                        // The motion may overshoot; keep the colour in range.
                        curve: Curves.linear,
                        builder: (context, color, child) => DecoratedBox(
                          key: const ValueKey('tween-background'),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: child,
                        ),
                        child: Center(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: _target),
                            duration: _duration,
                            curve: _curve,
                            builder: (context, value, child) =>
                                Transform.translate(
                                  offset: Offset(value * 160 - 80, 0),
                                  child: Transform.rotate(
                                    angle: value * 2 * math.pi,
                                    child: child,
                                  ),
                                ),
                            child: const FlutterLogo(
                              key: ValueKey('tween-logo'),
                              size: 80,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const ValueKey('tween-run-button'),
                  onPressed: _run,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Run animation'),
                ),
                const SizedBox(height: 12),
                Text('Target value: ${_target.toInt()}'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
