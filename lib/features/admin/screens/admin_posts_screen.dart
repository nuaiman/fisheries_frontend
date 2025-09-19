import 'dart:io';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';

import '../../../features/categories/models/category.dart';
import '../../../features/categories/notifiers/category_notifier.dart';
import '../../../features/posts/models/post.dart';
import '../../../features/posts/notifiers/post_notifier.dart';
import '../../posts/screens/add_post_screen.dart';

class AdminPostsScreen extends ConsumerWidget {
  const AdminPostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(postsProvider);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts Management', style: TextStyle(fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final newPost = await showDialog<Post>(
                context: context,
                // builder: (_) => PostDialog(categories: categories),
                builder: (_) => AddPostScreen(),
              );
              if (newPost != null) {
                await ref.read(postsProvider.notifier).createPost(newPost);
              }
            },
          ),
        ],
      ),
      body: posts.isEmpty
          ? const Center(child: Text('No posts found'))
          : ListView.builder(
              itemCount: posts.length,
              itemBuilder: (context, index) {
                final post = posts[index];
                return ListTile(
                  leading:
                      // post.imageFiles.isNotEmpty
                      //     ? Image.file(
                      //         post.imageFiles.first!,
                      //         width: 50,
                      //         height: 50,
                      //         fit: BoxFit.cover,
                      //       )
                      //     :
                      post.imageUrls.isNotEmpty
                      ? Image.network(
                          post.imageUrls.first,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        )
                      : const Icon(Icons.image, size: 50),
                  title: Text(post.name),
                  subtitle: Text(
                    '৳${post.price.toStringAsFixed(2)} • ${post.description}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          final updatedPost = await showDialog<Post>(
                            context: context,
                            builder: (_) =>
                                PostDialog(post: post, categories: categories),
                          );
                          if (updatedPost != null) {
                            await ref
                                .read(postsProvider.notifier)
                                .updatePost(updatedPost);
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await ref
                              .read(postsProvider.notifier)
                              .deletePost(post.id);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class PostDialog extends StatefulWidget {
  final Post? post;
  final List<Category> categories;

  const PostDialog({this.post, required this.categories, super.key});

  @override
  State<PostDialog> createState() => _PostDialogState();
}

class _PostDialogState extends State<PostDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _heightController;
  late TextEditingController _widthController;
  late TextEditingController _depthController;
  late TextEditingController _weightController;
  late TextEditingController _colorController;

  int? _selectedCategoryId;
  String _priceType = 'pc';
  List<File?> _pickedFiles = [];
  List<Uint8List?> _pickedBytes = [];

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.post?.name ?? '');
    _descController = TextEditingController(
      text: widget.post?.description ?? '',
    );
    _priceController = TextEditingController(
      text: widget.post?.price.toString() ?? '',
    );
    _heightController = TextEditingController(
      text: widget.post?.height?.toString() ?? '',
    );
    _widthController = TextEditingController(
      text: widget.post?.width?.toString() ?? '',
    );
    _depthController = TextEditingController(
      text: widget.post?.depth?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.post?.weight?.toString() ?? '',
    );
    _colorController = TextEditingController(text: widget.post?.color ?? '');

    _selectedCategoryId = widget.post?.categoryId;
    _priceType = widget.post?.priceType ?? 'pc';
    _pickedFiles = widget.post?.imageFiles ?? [];
    _pickedBytes = widget.post?.imageBytes ?? [];
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null) {
      if (kIsWeb) {
        _pickedBytes.add(result.files.single.bytes);
        if (result.files.single.path != null) {
          _pickedFiles.add(File(result.files.single.path!));
        }
      } else {
        if (result.files.single.path != null) {
          _pickedFiles.add(File(result.files.single.path!));
        }
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _heightController.dispose();
    _widthController.dispose();
    _depthController.dispose();
    _weightController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.post == null ? 'Create Post' : 'Update Post'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _priceType,
                decoration: const InputDecoration(labelText: 'Price Type'),
                items: const [
                  DropdownMenuItem(value: 'pc', child: Text('Piece')),
                  DropdownMenuItem(value: 'pr', child: Text('Pair')),
                  DropdownMenuItem(value: 'pk', child: Text('Pack')),
                ],
                onChanged: (val) => setState(() => _priceType = val ?? 'pc'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _selectedCategoryId,
                decoration: const InputDecoration(labelText: 'Category'),
                items: widget.categories
                    .map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (val) => setState(() => _selectedCategoryId = val),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _heightController,
                decoration: const InputDecoration(labelText: 'Height (inch)'),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _widthController,
                decoration: const InputDecoration(labelText: 'Width (inch)'),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _depthController,
                decoration: const InputDecoration(labelText: 'Depth (inch)'),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(labelText: 'Weight (gram)'),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _colorController,
                decoration: const InputDecoration(labelText: 'Color'),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ..._pickedFiles.map(
                    (f) => Image.file(
                      f!,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  ..._pickedBytes.map(
                    (b) => Image.memory(
                      b!,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Pick Image'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate() &&
                _selectedCategoryId != null) {
              final post = Post(
                id: widget.post?.id ?? 0,
                userId: widget.post?.userId ?? 0,
                categoryId: _selectedCategoryId!,
                name: _nameController.text,
                description: _descController.text,
                price: double.tryParse(_priceController.text) ?? 0,
                priceType: _priceType,
                height: double.tryParse(_heightController.text),
                width: double.tryParse(_widthController.text),
                depth: double.tryParse(_depthController.text),
                weight: double.tryParse(_weightController.text),
                color: _colorController.text,
                imageUrls: widget.post?.imageUrls ?? [],
                imageFiles: _pickedFiles,
                imageBytes: _pickedBytes,
              );
              Navigator.pop(context, post);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
