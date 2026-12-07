import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesError extends FavouritesState {
  const FavouritesError();
}

final class FavouritesLoaded extends FavouritesState {
  FavouritesLoaded(this.people, this.uuids, this.total, this.notes);
  final List<Person> people;
  final Set<String> uuids;
  final int total;
  final Map<String, String> notes;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());
  final FavouritesDb _db;
  String _query = '';
  String get query => _query;
  Future<void> _pending = Future<void>.value();

  Future<void> _run([Future<void> Function()? write]) {
    // Finish each edit before reading back the list or handling another tap.
    return _pending = _pending.then((_) async {
      if (isClosed) return;
      try {
        if (write != null) {
          await write();
        }
        final filter = _query;
        final all = await _db.all();
        final visible = filter.isEmpty ? all : await _db.search(filter);
        final count = await _db.count();
        final notes = await _db.notes();
        if (!isClosed && filter == _query) {
          emit(
            FavouritesLoaded(
              visible,
              all.map((p) => p.uuid).toSet(),
              count,
              notes,
            ),
          );
        }
      } on DatabaseException {
        if (!isClosed) {
          emit(const FavouritesError());
        }
      }
    });
  }

  Future<void> reload() => _run();
  Future<void> search(String text) {
    _query = text;
    return _run();
  }

  Future<void> toggle(Person person) => _run(() async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
  });

  Future<void> updateNote(String uuid, String text) =>
      _run(() => _db.updateNote(uuid, text));

  Future<void> remove(String uuid) => _run(() => _db.remove(uuid));
}
