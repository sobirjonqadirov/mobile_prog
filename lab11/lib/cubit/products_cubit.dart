import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import 'products_state.dart';

export 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._api) : super(const ProductsLoading());

  final ProductApi _api;
  int _requestId = 0;

  Future<void> load() async {
    final requestId = ++_requestId;

    emit(const ProductsLoading());

    try {
      final page = await _api.getProducts();

      if (isClosed || requestId != _requestId) return;

      if (page.products.isEmpty) {
        emit(const ProductsEmpty());
      } else {
        emit(ProductsLoaded(page.products, total: page.total));
      }
    } on ApiException catch (e) {
      if (!isClosed && requestId == _requestId) {
        emit(ProductsError(e.message));
      }
    }
  }

  Future<void> loadMore() async {
    final current = state;

    if (current is! ProductsLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    final requestId = _requestId;

    emit(
      ProductsLoaded(
        current.products,
        total: current.total,
        isLoadingMore: true,
      ),
    );

    try {
      final page = await _api.getProducts(skip: current.products.length);

      if (isClosed || requestId != _requestId) return;

      emit(
        ProductsLoaded([
          ...current.products,
          ...page.products,
        ], total: page.total),
      );
    } on ApiException catch (e) {
      if (!isClosed && requestId == _requestId) {
        emit(
          ProductsLoaded(
            current.products,
            total: current.total,
            paginationError: e.message,
          ),
        );
      }
    }
  }
}
