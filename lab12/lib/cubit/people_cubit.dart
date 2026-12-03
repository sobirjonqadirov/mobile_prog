import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../models/person.dart';

sealed class PeopleState {
  const PeopleState();
}

final class PeopleLoading extends PeopleState {
  const PeopleLoading();
}

final class PeopleError extends PeopleState {
  const PeopleError(this.message);

  final String message;
}

final class PeopleLoaded extends PeopleState {
  const PeopleLoaded(
    this.people, {
    required this.seed,
    required this.page,
    this.loadingMore = false,
  });

  final List<Person> people;
  final String seed;
  final int page;
  final bool loadingMore;
}

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api) : super(const PeopleLoading());

  final PeopleApi _api;
  String _seed = 'lab12';
  int _generation = 0;

  Future<void> load({String? seed}) async {
    _seed = seed ?? _seed;
    final generation = ++_generation;
    emit(const PeopleLoading());

    try {
      final result = await _api.getPeople(seed: _seed);
      if (isClosed || generation != _generation) return;

      emit(PeopleLoaded(result.people, seed: result.seed, page: result.page));
    } on ApiException catch (e) {
      if (isClosed || generation != _generation) return;
      emit(PeopleError(e.message));
    }
  }

  Future<void> refresh() {
    return load(seed: DateTime.now().microsecondsSinceEpoch.toString());
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! PeopleLoaded || current.loadingMore) return;

    final generation = _generation;
    emit(
      PeopleLoaded(
        current.people,
        seed: current.seed,
        page: current.page,
        loadingMore: true,
      ),
    );

    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
      );
      if (isClosed || generation != _generation) return;

      emit(
        PeopleLoaded(
          [...current.people, ...next.people],
          seed: current.seed,
          page: next.page,
        ),
      );
    } on ApiException {
      if (isClosed || generation != _generation) return;
      emit(current);
    }
  }
}
