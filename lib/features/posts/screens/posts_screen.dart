import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/pngs.dart';
import '../../admin/screens/admin_home_screen.dart';
import '../../auth/notifiers/auth_notifier.dart';
import '../../auth/screens/auth_screen.dart';
import '../../cart/notifiers/cart_notifier.dart';
import '../../cart/screens/cart_screen.dart';
import '../../categories/notifiers/category_notifier.dart';
import '../notifiers/category_notifier.dart';
import '../notifiers/filtered_post_notifier.dart';
import '../notifiers/post_notifier.dart';
import '../notifiers/search_notifier.dart';
import '../widgets/category_button.dart';
import 'post_details_screen.dart';

class PostsScreen extends ConsumerStatefulWidget {
  const PostsScreen({super.key});

  @override
  ConsumerState<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends ConsumerState<PostsScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    _searchController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(postsProvider);
    final categories = ref.watch(categoriesProvider);
    final filteredPosts = ref.watch(filteredItemsProvider);
    final cartItems = ref.watch(cartProvider);
    final cartQuantity = cartItems.length;
    // final auth = ref.watch(authProvider);

    print(filteredPosts[0].imageUrls);

    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Safe box
                SizedBox(height: kIsWeb ? 0 : 48),

                // Top bar
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  ref.read(authProvider).value == null
                                  ? AuthScreen()
                                  : AdminHomeScreen(),
                            ),
                          );
                        },
                        child: Image.asset(Pngs.logo, height: 40),
                      ),

                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => CartScreen()),
                          );
                        },
                        child: Badge(
                          isLabelVisible: cartQuantity > 0,
                          label: Text(
                            cartQuantity.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: Image.asset(Pngs.cart, height: 40),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search bar
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 200,
                      maxWidth: 600,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          ref.read(searchProvider.notifier).setQuery(value);
                        },
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 20,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFf7f7f7),
                          hintText: 'Search...',
                          hintStyle: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    _searchController.clear();
                                    ref
                                        .read(searchProvider.notifier)
                                        .clearQuery();
                                  },
                                ),
                        ),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Category buttons
                SizedBox(
                  height: 40,
                  child: ScrollConfiguration(
                    behavior: const ScrollBehavior().copyWith(
                      scrollbars: false,
                      dragDevices: {
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.touch,
                        PointerDeviceKind.stylus,
                        PointerDeviceKind.trackpad,
                      },
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: categories.map((category) {
                          return CategoryButton(
                            category: category,
                            onTap: () {
                              ref
                                  .read(categoryProvider.notifier)
                                  .setCategory(category);
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Divider(),

                // Posts section
                ListView.builder(
                  primary: false,
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final categoryPosts = filteredPosts
                        .where((post) => post.categoryId == category.id)
                        .toList();

                    if (categoryPosts.isEmpty) return const SizedBox.shrink();

                    final horizontalController = ScrollController();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category Title + scroll buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              category.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    CupertinoIcons.arrow_left_circle,
                                    size: 30,
                                  ),
                                  onPressed: () {
                                    horizontalController.animateTo(
                                      horizontalController.offset - 200,
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.ease,
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    CupertinoIcons.arrow_right_circle,
                                    size: 30,
                                  ),
                                  onPressed: () {
                                    horizontalController.animateTo(
                                      horizontalController.offset + 200,
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.ease,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Horizontal posts list
                        SizedBox(
                          height: 240,
                          child: ScrollConfiguration(
                            behavior: const ScrollBehavior().copyWith(
                              scrollbars: false,
                              dragDevices: {
                                PointerDeviceKind.mouse,
                                PointerDeviceKind.touch,
                                PointerDeviceKind.stylus,
                                PointerDeviceKind.trackpad,
                              },
                            ),
                            child: ListView.builder(
                              controller: horizontalController,
                              scrollDirection: Axis.horizontal,
                              itemCount: categoryPosts.length,
                              itemBuilder: (context, i) {
                                final post = categoryPosts[i];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              PostDetailsScreen(post: post),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 300,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              child: Image.network(
                                                post.imageUrls[0],
                                                fit: BoxFit.cover,
                                                width: double.infinity,
                                              ),
                                            ),
                                          ),
                                          ListTile(
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                ),
                                            title: Text(
                                              post.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            subtitle: Text(
                                              "৳ ${post.price.toStringAsFixed(2)} /${post.priceType}",
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                            ),
                                            trailing: IconButton(
                                              onPressed: () {
                                                ref
                                                    .read(cartProvider.notifier)
                                                    .addItem(post);
                                              },
                                              icon: Icon(
                                                Icons.shopping_bag_outlined,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
