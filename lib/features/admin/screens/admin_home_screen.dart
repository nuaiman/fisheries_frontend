import 'package:flutter/material.dart';

import 'admin_categories_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_posts_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    AdminOrdersScreen(),
    AdminPostsScreen(),
    AdminCategoriesScreen(),
  ];

  final List<BottomNavigationBarItem> _navItems = const [
    BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Orders'),
    BottomNavigationBarItem(icon: Icon(Icons.post_add), label: 'Posts'),
    BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Categories'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        items: _navItems,
      ),
    );
  }
}
