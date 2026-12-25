import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoplite/data/firebase/order_cloud_repository.dart';
import 'package:shoplite/models/order.dart';

void main() {
  test(
    'upload: нэг захиалгыг 2 удаа илгээхэд Firestore-д 1 баримт үүснэ',
    () async {
      final db = FakeFirebaseFirestore();
      final repo = OrderCloudRepository(db);
      final order = Order(
        id: 3,
        createdAt: DateTime(2026, 12, 25, 10),
        customerName: 'Бат',
        phone: '99112233',
        address: 'БЗД, 26-р хороо, 15-р байр',
        delivery: DeliveryMethod.standard,
        items: const [
          OrderItem(productId: 1, title: 'Bag', price: 45, quantity: 1),
        ],
      );

      await repo.upload('bat123', order);
      await repo.upload('bat123', order);

      final docs = (await db.collection('users/bat123/orders').get()).docs;
      expect(docs, hasLength(1));
      expect(docs.single.id, order.cloudKey);
    },
  );
}
