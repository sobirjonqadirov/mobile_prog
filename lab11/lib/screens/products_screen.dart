import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/products_cubit.dart';
import '../widgets/product_tile.dart';
import 'details_screen.dart';
import 'search_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SearchScreen()));
            },
          ),
        ],
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) => switch (state) {
          ProductsLoading() => const Center(child: CircularProgressIndicator()),
          ProductsError(:final message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    context.read<ProductsCubit>().load();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          ProductsEmpty() => RefreshIndicator(
            onRefresh: context.read<ProductsCubit>().load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 200),
                Center(child: Text('No products found')),
              ],
            ),
          ),
          ProductsLoaded() => _ProductsList(state: state),
        },
      ),
    );
  }
}

class _ProductsList extends StatelessWidget {
  const _ProductsList({required this.state});

  final ProductsLoaded state;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: context.read<ProductsCubit>().load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.products.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.products.length) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (state.paginationError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(state.paginationError!),
                    ),
                  if (state.isLoadingMore)
                    const CircularProgressIndicator()
                  else
                    OutlinedButton(
                      onPressed: () {
                        context.read<ProductsCubit>().loadMore();
                      },
                      child: Text(
                        'Load more '
                        '(${state.products.length} of ${state.total})',
                      ),
                    ),
                ],
              ),
            );
          }

          final product = state.products[index];

          return ProductTile(
            product,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DetailsScreen(productId: product.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
