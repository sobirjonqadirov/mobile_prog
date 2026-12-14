import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;

import 'demos/animated_list_demo.dart';
import 'demos/explicit_demo.dart';
import 'demos/hero_demo.dart';
import 'demos/implicit_demo.dart';
import 'demos/physics_demo.dart';
import 'demos/precanned_demo.dart';
import 'demos/staggered_demo.dart';
import 'demos/tween_demo.dart';

void main() {
  timeDilation = 1.0;
  runApp(const MotionLabApp());
}

class MotionLabApp extends StatelessWidget {
  const MotionLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Motion Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class Demo {
  const Demo(this.title, this.builder);

  final String title;
  final WidgetBuilder builder;
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final demos = <Demo>[
    Demo('1 · Tween', (_) => const TweenDemo()),
    Demo('2 · Physics', (_) => const PhysicsDemo()),
    Demo('3 · Material motion', (_) => const PrecannedDemo()),
    Demo('4 · Implicit', (_) => const ImplicitDemo()),
    Demo('5 · Explicit', (_) => const ExplicitDemo()),
    Demo('8 · Hero', (_) => const HeroDemo()),
    Demo('9 · Staggered', (_) => const StaggeredDemo()),
    Demo('10 · Animated list', (_) => const AnimatedListDemo()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Motion Lab')),
      body: ListView(
        children: [
          for (final demo in demos)
            ListTile(
              title: Text(demo.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: demo.builder));
              },
            ),
        ],
      ),
    );
  }
}
