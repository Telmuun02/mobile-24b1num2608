import 'package:flutter_test/flutter_test.dart';
import 'package:shoplite/models/order_status.dart';

void main() {
  test('OrderStatus: pending-ээс delivered хүртэлх дараалал', () {
    var status = OrderStatus.pending;
    final path = [status];

    while (status.next != null) {
      status = status.next!;
      path.add(status);
    }

    expect(path, [
      OrderStatus.pending,
      OrderStatus.paid,
      OrderStatus.shipped,
      OrderStatus.delivered,
    ]);
  });
}
