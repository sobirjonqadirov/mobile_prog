import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import 'search_event.dart';
import 'search_state.dart';

export 'search_event.dart';
export 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._api) : super(const SearchIdle()) {
    on<SearchSubmitted>(_onSubmitted, transformer: restartable());

    on<SearchCleared>((event, emit) {
      _requestId++;
      emit(const SearchIdle());
    });
  }

  final ProductApi _api;
  int _requestId = 0;

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    final requestId = ++_requestId;
    final query = event.query.trim();

    if (query.isEmpty) {
      emit(const SearchIdle());
      return;
    }

    emit(const SearchLoading());

    try {
      final page = await _api.search(query);

      if (emit.isDone || requestId != _requestId) return;

      emit(
        page.products.isEmpty
            ? SearchEmpty(query)
            : SearchResults(page.products),
      );
    } on ApiException catch (e) {
      if (!emit.isDone && requestId == _requestId) {
        emit(SearchError(e.message));
      }
    }
  }
}
