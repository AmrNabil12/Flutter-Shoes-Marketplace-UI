import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/load_status.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../shared/cubit/cart_cubit.dart';
import '../../shared/cubit/wishlist_cubit.dart';
import '../../shared/models/cart_item.dart';
import '../../shared/models/product.dart';
import '../../shared/models/review.dart';
import '../../shared/repositories/mock_product_repository.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> with SingleTickerProviderStateMixin {
  Product? _product;
  List<Review> _reviews = [];
  LoadStatus _status = LoadStatus.initial;
  String? _error;
  final _pageController = PageController();
  int _currentPage = 0;
  String? _selectedSize;
  String? _selectedColor;
  int _qty = 1;
  bool _sizeError = false;
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _load();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _status = LoadStatus.loading);
    try {
      final repo = context.read<MockProductRepository>();
      final product = await repo.getProductById(widget.productId);
      if (product == null) {
        setState(() => _status = LoadStatus.empty);
        return;
      }
      final reviews = await repo.getReviews(widget.productId);
      setState(() {
        _product = product;
        _selectedColor = product.colors.firstOrNull?.name;
        _reviews = reviews;
        _status = LoadStatus.success;
      });
    } catch (e) {
      setState(() {
        _status = LoadStatus.error;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final product = _product;

    if (_status == LoadStatus.loading || _status == LoadStatus.initial) {
      return AppScaffold(
        appBar: AppBar(),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: const [
            LoadingSkeleton(height: 320, radius: 16),
            SizedBox(height: 16),
            LoadingSkeleton(height: 22, width: 220),
            SizedBox(height: 8),
            LoadingSkeleton(height: 18, width: 160),
          ],
        ),
      );
    }

    if (_status == LoadStatus.error) {
      return AppScaffold(
        appBar: AppBar(),
        body: ErrorState(message: _error ?? 'Failed to load product', onRetry: _load),
      );
    }

    if (_status == LoadStatus.empty || product == null) {
      return AppScaffold(
        appBar: AppBar(),
        body: EmptyState(
          title: 'Product not found',
          subtitle: 'This item is no longer available.',
          ctaText: 'Back',
          onTap: () => Navigator.pop(context),
        ),
      );
    }

    final isWished = context.watch<WishlistCubit>().state.productIds.contains(product.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(product.brand),
        actions: [
          IconButton(
            onPressed: () => context.read<WishlistCubit>().toggle(product.id),
            icon: Icon(isWished ? Icons.favorite_rounded : Icons.favorite_border_rounded),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
          child: Row(
            children: [
              IconPillButton(
                icon: isWished ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                isActive: isWished,
                onPressed: () => context.read<WishlistCubit>().toggle(product.id),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: PrimaryButton(
                  label: l10n.t('add_to_cart'),
                  onPressed: product.inStock ? () => _addToCart(product) : null,
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        children: [
          SizedBox(
            height: 360,
            child: PageView.builder(
              controller: _pageController,
              itemCount: product.images.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (context, i) {
                return Hero(
                  tag: 'product-${product.id}',
                  child: InteractiveViewer(
                    maxScale: 2.2,
                    child: ProductImage(
                      imageUrl: product.images[i],
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              product.images.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: _currentPage == i ? 20 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: _currentPage == i
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Row(
                  children: [
                    PriceText(price: product.price, oldPrice: product.oldPrice),
                    const SizedBox(width: AppSpacing.sm),
                    if (product.discountPercent != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text('-${product.discountPercent}%'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    RatingStars(rating: product.rating),
                    const SizedBox(width: 8),
                    Text('${product.rating} (${product.reviewCount} reviews)'),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Text('Select size', style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    TextButton(
                      onPressed: _showSizeGuide,
                      child: const Text('Size guide'),
                    ),
                  ],
                ),
                AnimatedBuilder(
                  animation: _shakeController,
                  builder: (context, child) {
                    final dx = sin(_shakeController.value * pi * 4) * 6;
                    return Transform.translate(offset: Offset(dx, 0), child: child);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizeSelector(
                        sizes: product.sizes,
                        selectedSize: _selectedSize,
                        limitedSizes: product.limitedSizesLeft,
                        onSelect: (size) {
                          setState(() {
                            _selectedSize = size;
                            _sizeError = false;
                          });
                        },
                      ),
                      if (_sizeError)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            l10n.t('size_required'),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Select color', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                ColorSelector(
                  colors: {for (final c in product.colors) c.name: c.value},
                  selected: _selectedColor,
                  onSelect: (name) => setState(() => _selectedColor = name),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Quantity', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                QuantityStepper(value: _qty, onChanged: (v) => setState(() => _qty = v.clamp(1, 8))),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [Icon(Icons.local_shipping_outlined), SizedBox(width: 8), Text('Delivery in 2-4 business days')]),
                      SizedBox(height: 8),
                      Row(children: [Icon(Icons.assignment_return_outlined), SizedBox(width: 8), Text('Free 14-day returns')]),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Description', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(product.description),
                const SizedBox(height: AppSpacing.sm),
                Text('Materials: ${product.materials}'),
                const SizedBox(height: 4),
                Text('Care: ${product.care}'),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Text('Reviews', style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    TextButton(
                      onPressed: _showAllReviews,
                      child: const Text('See all reviews'),
                    ),
                  ],
                ),
                ..._reviews.take(2).map(
                  (review) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(review.userName),
                    subtitle: Text(review.comment),
                    trailing: Text(review.rating.toStringAsFixed(1)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSizeGuide() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const BottomSheetContainer(
        title: 'Size Guide',
        child: SingleChildScrollView(
          child: Column(
            children: [
              ListTile(title: Text('EU 40'), trailing: Text('25.2 cm')),
              ListTile(title: Text('EU 41'), trailing: Text('26 cm')),
              ListTile(title: Text('EU 42'), trailing: Text('26.7 cm')),
              ListTile(title: Text('EU 43'), trailing: Text('27.3 cm')),
              ListTile(title: Text('EU 44'), trailing: Text('28 cm')),
            ],
          ),
        ),
      ),
    );
  }

  void _showAllReviews() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BottomSheetContainer(
        title: 'All Reviews',
        child: ListView(
          children: _reviews
              .map(
                (review) => ListTile(
                  title: Text(review.userName),
                  subtitle: Text(review.comment),
                  trailing: Text(review.rating.toStringAsFixed(1)),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Future<void> _addToCart(Product product) async {
    if (_selectedSize == null) {
      setState(() => _sizeError = true);
      _shakeController.forward(from: 0);
      return;
    }
    final color = product.colors.firstWhere(
      (c) => c.name == _selectedColor,
      orElse: () => product.colors.first,
    );
    await context.read<CartCubit>().add(
          CartItem(productId: product.id, size: _selectedSize!, color: color, qty: _qty),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added to cart')),
    );
  }
}

extension _FirstOrNullX<E> on List<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
