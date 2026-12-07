import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PeopleCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          IconButton(
            tooltip: 'Favourites',
            icon: const Icon(Icons.star_outline),
            onPressed: () => Navigator.pushNamed(context, '/favourites'),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) {
          if (state is PeopleError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: () => cubit.load(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (state is! PeopleLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: cubit.refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: state.people.length + 1,
              itemBuilder: (context, index) {
                if (index == state.people.length) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: state.loadingMore
                          ? const CircularProgressIndicator()
                          : OutlinedButton(
                              onPressed: cubit.loadMore,
                              child: Text(
                                'Load more (${state.people.length} shown)',
                              ),
                            ),
                    ),
                  );
                }

                final person = state.people[index];
                return PersonTile(
                  person: person,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PersonDetailsScreen(person: person),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
