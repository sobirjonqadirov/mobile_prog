import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/details_cubit.dart';
import '../data/product_api.dart';
import '../models/product.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DetailsCubit(context.read<ProductApi>())..load(productId),
      child: Scaffold(
        appBar: AppBar(title: const Text('Product Details')),
        body: BlocBuilder<DetailsCubit, DetailsState>(
          builder: (context, state) => switch (state) {
            DetailsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            DetailsError(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      context.read<DetailsCubit>().load(productId);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            DetailsLoaded(:final product) => _ProductDetails(product: product),
          },
        ),
      ),
    );
  }
}

class _ProductDetails extends StatelessWidget {
  const _ProductDetails({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 250,
          child: PageView(
            children: [
              for (final image in product.images)
                Image.network(
                  image,
                  fit: BoxFit.contain,
                  errorBuilder: (_, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 64),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(product.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          '\$${product.price.toStringAsFixed(2)}'
          ' · ★ ${product.rating.toStringAsFixed(1)}',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Text(product.description),
        const SizedBox(height: 24),
        Text('Dimensions', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('Width: ${product.dimensions.width}'),
        Text('Height: ${product.dimensions.height}'),
        Text('Depth: ${product.dimensions.depth}'),
        const SizedBox(height: 24),
        Text(
          'Reviews (${product.reviews.length})',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        for (final review in product.reviews)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(review.reviewerName, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(
                      5,
                      (index) => Icon(
                        index < review.rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(review.comment),
                  const SizedBox(height: 8),
                  Text(
                    review.date.toIso8601String().split('T').first,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
