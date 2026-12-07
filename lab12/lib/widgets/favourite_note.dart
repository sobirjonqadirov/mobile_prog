import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';

class FavouriteNote extends StatelessWidget {
  const FavouriteNote({super.key, required this.uuid});
  final String uuid;

  Future<void> _edit(BuildContext context, String initial) async {
    final cubit = context.read<FavouritesCubit>();
    var draft = initial;
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Favourite note'),
        content: TextFormField(
          autofocus: true,
          initialValue: initial,
          maxLength: 280,
          maxLines: 3,
          onChanged: (value) => draft = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, draft),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (note != null && !cubit.isClosed) {
      await cubit.updateNote(uuid, note);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        if (state is! FavouritesLoaded || !state.uuids.contains(uuid)) {
          return const SizedBox.shrink();
        }
        final text = state.notes[uuid] ?? '';
        return ListTile(
          title: const Text('Favourite note'),
          subtitle: Text(text.isEmpty ? 'Add a note' : text),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => _edit(context, text),
        );
      },
    );
  }
}
