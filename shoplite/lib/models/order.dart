import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;

import 'cart.dart';
import 'order_status.dart';

enum DeliveryMethod {
  standard('Энгийн (2–3 хоног)', 5),
  express('Шуурхай (24 цаг)', 15);

  const DeliveryMethod(this.label, this.fee);

  final String label;
  final double fee;
}

double _round2(double v) => (v * 100).round() / 100;

class OrderItem {
  final int productId;
  final String title;
  final double price;
  final int quantity;

  const OrderItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.quantity,
  });

  double get subtotal {
    return _round2(price * quantity);
  }

  Map<String, Object?> toMap(int orderId) {
    return {
      'order_id': orderId,
      'product_id': productId,
      'title': title,
      'price': price,
      'quantity': quantity,
    };
  }

  factory OrderItem.fromMap(Map<String, Object?> map) {
    return OrderItem(
      productId: map['product_id'] as int,
      title: map['title'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int,
    );
  }

  Map<String, Object?> toFirestore() {
    return {
      'productId': productId,
      'title': title,
      'price': price,
      'quantity': quantity,
    };
  }

  factory OrderItem.fromFirestore(Map<String, dynamic> map) {
    return OrderItem(
      productId: (map['productId'] as num).toInt(),
      title: map['title'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: (map['quantity'] as num).toInt(),
    );
  }
}

class Order {
  final int? id;
  final String? remoteId;
  final DateTime createdAt;
  final OrderStatus status;
  final String customerName;
  final String phone;
  final String address;
  final DeliveryMethod delivery;
  final List<OrderItem> items;
  final String? note;
  final bool hasPendingWrites;

  const Order({
    this.id,
    this.remoteId,
    required this.createdAt,
    this.status = OrderStatus.pending,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.delivery,
    required this.items,
    this.note,
    this.hasPendingWrites = false,
  });

  factory Order.fromCart(
    List<CartItem> cartItems, {
    required String customerName,
    required String phone,
    required String address,
    required DeliveryMethod delivery,
    String? note,
    DateTime? now,
  }) {
    final trimmedNote = note?.trim() ?? '';
    return Order(
      createdAt: now ?? DateTime.now(),
      customerName: customerName.trim(),
      phone: phone.trim(),
      address: address.trim(),
      delivery: delivery,
      note: trimmedNote.isEmpty ? null : trimmedNote,
      items: [
        for (final item in cartItems)
          OrderItem(
            productId: item.product.id,
            title: item.product.title,
            price: item.product.discountedPrice,
            quantity: item.quantity,
          ),
      ],
    );
  }

  double get itemsTotal {
    return _round2(items.fold(0, (sum, item) => sum + item.subtotal));
  }

  double get total {
    return _round2(itemsTotal + delivery.fee);
  }

  int get itemCount {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'created_at': createdAt.toIso8601String(),
      'status': status.name,
      'customer_name': customerName,
      'phone': phone,
      'address': address,
      'delivery': delivery.name,
      'total': total,
      'note': note,
    };
  }

  factory Order.fromMap(Map<String, Object?> map, List<OrderItem> items) {
    return Order(
      id: map['id'] as int?,
      createdAt: DateTime.parse(map['created_at'] as String),
      status: OrderStatus.values.byName(map['status'] as String),
      customerName: map['customer_name'] as String,
      phone: map['phone'] as String,
      address: map['address'] as String,
      delivery: DeliveryMethod.values.byName(map['delivery'] as String),
      note: map['note'] as String?,
      items: items,
    );
  }

  String get cloudKey => '${createdAt.microsecondsSinceEpoch}-${id ?? 0}';

  Map<String, Object?> toFirestore() {
    return {
      'localId': id,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status.name,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'delivery': delivery.name,
      'itemCount': itemCount,
      'total': total,
      if (note != null) 'note': note,
      'items': [for (final i in items) i.toFirestore()],
    };
  }

  factory Order.fromFirestore(String docId, Map<String, dynamic> data) {
    return Order(
      id: (data['localId'] as num?)?.toInt(),
      remoteId: docId,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      status: OrderStatus.values.byName(data['status'] as String),
      customerName: data['customerName'] as String,
      phone: data['phone'] as String,
      address: data['address'] as String,
      delivery: DeliveryMethod.values.byName(data['delivery'] as String),
      note: data['note'] as String?,
      items: [
        for (final raw in data['items'] as List)
          OrderItem.fromFirestore(Map<String, dynamic>.from(raw as Map)),
      ],
    );
  }

  Order copyWith({int? id, String? remoteId, OrderStatus? status, bool? hasPendingWrites}) => Order(
        id: id ?? this.id,
        remoteId: remoteId ?? this.remoteId,
        createdAt: createdAt,
        status: status ?? this.status,
        customerName: customerName,
        phone: phone,
        address: address,
        delivery: delivery,
        items: items,
        note: note,
        hasPendingWrites: hasPendingWrites ?? this.hasPendingWrites,
      );
}
