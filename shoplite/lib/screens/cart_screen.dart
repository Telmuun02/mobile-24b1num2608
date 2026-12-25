// Лаборатори 3 · Даалгавар E — сагс (/cart).

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/cart.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Сагс хоослох'),
        content: const Text('Сагсан дахь бүх барааг устгах уу?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Болих'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Хоослох'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<CartProvider>().clear();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Сагс'),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Сагс хоослох',
              onPressed: () => _confirmClear(context),
            ),
        ],
      ),
      body: cart.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64),
                  SizedBox(height: 12),
                  Text('Сагс хоосон байна'),
                ],
              ),
            )
          // TODO E1: ListView.builder — мөр бүр Dismissible(key: ValueKey(product.id),
          //   direction: endToStart, onDismissed → cart.remove) доторх ListTile:
          //   title: нэр, subtitle: item.subtotal.asPrice,
          //   trailing: [Icons.remove_circle_outline] Text('${item.quantity}') [Icons.add_circle_outline]
          //   + дарахад OutOfStockException-ийг барьж SnackBar 'Нөөц хүрэлцэхгүй байна'   (E2, E3)
          : ListView.builder(
              itemCount: cart.items.length,
              itemBuilder: (context, i) => _CartItemTile(item: cart.items[i]),
            ),
      // TODO E4: сагс хоосон биш үед доор нь 'Нийт: ' + Text(cart.totalPrice.asPrice)
      bottomNavigationBar: cart.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text('Нийт: '),
                  Expanded(
                    child: Text(
                      cart.totalPrice.asPrice,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  FilledButton.icon(
                    key: const Key('cart-checkout'),
                    onPressed: () => context.push('/checkout'),
                    icon: const Icon(Icons.payment),
                    label: const Text('Захиалах'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item});

  final CartItem item;

  void _add(
    CartProvider cart,
    ScaffoldMessengerState messenger, {
    int quantity = 1,
  }) {
    try {
      cart.add(item.product, quantity: quantity);
    } on OutOfStockException {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Нөөц хүрэлцэхгүй байна')),
        );
    }
  }

  void _removeWithUndo(BuildContext context) {
    final cart = context.read<CartProvider>();
    final messenger = ScaffoldMessenger.of(context);
    cart.remove(item.product.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.product.title} устгагдлаа'),
          persist: false,
          action: SnackBarAction(
            label: 'Буцаах',
            onPressed: () => _add(cart, messenger, quantity: item.quantity),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(item.product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: colors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: Icon(Icons.delete, color: colors.onError),
      ),
      onDismissed: (_) => _removeWithUndo(context),
      child: ListTile(
        title: Text(item.product.title),
        subtitle: Text(item.subtotal.asPrice),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () =>
                  context.read<CartProvider>().decrease(item.product.id),
            ),
            Text('${item.quantity}'),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _add(
                context.read<CartProvider>(),
                ScaffoldMessenger.of(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
