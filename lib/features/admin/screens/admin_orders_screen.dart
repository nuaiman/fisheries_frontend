import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../features/orders/notifiers/orders_notifier.dart';
import '../../../features/posts/notifiers/post_notifier.dart';
import '../../../features/posts/models/post.dart';

class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  String filterStatus = 'all';
  final List<String> statuses = [
    'all',
    'pending',
    'processing',
    'shipped',
    'received',
    'cancelled',
    'returned',
  ];

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final posts = ref.watch(postsProvider);

    final filteredOrders = filterStatus == 'all'
        ? orders
        : orders.where((o) => o.status == filterStatus).toList();

    Future<void> showStatusPicker({
      required String currentStatus,
      required void Function(String) onSelected,
    }) async {
      await showModalBottomSheet(
        context: context,
        isDismissible: true,
        builder: (context) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: statuses
                  .where((s) => s != 'all')
                  .map(
                    (s) => Card(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      child: ListTile(
                        title: Text(
                          s[0].toUpperCase() + s.substring(1),
                          style: TextStyle(
                            fontWeight: s == currentStatus
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: s == currentStatus
                                ? Theme.of(context).primaryColor
                                : Colors.black87,
                          ),
                        ),
                        onTap: () => Navigator.pop(context, s),
                      ),
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ).then((value) {
        if (value != null) onSelected(value);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders Management', style: TextStyle(fontSize: 20)),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: GestureDetector(
              onTap: () async {
                await showStatusPicker(
                  currentStatus: filterStatus,
                  onSelected: (status) => setState(() {
                    filterStatus = status;
                  }),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filter: ${filterStatus[0].toUpperCase() + filterStatus.substring(1)}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const Icon(Icons.keyboard_arrow_down),
                  ],
                ),
              ),
            ),
          ),

          // Orders list
          Expanded(
            child: filteredOrders.isEmpty
                ? const Center(
                    child: Text('No orders.', style: TextStyle(fontSize: 18)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          color: Theme.of(context).scaffoldBackgroundColor,
                          child: ExpansionTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.grey.shade300,
                              child: Text(order.id.toString()),
                            ),
                            title: Text(
                              '${order.customer} - ৳${order.total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: GestureDetector(
                              onTap: () async {
                                final Uri telUri = Uri(
                                  scheme: 'tel',
                                  path: order.phone,
                                );
                                if (await canLaunchUrl(telUri)) {
                                  await launchUrl(telUri);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Could not open dialer'),
                                    ),
                                  );
                                }
                              },
                              child: Text(
                                order.phone,
                                style: const TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            trailing: GestureDetector(
                              onTap: () async {
                                await showStatusPicker(
                                  currentStatus: order.status,
                                  onSelected: (newStatus) async {
                                    const correctPincode = '1234';
                                    final enteredPincode =
                                        await showDialog<String>(
                                          context: context,
                                          builder: (context) {
                                            String input = '';
                                            return AlertDialog(
                                              title: const Text(
                                                'Enter Pincode: 1234',
                                              ),
                                              content: TextField(
                                                autofocus: true,
                                                obscureText: true,
                                                keyboardType:
                                                    TextInputType.number,
                                                decoration:
                                                    const InputDecoration(
                                                      hintText: 'Enter pincode',
                                                    ),
                                                onChanged: (value) =>
                                                    input = value,
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.of(
                                                    context,
                                                  ).pop(null),
                                                  child: const Text('Cancel'),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () => Navigator.of(
                                                    context,
                                                  ).pop(input),
                                                  child: const Text('Confirm'),
                                                ),
                                              ],
                                            );
                                          },
                                        );

                                    if (enteredPincode == null) return;
                                    if (enteredPincode != correctPincode) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Incorrect pincode!'),
                                        ),
                                      );
                                      return;
                                    }

                                    await ref
                                        .read(ordersProvider.notifier)
                                        .updateOrderStatus(order.id, newStatus);
                                  },
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  order.status,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            children: order.items.map((item) {
                              final post = posts.firstWhere(
                                (p) => p.id == item.postId,
                                orElse: () => Post(
                                  id: item.postId,
                                  userId: 0,
                                  categoryId: 0,
                                  name: 'Post ID: ${item.postId}',
                                  description: '',
                                  price: item.price,
                                  priceType: '',
                                  height: null,
                                  width: null,
                                  depth: null,
                                  weight: null,
                                  color: '',
                                  imageUrls: [],
                                  imageFiles: [],
                                  imageBytes: [],
                                ),
                              );

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                child: Row(
                                  children: [
                                    post.imageUrls.isNotEmpty
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            child: Image.network(
                                              post.imageUrls.first,
                                              width: 60,
                                              height: 60,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : CircleAvatar(
                                            backgroundColor:
                                                Colors.grey.shade300,
                                            child: Text('${item.quantity}x'),
                                          ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            post.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            'Quantity: ${item.quantity}',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '৳${(item.price * item.quantity).toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
