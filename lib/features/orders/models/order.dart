class OrderItem {
  final int id;
  final int orderId;
  final int postId;
  final int quantity;
  final double price;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.postId,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] ?? 0,
      orderId: json['orderId'] ?? 0,
      postId: json['postId'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'postId': postId, 'quantity': quantity, 'price': price};
  }

  OrderItem copyWith({
    int? id,
    int? orderId,
    int? postId,
    int? quantity,
    double? price,
  }) {
    return OrderItem(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      postId: postId ?? this.postId,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
    );
  }

  @override
  String toString() {
    return 'OrderItem(id: $id, orderId: $orderId, postId: $postId, quantity: $quantity, price: $price)';
  }
}

class Order {
  final int id;
  final String customer;
  final String phone;
  final String address;
  final double total;
  final String status;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.customer,
    required this.phone,
    required this.address,
    required this.total,
    required this.status,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      customer: json['customer'],
      phone: json['phone'],
      address: json['address'],
      total: (json['total'] as num).toDouble(),
      status: json['status'] ?? 'pending',
      items: (json['items'] as List).map((i) => OrderItem.fromJson(i)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer': customer,
      'phone': phone,
      'address': address,
      'total': total,
      'status': status,
      'items': items.map((i) => i.toJson()).toList(),
    };
  }

  Order copyWith({
    int? id,
    String? customer,
    String? phone,
    String? address,
    double? total,
    String? status,
    List<OrderItem>? items,
  }) {
    return Order(
      id: id ?? this.id,
      customer: customer ?? this.customer,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      total: total ?? this.total,
      status: status ?? this.status,
      items: items ?? this.items,
    );
  }

  @override
  String toString() {
    return 'Order(id: $id, customer: $customer, phone: $phone, address: $address, total: $total, status: $status, items: $items)';
  }
}
