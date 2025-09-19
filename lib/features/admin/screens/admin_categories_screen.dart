import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/categories/notifiers/category_notifier.dart';

class AdminCategoriesScreen extends ConsumerWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories', style: TextStyle(fontSize: 20)),
      ),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ExpansionTile(
              title: Text(cat.name, style: const TextStyle(fontSize: 18)),
              children: [
                ListTile(
                  leading: const Icon(Icons.edit),
                  title: const Text('Edit Category'),
                  onTap: () async {
                    final newName = await _showInputDialog(
                      context,
                      title: 'Update Category',
                      initialValue: cat.name,
                    );
                    if (newName != null && newName.isNotEmpty) {
                      await ref
                          .read(categoriesProvider.notifier)
                          .updateCategory(cat.id, newName, ref);
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text('Delete Category'),
                  onTap: () async {
                    final confirm = await _showConfirmDialog(
                      context,
                      'Delete Category "${cat.name}"?',
                    );
                    if (confirm) {
                      await ref
                          .read(categoriesProvider.notifier)
                          .deleteCategory(cat.id, ref);
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final name = await _showInputDialog(context, title: 'Add Category');
          if (name != null && name.isNotEmpty) {
            await ref
                .read(categoriesProvider.notifier)
                .createCategory(name, ref);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Show a simple input dialog
  static Future<String?> _showInputDialog(
    BuildContext context, {
    required String title,
    String initialValue = '',
  }) async {
    final controller = TextEditingController(text: initialValue);
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  /// Show a simple confirmation dialog
  static Future<bool> _showConfirmDialog(
    BuildContext context,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    // If the dialog was dismissed, return false by default
    return result ?? false;
  }
}
