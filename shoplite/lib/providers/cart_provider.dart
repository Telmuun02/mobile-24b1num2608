import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  CartProvider({Cart? cart, this._prefs}) : _cart = cart ?? Cart() {
    for (final raw in _prefs?.getStringList(storageKey) ?? const <String>[]) {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _cart.add(
        Product.fromJson(json['product'] as Map<String, dynamic>),
        quantity: json['quantity'] as int,
      );
    }
  }

  static const storageKey = 'cart';

  final Cart _cart;
  final SharedPreferences? _prefs;

  void _changed() {
    notifyListeners();
    _prefs?.setStringList(storageKey, [
      for (final item in items)
        jsonEncode({
          'product': item.product.toJson(),
          'quantity': item.quantity,
        }),
    ]);
  }

  List<CartItem> get items => _cart.items;
  bool get isEmpty => _cart.isEmpty;
  int get totalQuantity => _cart.totalQuantity;
  double get totalPrice => _cart.totalPrice;

  int quantityOf(int productId) {
    for (var item in items){
      if(item.product.id == productId){
        return item.quantity;
      }
    }
    return 0;
  }

  void add(Product product, {int quantity = 1}) {
    try {
      _cart.add(product, quantity: quantity);
      _changed();
    } on OutOfStockException {
      rethrow;
    }
  }

  void decrease(int productId) {
    _cart.decrease(productId);
    _changed(); 
  }

  void remove(int productId) {
    _cart.remove(productId);
    _changed();
  }

  void clear() {
    _cart.clear();
    _changed();
  }
}
