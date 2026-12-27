import 'package:flutter/foundation.dart';

class Product with ChangeNotifier {
  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.isFavorite = false,
  });

  /// Builds a product from a Firebase entry. Firebase stores whole numbers
  /// as ints (29 instead of 29.0) and may leave fields out, so every field
  /// is read defensively.
  factory Product.fromJson(String id, Map<String, dynamic> json) {
    return Product(
      id: id,
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      imageUrl: (json['imageUrl'] as String?) ?? '',
      isFavorite: json['isFavorite'] == true,
    );
  }

  final String id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  bool isFavorite;

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'isFavorite': isFavorite,
      };

  Product copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    String? imageUrl,
    bool? isFavorite,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  void setFavorite(bool value) {
    if (isFavorite == value) return;
    isFavorite = value;
    notifyListeners();
  }
}
