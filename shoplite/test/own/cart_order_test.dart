import 'package:flutter_test/flutter_test.dart';
import 'package:shoplite/models/cart.dart';
import 'package:shoplite/models/order.dart';
import 'package:shoplite/models/product.dart';
import 'package:shoplite/providers/cart_provider.dart';

const bag = Product(
  id: 1,
  title: 'Bag',
  price: 50,
  discountPercentage: 10,
  stock: 3,
);

void main() {
  test(
    'CartProvider: нөөцөөс хэтрүүлбэл сагс өөрчлөгдөхгүй, мэдэгдэл явахгүй',
    () {
      final cart = CartProvider()..add(bag, quantity: 2);
      var notified = 0;
      cart.addListener(() => notified++);

      expect(
        () => cart.add(bag, quantity: 2),
        throwsA(isA<OutOfStockException>()),
      );

      expect(cart.quantityOf(bag.id), 2);
      expect(notified, 0);
    },
  );

  test('Order.total: хөнгөлөлттэй үнэ × тоо + хүргэлтийн үнэ', () {
    final order = Order.fromCart(
      const [CartItem(bag, 2)],
      customerName: 'Бат',
      phone: '99112233',
      address: 'БЗД, 26-р хороо, 15-р байр',
      delivery: DeliveryMethod.express,
    );

    expect(order.itemsTotal, 90);
    expect(order.total, 105);
  });
}
