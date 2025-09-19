import '../../../features/posts/models/post.dart';

class Cart {
  final Post post;
  final int quantity;

  Cart({required this.post, required this.quantity});

  Cart copyWith({int? quantity}) {
    return Cart(post: post, quantity: quantity ?? this.quantity);
  }

  double get totalPrice => post.price * quantity;
}
