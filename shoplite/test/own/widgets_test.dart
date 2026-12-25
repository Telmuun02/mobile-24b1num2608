import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shoplite/models/product.dart';
import 'package:shoplite/providers/cart_provider.dart';
import 'package:shoplite/screens/cart_screen.dart';
import 'package:shoplite/widgets/error_view.dart';

void main() {
  testWidgets('ErrorView: мессежийг харуулж, товч дарахад onRetry дуудна', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ErrorView(message: 'Сүлжээ алга', onRetry: () => retries++),
      ),
    );

    expect(find.text('Сүлжээ алга'), findsOneWidget);
    await tester.tap(find.text('Дахин оролдох'));

    expect(retries, 1);
  });

  testWidgets('CartScreen: хоосон төлөв, бараа нэмэхэд нийт дүн гарна', (
    tester,
  ) async {
    final cart = CartProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: cart,
        child: const MaterialApp(home: CartScreen()),
      ),
    );
    expect(find.text('Сагс хоосон байна'), findsOneWidget);
    expect(find.byKey(const Key('cart-checkout')), findsNothing);

    cart.add(
      const Product(id: 1, title: 'Shoe', price: 20, stock: 5),
      quantity: 2,
    );
    await tester.pump();

    expect(find.text('Сагс хоосон байна'), findsNothing);
    expect(find.text('Shoe'), findsOneWidget);
    expect(find.byKey(const Key('cart-checkout')), findsOneWidget);
  });
}
