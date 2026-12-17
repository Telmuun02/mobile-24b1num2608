// Лаборатори 3 · Даалгавар D — барааны дэлгэрэнгүй (/product/:id).

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../data/sample_products.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/price_tag.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  void _addToCart(BuildContext context, Product product) {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    try {
      context.read<CartProvider>().add(product);
      messenger.showSnackBar(
        const SnackBar(content: Text('Сагсанд нэмэгдлээ')),
      );
    } on OutOfStockException {
      messenger.showSnackBar(
        const SnackBar(content: Text('Нөөц хүрэлцэхгүй байна')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final product =
        sampleProducts.where((p) => p.id == productId).firstOrNull;

    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Бараа олдсонгүй')),
      );
    }

    final isFavorite = context.select<FavoritesProvider, bool>(
      (favorites) => favorites.isFavorite(product.id),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(product.title),
        actions: [
          IconButton(
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () => context.read<FavoritesProvider>().toggle(product),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 300,
            child: Hero(
              tag: 'product-${product.id}',
              child: ProductImage(url: product.thumbnail),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            product.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          RatingStars(rating: product.rating),
          const SizedBox(height: 8),
          PriceTag(product: product),
          const SizedBox(height: 8),
          Text(
            product.inStock ? 'Нөөцөд: ${product.stock} ширхэг' : 'Нөөц дууссан',
          ),
          const SizedBox(height: 16),
          Text(product.description),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: product.inStock
              ? () => _addToCart(context, product)
              : null,
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('Сагсанд нэмэх'),
        ),
      ),
    );
  }
}
