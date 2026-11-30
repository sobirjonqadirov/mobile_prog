import '../models/product.dart';

sealed class ProductsState {
  const ProductsState();
}

final class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

final class ProductsError extends ProductsState {
  const ProductsError(this.message);

  final String message;
}

final class ProductsEmpty extends ProductsState {
  const ProductsEmpty();
}

final class ProductsLoaded extends ProductsState {
  const ProductsLoaded(
    this.products, {
    required this.total,
    this.isLoadingMore = false,
    this.paginationError,
  });

  final List<Product> products;
  final int total;
  final bool isLoadingMore;
  final String? paginationError;

  bool get hasMore => products.length < total;
}
