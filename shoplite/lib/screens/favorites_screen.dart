// Лаборатори 3 · Даалгавар D — дуртай бараа (/favorites).

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';
import '../widgets/product_image.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<FavoritesProvider>().items;

    return Scaffold(
      appBar: AppBar(title: const Text('Дуртай бараа')),
      body: items.isEmpty
          ? const Center(child: Text('Дуртай бараа алга'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, i) {
                final product = items[i];
                return ListTile(
                  leading: SizedBox.square(
                    dimension: 56,
                    child: ProductImage(url: product.thumbnail),
                  ),
                  title: Text(product.title),
                  subtitle: Text(product.discountedPrice.asPrice),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite),
                    onPressed: () =>
                        context.read<FavoritesProvider>().toggle(product),
                  ),
                  onTap: () => context.push('/product/${product.id}'),
                );
              },
            ),
    );
  }
}
