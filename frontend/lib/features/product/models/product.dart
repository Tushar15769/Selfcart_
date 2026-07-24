import 'package:flutter/foundation.dart';

@immutable
class Product {
  final String barcode;
  final String name;
  final String brand;
  final double price;
  final String image;
  final String category;

  const Product({
    required this.barcode,
    required this.name,
    required this.brand,
    required this.price,
    required this.image,
    required this.category,
  });

  Product copyWith({
    String? barcode,
    String? name,
    String? brand,
    double? price,
    String? image,
    String? category,
  }) {
    return Product(
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      price: price ?? this.price,
      image: image ?? this.image,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'barcode': barcode,
      'name': name,
      'brand': brand,
      'price': price,
      'image': image,
      'category': category,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      barcode: map['barcode'] as String? ?? '',
      name: map['name'] as String? ?? '',
      brand: map['brand'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      image: map['image'] as String? ?? '',
      category: map['category'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Product &&
        other.barcode == barcode &&
        other.name == name &&
        other.brand == brand &&
        other.price == price &&
        other.image == image &&
        other.category == category;
  }

  @override
  int get hashCode {
    return barcode.hashCode ^
        name.hashCode ^
        brand.hashCode ^
        price.hashCode ^
        image.hashCode ^
        category.hashCode;
  }

  @override
  String toString() {
    return 'Product(barcode: $barcode, name: $name, brand: $brand, '
        'price: $price, image: $image, category: $category)';
  }
}
