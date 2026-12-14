import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  void _showDialog() {
    showModal<void>(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(
        barrierLabel: 'Dismiss dialog',
        transitionDuration: Duration(milliseconds: 300),
        reverseTransitionDuration: Duration(milliseconds: 200),
      ),
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('material-dialog'),
        title: const Text('A little motion'),
        content: const Text('This dialog fades and scales into view.'),
        actions: [
          TextButton(
            key: const ValueKey('material-dialog-close'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      appBar: AppBar(title: const Text('3 · Material motion')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const ValueKey('material-onboarding'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const OnboardingDemo(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.swipe),
                    label: const Text('Onboarding'),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('material-show-dialog'),
                    onPressed: _showDialog,
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Show dialog'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageTransitionSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, primary, secondary) {
                  return FadeThroughTransition(
                    animation: primary,
                    secondaryAnimation: secondary,
                    fillColor: background,
                    child: child,
                  );
                },
                child: _tab == 0
                    ? const Inbox(key: ValueKey('inbox'))
                    : const Starred(key: ValueKey('starred')),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) {
          setState(() => _tab = index);
        },
        destinations: const [
          NavigationDestination(
            key: ValueKey('material-inbox-tab'),
            icon: Icon(Icons.inbox),
            label: 'Inbox',
          ),
          NavigationDestination(
            key: ValueKey('material-starred-tab'),
            icon: Icon(Icons.star),
            label: 'Starred',
          ),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final number = index + 1;

        return OpenContainer<void>(
          key: ValueKey('message-container-$number'),
          tappable: false,
          transitionDuration: const Duration(milliseconds: 450),
          closedColor: theme.colorScheme.surface,
          openColor: theme.scaffoldBackgroundColor,
          middleColor: theme.scaffoldBackgroundColor,
          closedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          closedBuilder: (context, open) => Material(
            color: Colors.transparent,
            child: ListTile(
              key: ValueKey('message-$number'),
              leading: const Icon(Icons.mail_outline),
              title: Text('Message $number'),
              subtitle: const Text('Tap to open'),
              trailing: const Icon(Icons.chevron_right),
              onTap: open,
            ),
          ),
          openBuilder: (context, close) =>
              MessageDetail(number: number, onClose: () => close()),
        );
      },
    );
  }
}

class MessageDetail extends StatelessWidget {
  const MessageDetail({super.key, required this.number, required this.onClose});

  final int number;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: onClose),
        title: Text('Message $number', key: ValueKey('message-detail-$number')),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('The message tile grew into this page.'),
        ),
      ),
    );
  }
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('No starred messages'));
  }
}

class OnboardingDemo extends StatefulWidget {
  const OnboardingDemo({super.key});

  @override
  State<OnboardingDemo> createState() => _OnboardingDemoState();
}

class _OnboardingDemoState extends State<OnboardingDemo> {
  int _step = 0;
  bool _reverse = false;

  void _changeStep(int next) {
    setState(() {
      _reverse = next < _step;
      _step = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageTransitionSwitcher(
                duration: const Duration(milliseconds: 350),
                reverse: _reverse,
                transitionBuilder: (child, primary, secondary) {
                  return SharedAxisTransition(
                    animation: primary,
                    secondaryAnimation: secondary,
                    transitionType: SharedAxisTransitionType.horizontal,
                    fillColor: background,
                    child: child,
                  );
                },
                child: _OnboardingStep(
                  key: ValueKey('onboarding-step-${_step + 1}'),
                  step: _step,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  OutlinedButton(
                    key: const ValueKey('onboarding-back'),
                    onPressed: _step == 0 ? null : () => _changeStep(_step - 1),
                    child: const Text('Back'),
                  ),
                  Expanded(
                    child: Text(
                      '${_step + 1} / 3',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  FilledButton(
                    key: const ValueKey('onboarding-next'),
                    onPressed: () {
                      if (_step == 2) {
                        Navigator.of(context).pop();
                      } else {
                        _changeStep(_step + 1);
                      }
                    },
                    child: Text(_step == 2 ? 'Done' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingStep extends StatelessWidget {
  const _OnboardingStep({super.key, required this.step});

  final int step;

  static const _titles = ['Welcome', 'Explore', 'Ready'];
  static const _descriptions = [
    'Try the motion patterns in this lab.',
    'Open messages, switch tabs, and follow the movement.',
    'You are ready to try them yourself.',
  ];
  static const _icons = [Icons.waving_hand, Icons.explore, Icons.check_circle];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_icons[step], size: 72, color: theme.colorScheme.primary),
              const SizedBox(height: 24),
              Text(_titles[step], style: theme.textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(_descriptions[step], textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
