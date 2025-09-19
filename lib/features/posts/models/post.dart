import 'dart:io';
import 'dart:typed_data';
import '../../../core/constants/base_url.dart';

class Post {
  final int id;
  final int userId;
  final int categoryId;
  final String name;
  final String description;
  final double price;
  final String? priceType;
  final double? height;
  final double? width;
  final double? depth;
  final double? weight;
  final String? color;

  // Server image URLs
  final List<String> imageUrls;

  // Local files / bytes for upload (frontend only)
  final List<File?> imageFiles;
  final List<Uint8List?> imageBytes;

  Post({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.priceType,
    this.height,
    this.width,
    this.depth,
    this.weight,
    this.color,
    required this.imageUrls,
    required this.imageFiles,
    required this.imageBytes,
  });

  Post copyWith({
    int? id,
    int? userId,
    int? categoryId,
    String? name,
    String? description,
    double? price,
    String? priceType,
    double? height,
    double? width,
    double? depth,
    double? weight,
    String? color,
    List<String>? imageUrls,
    List<File?>? imageFiles,
    List<Uint8List?>? imageBytes,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      priceType: priceType ?? this.priceType,
      height: height ?? this.height,
      width: width ?? this.width,
      depth: depth ?? this.depth,
      weight: weight ?? this.weight,
      color: color ?? this.color,
      imageUrls: imageUrls ?? this.imageUrls,
      imageFiles: imageFiles ?? this.imageFiles,
      imageBytes: imageBytes ?? this.imageBytes,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'categoryId': categoryId,
    'name': name,
    'description': description,
    'price': price,
    'priceType': priceType,
    'height': height,
    'width': width,
    'depth': depth,
    'weight': weight,
    'color': color,
    'imageUrls': imageUrls,
  };

  factory Post.fromJson(Map<String, dynamic> json) {
    List<String> urls = [];
    if (json['imageUrls'] != null && json['imageUrls'] is List) {
      urls = List<String>.from(json['imageUrls'].map((u) => '$baseUrl$u'));
    }

    return Post(
      id: json['id'],
      userId: json['userId'],
      categoryId: json['categoryId'],
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      priceType: json['priceType'],
      height: (json['height'] as num?)?.toDouble(),
      width: (json['width'] as num?)?.toDouble(),
      depth: (json['depth'] as num?)?.toDouble(),
      weight: (json['weight'] as num?)?.toDouble(),
      color: json['color'],
      imageUrls: urls,
      imageFiles: [],
      imageBytes: [],
    );
  }

  @override
  String toString() {
    return 'Post(id: $id, name: $name, images: $imageUrls)';
  }
}
