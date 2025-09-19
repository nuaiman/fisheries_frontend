import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/order_api.dart';
import '../models/order.dart';

class OrdersNotifier extends Notifier<List<Order>> {
  @override
  List<Order> build() {
    // Start with empty list
    fetchOrders();
    return [];
  }

  Future<void> fetchOrders() async {
    try {
      final orders = await OrderApi.getOrders();
      state = orders;
    } catch (_) {
      // optionally handle error
    }
  }

  Future<void> createOrder(Order order) async {
    try {
      final newOrder = await OrderApi.createOrder(order);
      state = [...state, newOrder];
    } catch (_) {
      // optionally handle error
    }
  }

  Future<void> deleteOrder(int id) async {
    try {
      await OrderApi.deleteOrder(id);
      state = state.where((o) => o.id != id).toList();
    } catch (_) {
      // optionally handle error
    }
  }

  Future<void> updateOrderStatus(int orderId, String newStatus) async {
    try {
      final updatedStatus = await OrderApi.updateOrderStatus(
        orderId,
        newStatus,
      );

      state = [
        for (final o in state)
          if (o.id == orderId) o.copyWith(status: updatedStatus) else o,
      ];
    } catch (_) {
      // optionally handle error
    }
  }
}

// -----------------------------------------------------------------------------
final ordersProvider = NotifierProvider<OrdersNotifier, List<Order>>(
  OrdersNotifier.new,
);
