import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../models/order.dart';
import '../../models/order_status.dart';

class OrderCloudRepository {
  OrderCloudRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _orders(String uid) =>
      _db.collection('users').doc(uid).collection('orders');

  Future<String> upload(String uid, Order order) async {
    final doc = _orders(uid).doc(order.cloudKey);
    await doc.set({...order.toFirestore(), 'updatedAt': FieldValue.serverTimestamp()});
    return doc.id;
  }

  Future<int> uploadAll(String uid, List<Order> orders) async {
    if (orders.isEmpty) return 0;
    final batch = _db.batch();
    for (final order in orders) {
      batch.set(_orders(uid).doc(order.cloudKey), {
        ...order.toFirestore(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
    return orders.length;
  }

  Stream<List<Order>> watch(String uid) => _orders(uid)
      .orderBy('createdAt', descending: true)
      .snapshots(includeMetadataChanges: true)
      .map((snap) => [
            for (final d in snap.docs)
              Order.fromFirestore(d.id, d.data())
                  .copyWith(hasPendingWrites: d.metadata.hasPendingWrites),
          ]);

  Future<void> updateStatus(String uid, String remoteId, OrderStatus status) {
    return _orders(uid).doc(remoteId).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
