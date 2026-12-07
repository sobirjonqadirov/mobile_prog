import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _codes = ['us', 'gb', 'fr', 'nl', 'de', 'ca'];

  Future<void> _save(BuildContext context, Future<void> operation) async {
    try {
      await operation;
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save settings. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final settings = context.watch<SettingsCubit>().state;
    final heading = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dark mode'),
              value: settings.darkMode,
              onChanged: (value) => _save(context, cubit.setDarkMode(value)),
            ),
            const SizedBox(height: 16),
            Text('People per page', style: heading),
            Wrap(
              spacing: 8,
              children: [
                for (final size in [10, 20, 50])
                  ChoiceChip(
                    label: Text('$size'),
                    selected: settings.pageSize == size,
                    onSelected: (selected) {
                      if (selected) {
                        _save(context, cubit.setPageSize(size));
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Nationalities', style: heading),
            const Text('Leave all unselected to include every nationality.'),
            Wrap(
              spacing: 8,
              children: [
                for (final code in _codes)
                  FilterChip(
                    label: Text(code.toUpperCase()),
                    selected: settings.nationalities.contains(code),
                    onSelected: (value) =>
                        _save(context, cubit.selectNationality(code, value)),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: () => _save(context, cubit.reset()),
                child: const Text('Reset settings'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
