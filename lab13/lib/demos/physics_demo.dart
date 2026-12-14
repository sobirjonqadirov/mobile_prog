import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

enum _DropPhase { atRest, falling, bouncing }

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  static const double _cardExtent = 112;
  static const double _ballExtent = 32;
  static const _cardSpring = SpringDescription(
    mass: 1,
    stiffness: 180,
    damping: 12,
  );
  static const _bounceSpring = SpringDescription(
    mass: 1,
    stiffness: 300,
    damping: 20,
  );

  late final AnimationController _springController;
  late final AnimationController _dropController;
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _springAnimation = const AlwaysStoppedAnimation(
    Alignment.center,
  );
  _DropPhase _dropPhase = _DropPhase.atRest;

  @override
  void initState() {
    super.initState();
    _springController = AnimationController.unbounded(vsync: this)
      ..addListener(_updateSpringPosition)
      ..addStatusListener(_handleSpringStatus);
    _dropController = AnimationController(vsync: this)
      ..addStatusListener(_handleDropStatus);
  }

  void _updateSpringPosition() {
    // AnimatedBuilder updates the spring area without rebuilding the page.
    _dragAlignment = _springAnimation.value;
  }

  void _handleSpringStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _dragAlignment = Alignment.center;
    }
  }

  void _dragCard(DragUpdateDetails details, Size areaSize) {
    final halfWidth =
        (areaSize.width - _cardExtent).clamp(0.0, double.infinity) / 2;
    final halfHeight =
        (areaSize.height - _cardExtent).clamp(0.0, double.infinity) / 2;

    setState(() {
      _dragAlignment = Alignment(
        (_dragAlignment.x + (halfWidth > 0 ? details.delta.dx / halfWidth : 0))
            .clamp(-1.0, 1.0)
            .toDouble(),
        (_dragAlignment.y +
                (halfHeight > 0 ? details.delta.dy / halfHeight : 0))
            .clamp(-1.0, 1.0)
            .toDouble(),
      );
    });
  }

  void _returnCard(Offset pixelsPerSecond, Size areaSize) {
    if (_dragAlignment == Alignment.center) {
      return;
    }

    final halfWidth =
        (areaSize.width - _cardExtent).clamp(0.0, double.infinity) / 2;
    final halfHeight =
        (areaSize.height - _cardExtent).clamp(0.0, double.infinity) / 2;
    final displacement = Offset(
      _dragAlignment.x * halfWidth,
      _dragAlignment.y * halfHeight,
    );

    // Convert release velocity into progress along the path back to the centre.
    final velocity = displacement.distanceSquared < 1
        ? 0.0
        : -(pixelsPerSecond.dx * displacement.dx +
                  pixelsPerSecond.dy * displacement.dy) /
              displacement.distanceSquared;

    _springAnimation = _springController.drive(
      AlignmentTween(begin: _dragAlignment, end: Alignment.center),
    );
    _springController.animateWith(
      SpringSimulation(_cardSpring, 0, 1, velocity.clamp(-8.0, 8.0).toDouble()),
    );
  }

  void _drop() {
    _dropController.stop();
    setState(() => _dropPhase = _DropPhase.falling);
    _dropController.value = 0;
    _dropController.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  void _handleDropStatus(AnimationStatus status) {
    if (!mounted || status != AnimationStatus.completed) {
      return;
    }

    if (_dropPhase == _DropPhase.falling) {
      setState(() => _dropPhase = _DropPhase.bouncing);
      _dropController.animateWith(SpringSimulation(_bounceSpring, 1, 1, -6));
    } else if (_dropPhase == _DropPhase.bouncing) {
      // Finish once. A completed bounce must not start another bounce.
      setState(() => _dropPhase = _DropPhase.atRest);
      _dropController.value = 1;
    }
  }

  String get _dropLabel => switch (_dropPhase) {
    _DropPhase.atRest => 'At rest',
    _DropPhase.falling => 'Falling',
    _DropPhase.bouncing => 'Bouncing',
  };

  @override
  void dispose() {
    _springController
      ..removeListener(_updateSpringPosition)
      ..removeStatusListener(_handleSpringStatus)
      ..dispose();
    _dropController
      ..removeStatusListener(_handleDropStatus)
      ..dispose();
    super.dispose();
  }

  Widget _buildSpringArea(ThemeData theme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: theme.colorScheme.surfaceContainerHighest,
        child: SizedBox(
          height: 220,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final areaSize = Size(
                constraints.maxWidth,
                constraints.maxHeight,
              );

              return AnimatedBuilder(
                animation: _springController,
                builder: (context, child) =>
                    Align(alignment: _dragAlignment, child: child),
                child: GestureDetector(
                  onPanDown: (_) => _springController.stop(),
                  onPanUpdate: (details) => _dragCard(details, areaSize),
                  onPanEnd: (details) =>
                      _returnCard(details.velocity.pixelsPerSecond, areaSize),
                  onPanCancel: () => _returnCard(Offset.zero, areaSize),
                  child: const SizedBox(
                    key: ValueKey('physics-card'),
                    width: _cardExtent,
                    height: _cardExtent,
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Center(child: FlutterLogo(size: 64)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGravityTrack(ThemeData theme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: theme.colorScheme.surfaceContainerHighest,
        child: SizedBox(
          key: const ValueKey('gravity-track'),
          height: 180,
          child: LayoutBuilder(
            builder: (context, constraints) => AnimatedBuilder(
              animation: _dropController,
              builder: (context, child) => Stack(
                children: [
                  Positioned(
                    left: (constraints.maxWidth - _ballExtent) / 2,
                    top:
                        _dropController.value *
                        (constraints.maxHeight - _ballExtent),
                    child: child!,
                  ),
                ],
              ),
              child: Container(
                key: const ValueKey('physics-ball'),
                width: _ballExtent,
                height: _ballExtent,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('2 · Physics')),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Drag and release', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  _buildSpringArea(theme),
                  const SizedBox(height: 24),
                  Text('Drop and bounce', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  _buildGravityTrack(theme),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(child: Text(_dropLabel)),
            FilledButton.icon(
              key: const ValueKey('physics-drop'),
              onPressed: _drop,
              icon: const Icon(Icons.arrow_downward),
              label: const Text('Drop'),
            ),
          ],
        ),
      ),
    );
  }
}
