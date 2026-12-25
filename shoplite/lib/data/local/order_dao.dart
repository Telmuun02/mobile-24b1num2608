import 'package:sqflite/sqflite.dart';

import '../../models/order.dart';
import '../../models/order_status.dart';

class OrderDao {
  OrderDao(this._db);

  final Database _db;

  Future<int> insert(Order order) {
    return _db.transaction((txn) async {
      final id = await txn.insert('orders', order.toMap()..remove('id'));
      final batch = txn.batch();
      for (final item in order.items) {
        batch.insert('order_items', item.toMap(id));
      }
      await batch.commit(noResult: true);
      return id;
    });
  }

  Future<List<Order>> getAll() async {
    final rows = await _db.query('orders', orderBy: 'created_at DESC, id DESC');
    return [
      for (final row in rows)
        Order.fromMap(row, await _itemsOf(row['id'] as int)),
    ];
  }

  Future<Order?> getById(int id) async {
    final rows = await _db.query('orders', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Order.fromMap(rows.first, await _itemsOf(id));
  }

  Future<int> updateStatus(int id, OrderStatus status) {
    return _db.update(
      'orders',
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) {
    return _db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<OrderItem>> _itemsOf(int orderId) async {
    final rows = await _db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'id',
    );
    return rows.map(OrderItem.fromMap).toList();
  }
}
