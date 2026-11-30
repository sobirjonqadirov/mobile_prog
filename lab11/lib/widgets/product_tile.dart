import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductTile extends StatelessWidget {
  const ProductTile(this.product, {super.key, this.onTap});

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: SizedBox(
        width: 64,
        height: 64,
        child: Image.network(
          product.thumbnail,
          fit: BoxFit.contain,
          errorBuilder: (_, error, stackTrace) {
            return const Icon(Icons.broken_image_outlined, size: 32);
          },
        ),
      ),
      title: Text(
        product.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '\$${product.price.toStringAsFixed(2)}'
        ' · ★ ${product.rating.toStringAsFixed(1)}',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
