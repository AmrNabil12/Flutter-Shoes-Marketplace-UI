import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models/catalog_filter.dart';
import '../models/product.dart';
import '../models/review.dart';

class MockProductRepository {
  final Random _random = Random();

  final List<String> categories = const [
    'Running',
    'Casual',
    'Sneakers',
    'Boots',
    'Sandals',
    'Sale',
  ];

  final List<String> brands = const ['Nike', 'Adidas', 'Puma', 'New Balance', 'Asics', 'Reebok'];

  Future<void> _delay({int ms = 900}) async {
    await Future.delayed(Duration(milliseconds: ms + _random.nextInt(700)));
  }

  List<Product> get _products => _mockProducts;

  Future<List<Product>> getFeaturedProducts() async {
    await _delay();
    return _products.where((p) => p.rating >= 4.5).take(6).toList();
  }

  Future<List<Product>> getNewArrivals() async {
    await _delay(ms: 1100);
    return _products.reversed.take(8).toList();
  }

  Future<List<Product>> getProducts({
    String? category,
    CatalogFilter? filter,
    SortOption sort = SortOption.popular,
    int page = 1,
    int pageSize = 8,
    String? query,
  }) async {
    await _delay(ms: 1000);
    Iterable<Product> items = _products;

    if (category != null && category.isNotEmpty && category != 'All') {
      items = items.where((p) => p.category.toLowerCase() == category.toLowerCase());
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase();
      items = items.where(
        (p) =>
            p.name.toLowerCase().contains(q) ||
            p.brand.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q),
      );
    }

    if (filter != null) {
      items = items.where(
        (p) => p.price >= filter.priceRange.start && p.price <= filter.priceRange.end,
      );
      if (filter.sizes.isNotEmpty) {
        items = items.where((p) => p.sizes.any(filter.sizes.contains));
      }
      if (filter.colorNames.isNotEmpty) {
        items = items.where((p) => p.colors.any((c) => filter.colorNames.contains(c.name)));
      }
      if (filter.brands.isNotEmpty) {
        items = items.where((p) => filter.brands.contains(p.brand));
      }
      if (filter.minRating > 0) {
        items = items.where((p) => p.rating >= filter.minRating);
      }
      if (filter.inStockOnly) {
        items = items.where((p) => p.inStock);
      }
    }

    final list = items.toList();
    list.sort((a, b) {
      switch (sort) {
        case SortOption.newest:
          return b.id.compareTo(a.id);
        case SortOption.priceLowHigh:
          return a.price.compareTo(b.price);
        case SortOption.priceHighLow:
          return b.price.compareTo(a.price);
        case SortOption.rating:
          return b.rating.compareTo(a.rating);
        case SortOption.popular:
          return b.reviewCount.compareTo(a.reviewCount);
      }
    });

    final start = (page - 1) * pageSize;
    if (start >= list.length) return [];
    final end = min(start + pageSize, list.length);
    return list.sublist(start, end);
  }

  Future<List<Product>> getProductsByIds(List<String> ids) async {
    await _delay(ms: 500);
    return _products.where((p) => ids.contains(p.id)).toList();
  }

  Future<Product?> getProductById(String id) async {
    await _delay(ms: 850);
    return _products.where((p) => p.id == id).cast<Product?>().firstOrNull;
  }

  Future<List<Review>> getReviews(String productId) async {
    await _delay(ms: 700);
    return [
      Review(
        id: 'r1-$productId',
        userName: 'Nora A.',
        rating: 5,
        comment: 'Excellent fit and premium feel. Worth every penny.',
        date: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Review(
        id: 'r2-$productId',
        userName: 'Karim M.',
        rating: 4,
        comment: 'Great comfort for daily wear. Took one day to break in.',
        date: DateTime.now().subtract(const Duration(days: 7)),
      ),
      Review(
        id: 'r3-$productId',
        userName: 'Salma R.',
        rating: 4.5,
        comment: 'Beautiful color and true to size.',
        date: DateTime.now().subtract(const Duration(days: 10)),
      ),
    ];
  }

  Future<List<String>> getTrendingSearches() async {
    await _delay(ms: 450);
    return ['white sneakers', 'running shoes', 'black boots', 'sale 50%', 'puma'];
  }

  Future<List<String>> getSearchSuggestions(String query) async {
    await _delay(ms: 300);
    if (query.isEmpty) return [];
    return _products
        .map((p) => p.name)
        .where((name) => name.toLowerCase().contains(query.toLowerCase()))
        .take(6)
        .toList();
  }
}

const List<Product> _mockProducts = [
  Product(
    id: 'p1',
    brand: 'Nike',
    name: 'Air Zoom Pulse Runner',
    images: [
      'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800&q=80',
      'https://images.unsplash.com/photo-1605348532760-6753d2c43329?w=800&q=80',
    ],
    price: 149,
    oldPrice: 189,
    rating: 4.7,
    reviewCount: 328,
    colors: [ProductColor(name: 'Black', value: Colors.black), ProductColor(name: 'White', value: Colors.white)],
    sizes: ['40', '41', '42', '43', '44'],
    category: 'Running',
    inStock: true,
    limitedSizesLeft: ['44'],
    description: 'Engineered mesh upper with responsive cushioning for all-day runs.',
    materials: 'Mesh upper, rubber outsole, foam midsole',
    care: 'Wipe clean with soft brush and mild soap.',
  ),
  Product(
    id: 'p2',
    brand: 'Adidas',
    name: 'Ultralite Street Sneaker',
    images: [
      'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=800&q=80',
      'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=800&q=80',
    ],
    price: 119,
    oldPrice: 149,
    rating: 4.4,
    reviewCount: 198,
    colors: [ProductColor(name: 'Blue', value: Colors.blue), ProductColor(name: 'Grey', value: Colors.grey)],
    sizes: ['39', '40', '41', '42', '43'],
    category: 'Sneakers',
    inStock: true,
    description: 'Lightweight knit sneaker made for city movement and comfort.',
    materials: 'Knit textile and EVA sole',
    care: 'Do not machine wash. Spot clean only.',
  ),
  Product(
    id: 'p3',
    brand: 'Puma',
    name: 'Retro Court Leather',
    images: [
      'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?w=800&q=80',
      'https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?w=800&q=80',
    ],
    price: 99,
    rating: 4.1,
    reviewCount: 89,
    colors: [ProductColor(name: 'White', value: Colors.white), ProductColor(name: 'Green', value: Colors.green)],
    sizes: ['40', '41', '42', '43'],
    category: 'Casual',
    inStock: true,
    description: 'Vintage-inspired leather court silhouette with modern cushioning.',
    materials: 'Leather upper, textile lining',
    care: 'Use leather cleaner and keep away from moisture.',
  ),
  Product(
    id: 'p4',
    brand: 'New Balance',
    name: 'TrailGuard Mountain Boot',
    images: [
      'assets/images/TrailGuard_Mountain_Boot.webp',
      'https://images.unsplash.com/photo-1605812860427-4024433a70fd?w=800&q=80',
    ],
    price: 179,
    oldPrice: 229,
    rating: 4.8,
    reviewCount: 412,
    colors: [ProductColor(name: 'Brown', value: Color(0xFF8D6E63)), ProductColor(name: 'Black', value: Colors.black)],
    sizes: ['41', '42', '43', '44', '45'],
    category: 'Boots',
    inStock: true,
    limitedSizesLeft: ['45'],
    description: 'Water-resistant boot with enhanced traction and ankle support.',
    materials: 'Suede + waterproof membrane + rugged outsole',
    care: 'Brush mud and let dry naturally.',
  ),
  Product(
    id: 'p5',
    brand: 'Asics',
    name: 'CloudRide Pro Max Cushion Running Shoes with Extended Adaptive Stability Chassis',
    images: [
      'https://images.unsplash.com/photo-1539185441755-769473a23570?w=800&q=80',
      'https://images.unsplash.com/photo-1491553895911-0055eca6402d?w=800&q=80',
    ],
    price: 159,
    oldPrice: 199,
    rating: 4.9,
    reviewCount: 521,
    colors: [ProductColor(name: 'Orange', value: Colors.orange), ProductColor(name: 'Black', value: Colors.black)],
    sizes: ['39', '40', '41', '42'],
    category: 'Running',
    inStock: true,
    limitedSizesLeft: ['39'],
    description: 'Premium race-inspired trainer with adaptive support rails.',
    materials: 'Flyknit upper, carbon plate, high rebound foam',
    care: 'Use cold water and air dry.',
  ),
  Product(
    id: 'p6',
    brand: 'Reebok',
    name: 'Minimal Sandal Slip',
    images: [
      'https://images.unsplash.com/photo-1603808033192-082d6919d3e1?w=800&q=80',
      'https://images.unsplash.com/photo-1537984822441-cff330075342?w=800&q=80',
    ],
    price: 59,
    rating: 3.9,
    reviewCount: 36,
    colors: [ProductColor(name: 'Beige', value: Color(0xFFD7CCC8)), ProductColor(name: 'Black', value: Colors.black)],
    sizes: ['38', '39', '40', '41'],
    category: 'Sandals',
    inStock: false,
    description: 'Simple summer sandal with cushioned footbed.',
    materials: 'Synthetic straps and foam base',
    care: 'Hand wash gently.',
  ),
  Product(
    id: 'p7',
    brand: 'Nike',
    name: 'Street Flex Knit',
    images: [
      'assets/images/strret_flex_knit.jpg',
      'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=800&q=80',
    ],
    price: 89,
    oldPrice: 129,
    rating: 4.2,
    reviewCount: 145,
    colors: [ProductColor(name: 'Grey', value: Colors.grey), ProductColor(name: 'Red', value: Colors.red)],
    sizes: ['40', '41', '42', '43'],
    category: 'Sale',
    inStock: true,
    description: 'Flexible knit upper and stylish profile for everyday style.',
    materials: 'Textile upper and rubber pods',
    care: 'Use shoe wipes after use.',
  ),
  Product(
    id: 'p8',
    brand: 'Adidas',
    name: 'Prime Sprint X',
    images: [
      'https://images.unsplash.com/photo-1562183241-b937e95585b6?w=800&q=80',
      'https://images.unsplash.com/photo-1560769629-975ec94e6a86?w=800&q=80',
    ],
    price: 139,
    oldPrice: 169,
    rating: 4.6,
    reviewCount: 275,
    colors: [ProductColor(name: 'Navy', value: Color(0xFF1A237E)), ProductColor(name: 'White', value: Colors.white)],
    sizes: ['40', '41', '42', '43', '44'],
    category: 'Running',
    inStock: true,
    description: 'Training and race hybrid with responsive toe-off.',
    materials: 'Engineered mesh and lightstrike foam',
    care: 'Clean with damp cloth.',
  ),
  Product(
    id: 'p9',
    brand: 'Puma',
    name: 'Classic Desert Boot',
    images: [
      'assets/images/classic_desert_boot.jpg',
      'https://images.unsplash.com/photo-1563170351-be82bc888aa4?w=800&q=80',
    ],
    price: 129,
    rating: 4.0,
    reviewCount: 67,
    colors: [ProductColor(name: 'Brown', value: Color(0xFFA1887F)), ProductColor(name: 'Tan', value: Color(0xFFD7BFAE))],
    sizes: ['41', '42', '43'],
    category: 'Boots',
    inStock: true,
    description: 'Timeless boot shape for autumn style.',
    materials: 'Suede and crepe style sole',
    care: 'Protect with suede spray.',
  ),
  Product(
    id: 'p10',
    brand: 'Asics',
    name: 'Daily Glide',
    images: [
      'assets/images/daily_glide.webp',
      'https://images.unsplash.com/photo-1618354691373-d851c5c3a990?w=800&q=80',
    ],
    price: 109,
    oldPrice: 139,
    rating: 4.3,
    reviewCount: 138,
    colors: [ProductColor(name: 'Purple', value: Colors.purple), ProductColor(name: 'Black', value: Colors.black)],
    sizes: ['39', '40', '41', '42', '43'],
    category: 'Sale',
    inStock: true,
    description: 'Soft stride comfort for everyday runners.',
    materials: 'Foam midsole and engineered upper',
    care: 'Do not bleach.',
  ),
  Product(
    id: 'p11',
    brand: 'Reebok',
    name: 'Urban Layer Slip-On',
    images: [
      'assets/images/urban_layer_slip_on.webp',
      'https://images.unsplash.com/photo-1517142089942-ba376ce32a2e?w=800&q=80',
    ],
    price: 79,
    rating: 3.8,
    reviewCount: 52,
    colors: [ProductColor(name: 'Black', value: Colors.black), ProductColor(name: 'Beige', value: Color(0xFFD7CCC8))],
    sizes: ['38', '39', '40', '41'],
    category: 'Casual',
    inStock: true,
    description: 'Easy slip-on comfort with minimalist style.',
    materials: 'Canvas and vulcanized sole',
    care: 'Spot clean.',
  ),
  Product(
    id: 'p12',
    brand: 'Nike',
    name: 'Aero Street One',
    images: [
      'https://images.unsplash.com/photo-1604671801908-6f0c6a092c05?w=800&q=80',
      'https://images.unsplash.com/photo-1571945153237-4929e783af4a?w=800&q=80',
    ],
    price: 135,
    oldPrice: 155,
    rating: 4.5,
    reviewCount: 246,
    colors: [ProductColor(name: 'White', value: Colors.white), ProductColor(name: 'Red', value: Colors.red)],
    sizes: ['40', '41', '42', '43', '44'],
    category: 'Sneakers',
    inStock: true,
    description: 'Cushioned urban sneaker with breathable upper.',
    materials: 'Synthetic upper and foam outsole',
    care: 'Clean with dry cloth.',
  ),
];

extension _FirstOrNullX<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
