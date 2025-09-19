import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/orders/models/order.dart';
import '../../../features/posts/models/post.dart';
import '../models/cart.dart';

class CartNotifier extends Notifier<List<Cart>> {
  @override
  List<Cart> build() {
    return [];
  }

  void addItem(Post post, {int quantity = 1}) {
    final existingIndex = state.indexWhere((item) => item.post.id == post.id);
    List<Cart> updatedItems = [...state];

    if (existingIndex != -1) {
      final existingItem = updatedItems[existingIndex];

      updatedItems[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );
    } else {
      updatedItems.add(Cart(post: post, quantity: quantity));
    }
    state = updatedItems;
  }

  void removeItem(Post post) {
    state = state.where((item) => item.post.id != post.id).toList();
  }

  void updateQuantity(Post post, int quantity) {
    state = state.map((item) {
      if (item.post.id == post.id) return item.copyWith(quantity: quantity);
      return item;
    }).toList();
  }

  void increment(Post post) {
    final item = state.firstWhere((item) => item.post.id == post.id);
    updateQuantity(post, item.quantity + 1);
  }

  void decrement(Post post) {
    final item = state.firstWhere((item) => item.post.id == post.id);
    if (item.quantity > 1) {
      updateQuantity(post, item.quantity - 1);
    } else {
      // removeItem(post);
      return;
    }
  }

  double get total => state.fold(0, (sum, item) => sum + item.totalPrice);

  void clearCart() {
    state = [];
  }

  Order toOrder({
    required String customer,
    required String phone,
    required String address,
  }) {
    final itemsForApi = state.map((cartItem) {
      return OrderItem(
        id: 0,
        orderId: 0,
        postId: cartItem.post.id,
        quantity: cartItem.quantity,
        price: cartItem.post.price,
      );
    }).toList();

    final totalPrice = itemsForApi.fold(
      0.0,
      (sum, i) => sum + i.price * i.quantity,
    );

    return Order(
      id: 0,
      customer: customer,
      phone: phone,
      address: address,
      total: totalPrice,
      items: itemsForApi,
      status: 'pending',
    );
  }
}

// -----------------------------------------------------------------------------
final cartProvider = NotifierProvider<CartNotifier, List<Cart>>(
  CartNotifier.new,
);
