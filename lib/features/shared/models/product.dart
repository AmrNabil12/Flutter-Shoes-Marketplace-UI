import 'package:flutter/material.dart';

class ProductColor {
  const ProductColor({required this.name, required this.value});

  final String name;
  final Color value;
}

class Product {
  const Product({
    required this.id,
    required this.brand,
    required this.name,
    required this.images,
    required this.price,
    this.oldPrice,
    required this.rating,
    required this.reviewCount,
    required this.colors,
    required this.sizes,
    required this.category,
    required this.inStock,
    this.limitedSizesLeft = const <String>[],
    this.description = '',
    this.materials = '',
    this.care = '',
  });

  final String id;
  final String brand;
  final String name;
  final List<String> images;
  final double price;
  final double? oldPrice;
  final double rating;
  final int reviewCount;
  final List<ProductColor> colors;
  final List<String> sizes;
  final String category;
  final bool inStock;
  final List<String> limitedSizesLeft;
  final String description;
  final String materials;
  final String care;

  int? get discountPercent {
    if (oldPrice == null || oldPrice == 0 || oldPrice! <= price) return null;
    return (((oldPrice! - price) / oldPrice!) * 100).round();
  }
}
