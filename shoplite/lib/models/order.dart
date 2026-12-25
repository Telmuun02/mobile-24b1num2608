// Лаборатори 5 — Даалгавар B1. Захиалгын модель.
// TODO бүрийг хэрэгжүүлж `flutter test test/lab5_test.dart --plain-name "1. Order модель"`-ийг ногоон болго.

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;

import 'cart.dart';
import 'order_status.dart';

/// Хүргэлтийн төрөл ба үнэ (бэлэн).
enum DeliveryMethod {
  standard('Энгийн (2–3 хоног)', 5),
  express('Шуурхай (24 цаг)', 15);

  const DeliveryMethod(this.label, this.fee);

  final String label;
  final double fee;
}

/// Мөнгөн дүнг 2 орон хүртэл тоймлоно (бэлэн).
double _round2(double v) => (v * 100).round() / 100;

/// Захиалгын нэг мөр. Үнийг захиалах үеийнхээр нь хадгална —
/// дараа нь барааны үнэ өөрчлөгдсөн ч түүх өөрчлөгдөхгүй.
class OrderItem {
  final int productId;
  final String title;
  final double price; // хөнгөлөлттэй нэгжийн үнэ
  final int quantity;

  const OrderItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.quantity,
  });

  /// 1.1 Мөрийн дүн = price × quantity, 2 орон хүртэл тоймлосон (_round2).
  double get subtotal {
    return _round2(price * quantity);
  }

  /// 1.3 order_items хүснэгтийн мөр. Түлхүүрүүд (баганын нэр):
  /// 'order_id', 'product_id', 'title', 'price', 'quantity'.
  Map<String, Object?> toMap(int orderId) {
    return {
      'order_id': orderId,
      'product_id': productId,
      'title': title,
      'price': price,
      'quantity': quantity,
    };
  }

  /// 1.4 toMap-ийн эсрэг.
  factory OrderItem.fromMap(Map<String, Object?> map) {
    return OrderItem(
      productId: map['product_id'] as int,
      title: map['title'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int,
    );
  }

  /// Лаб 6: Firestore баримт доторх массивын элемент (camelCase).
  /// A1. Түлхүүрүүд: productId, title, price, quantity.
  Map<String, Object?> toFirestore() {
    return {
      'productId': productId,
      'title': title,
      'price': price,
      'quantity': quantity,
    };
  }

  /// A1. Firestore тоог int / double аль нь ч буцааж болно →
  /// `(map['quantity'] as num).toInt()`, `(map['price'] as num).toDouble()`.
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
  final int? id; // DB-д хадгалсны дараа олгогдоно
  final String? remoteId; // Лаб 6: Firestore баримтын id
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

  /// 1.1 Сагсны мөрүүдээс шинэ захиалга үүсгэнэ.
  /// - createdAt: [now] эсвэл DateTime.now()
  /// - customerName, phone, address-ийн хоёр талын зайг хасна (trim)
  /// - CartItem бүрээс OrderItem: productId, title, price = product.discountedPrice, quantity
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

  /// 1.2 Барааны нийт дүн (мөрүүдийн subtotal-ийн нийлбэр, _round2). Санаа: fold.
  double get itemsTotal {
    return _round2(items.fold(0, (sum, item) => sum + item.subtotal));
  }

  /// 1.2 Нийт дүн = itemsTotal + delivery.fee (_round2).
  double get total {
    return _round2(itemsTotal + delivery.fee);
  }

  /// 1.1 Нийт ширхэг (quantity-ийн нийлбэр).
  int get itemCount {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  /// 1.3 orders хүснэгтийн мөр (items тусдаа хүснэгтэд).
  /// Түлхүүр: 'id' (зөвхөн id != null үед — collection if), 'created_at' (ISO 8601 текст),
  /// 'status' (enum.name), 'customer_name', 'phone', 'address', 'delivery' (enum.name), 'total'.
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

  /// 1.4 toMap-ийн эсрэг. DateTime.parse, OrderStatus.values.byName, DeliveryMethod.values.byName.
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

  // ---------------------------------------------------------------- Лаб 6

  /// Firestore-ийн баримтын id. Нэг захиалгыг хэд дахин upload хийсэн ч
  /// ижил id гарна (idempotent) — давхардал үүсэхгүй.
  /// A2. `'${createdAt.microsecondsSinceEpoch}-${id ?? 0}'`  (жишээ: '1764554400000000-3')
  String get cloudKey => '${createdAt.microsecondsSinceEpoch}-${id ?? 0}';

  /// users/{uid}/orders/{cloudKey} баримт. Мөрүүдийг тусдаа хүснэгтэд биш,
  /// баримт дотор массив болгон хадгална (NoSQL — denormalization).
  /// A3. Түлхүүрүүд: localId (= id), createdAt (Timestamp.fromDate), status (name),
  /// customerName, phone, address, delivery (name), itemCount, total,
  /// items (мөр бүрийн toFirestore() — List).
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

  /// A4. toFirestore-ийн эсрэг. remoteId = docId; createdAt → (… as Timestamp).toDate();
  /// items → `[for (final raw in data['items'] as List) OrderItem.fromFirestore(Map<String, dynamic>.from(raw as Map))]`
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

  /// Зарим талбарыг сольсон хуулбар (бэлэн).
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
