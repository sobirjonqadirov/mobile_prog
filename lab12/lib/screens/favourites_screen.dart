import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(
      text: context.read<FavouritesCubit>().query,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FavouritesCubit>();
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(
            state is FavouritesLoaded
                ? 'Favourites (${state.total})'
                : 'Favourites',
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _search,
                decoration: const InputDecoration(
                  labelText: 'Search by name',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: cubit.search,
              ),
            ),
            Expanded(child: _list(context, state, cubit)),
          ],
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    FavouritesState state,
    FavouritesCubit cubit,
  ) {
    if (state is FavouritesError) {
      return Center(
        child: TextButton(
          onPressed: cubit.reload,
          child: const Text('Retry loading favourites'),
        ),
      );
    }
    if (state is! FavouritesLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.people.isEmpty) {
      return Center(
        child: Text(
          state.total == 0 ? 'No favourites yet' : 'No matching names',
        ),
      );
    }
    return ListView.builder(
      itemCount: state.people.length,
      itemBuilder: (context, i) {
        final person = state.people[i];
        return Dismissible(
          key: ValueKey(person.uuid),
          direction: DismissDirection.endToStart,
          background: const ColoredBox(
            color: Colors.red,
            child: Align(
              alignment: Alignment.centerRight,
              child: Icon(Icons.delete, color: Colors.white),
            ),
          ),
          confirmDismiss: (_) async {
            // The Cubit removes the row from this list after SQLite confirms the write.
            await cubit.remove(person.uuid);
            return false;
          },
          child: PersonTile(
            person: person,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PersonDetailsScreen(person: person),
              ),
            ),
          ),
        );
      },
    );
  }
}
