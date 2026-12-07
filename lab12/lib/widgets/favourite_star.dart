import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class FavouriteStar extends StatelessWidget {
  const FavouriteStar({super.key, required this.person});
  final Person person;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final saved =
            state is FavouritesLoaded && state.uuids.contains(person.uuid);
        return IconButton(
          tooltip: saved ? 'Remove from favourites' : 'Save to favourites',
          icon: Icon(saved ? Icons.star : Icons.star_border),
          onPressed: state is FavouritesLoaded
              ? () => context.read<FavouritesCubit>().toggle(person)
              : null,
        );
      },
    );
  }
}
