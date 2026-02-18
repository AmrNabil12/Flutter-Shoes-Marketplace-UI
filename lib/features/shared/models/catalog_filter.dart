import 'package:flutter/material.dart';

enum SortOption { popular, newest, priceLowHigh, priceHighLow, rating }

class CatalogFilter {
  const CatalogFilter({
    required this.priceRange,
    this.sizeUnit = 'EU',
    this.sizes = const <String>{},
    this.colorNames = const <String>{},
    this.brands = const <String>{},
    this.minRating = 0,
    this.inStockOnly = false,
  });

  final RangeValues priceRange;
  final String sizeUnit;
  final Set<String> sizes;
  final Set<String> colorNames;
  final Set<String> brands;
  final double minRating;
  final bool inStockOnly;

  CatalogFilter copyWith({
    RangeValues? priceRange,
    String? sizeUnit,
    Set<String>? sizes,
    Set<String>? colorNames,
    Set<String>? brands,
    double? minRating,
    bool? inStockOnly,
  }) {
    return CatalogFilter(
      priceRange: priceRange ?? this.priceRange,
      sizeUnit: sizeUnit ?? this.sizeUnit,
      sizes: sizes ?? this.sizes,
      colorNames: colorNames ?? this.colorNames,
      brands: brands ?? this.brands,
      minRating: minRating ?? this.minRating,
      inStockOnly: inStockOnly ?? this.inStockOnly,
    );
  }

  static CatalogFilter defaults() {
    return const CatalogFilter(priceRange: RangeValues(50, 500));
  }
}
