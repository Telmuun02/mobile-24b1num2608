import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/product.dart';

class FavoritesCloudRepository {
  FavoritesCloudRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _favorites(String uid) =>
      _db.collection('users').doc(uid).collection('favorites');

  Future<List<Product>> fetch(String uid) async {
    final snap = await _favorites(uid).get();
    return [for (final d in snap.docs) Product.fromJson(d.data())];
  }

  Future<void> add(String uid, Product product) =>
      _favorites(uid).doc('${product.id}').set(product.toJson());

  Future<void> remove(String uid, int productId) =>
      _favorites(uid).doc('$productId').delete();

  Future<void> addAll(String uid, Iterable<Product> products) async {
    final batch = _db.batch();
    for (final product in products) {
      batch.set(_favorites(uid).doc('${product.id}'), product.toJson());
    }
    await batch.commit();
  }
}
