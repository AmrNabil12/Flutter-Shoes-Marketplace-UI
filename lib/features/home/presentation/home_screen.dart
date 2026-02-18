import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/load_status.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../../features/shared/cubit/home_cubit.dart';
import '../../../features/shared/cubit/wishlist_cubit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _bannerController = PageController(viewportFraction: .92);
  final _categoryController = ScrollController();
  late Timer _timer;
  int _banner = 0;

  void _scrollCategoriesBy(double delta) {
    if (!_categoryController.hasClients) return;
    final target = (_categoryController.offset + delta)
        .clamp(0.0, _categoryController.position.maxScrollExtent);
    _categoryController.animateTo(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_bannerController.hasClients) return;
      _banner = (_banner + 1) % 3;
      _bannerController.animateToPage(_banner, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _bannerController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categories = const ['Running', 'Casual', 'Sneakers', 'Boots', 'Sandals', 'Sale'];
    final brands = const ['Nike', 'Adidas', 'Puma', 'Asics', 'NB', 'Reebok'];
    return AppScaffold(
      body: RefreshIndicator(
        onRefresh: () => context.read<HomeCubit>().load(),
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state.status == LoadStatus.loading || state.status == LoadStatus.initial) {
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: const [
                  LoadingSkeleton(height: 52, radius: 16),
                  SizedBox(height: 16),
                  LoadingSkeleton(height: 180, radius: 16),
                  SizedBox(height: 16),
                  LoadingSkeleton(height: 120, radius: 16),
                ],
              );
            }
            if (state.status == LoadStatus.error) {
              return ErrorState(message: state.errorMessage ?? 'Failed to load', onRetry: () => context.read<HomeCubit>().load());
            }
            if (state.status == LoadStatus.empty) {
              return EmptyState(
                title: 'Storefront is empty',
                subtitle: 'Try again later for fresh drops.',
                ctaText: l10n.t('retry'),
                onTap: () => context.read<HomeCubit>().load(),
              );
            }
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 18),
                            SizedBox(width: 6),
                            Text('Deliver to Cairo, EG'),
                            Spacer(),
                            Icon(Icons.keyboard_arrow_down_rounded),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const IconPillButton(icon: Icons.notifications_none_rounded),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SearchField(readOnly: true, onTap: () => context.go('/search')),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 170,
                  child: PageView.builder(
                    controller: _bannerController,
                    itemCount: 3,
                    itemBuilder: (context, i) {
                      final colors = [const Color(0xFF0D47A1), const Color(0xFF212121), const Color(0xFF6A1B9A)];
                      return Container(
                        margin: const EdgeInsets.only(right: AppSpacing.sm),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(colors: [colors[i], colors[i].withValues(alpha: .7)]),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('New Collection', style: TextStyle(color: Colors.white70)),
                            SizedBox(height: 4),
                            Text(
                              'Urban Motion 2026',
                              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    SizedBox(
                      width: 26,
                      height: 26,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 16,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _scrollCategoriesBy(-140),
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: SizedBox(
                        height: 34,
                        child: ListView.separated(
                          controller: _categoryController,
                          primary: false,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                          padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                          itemCount: categories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
                          itemBuilder: (context, i) {
                            final category = categories[i];
                            final scheme = Theme.of(context).colorScheme;
                            return SizedBox(
                              width: 106,
                              height: 34,
                              child: Material(
                                color: scheme.surface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(color: scheme.outlineVariant),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => context.push('/catalog/$category'),
                                  child: Center(
                                    child: Text(
                                      category,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    SizedBox(
                      width: 26,
                      height: 26,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 16,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _scrollCategoriesBy(140),
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _SectionHeader(title: l10n.t('featured'), onViewAll: () => context.push('/catalog/All')),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 290,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.featured.length,
                    separatorBuilder: (_, index) => const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, i) {
                      final product = state.featured[i];
                      return SizedBox(
                        width: 210,
                        child: BlocBuilder<WishlistCubit, WishlistState>(
                          builder: (context, wishState) {
                            return ProductCard(
                              product: product,
                              isWished: wishState.productIds.contains(product.id),
                              onWishlistTap: () => context.read<WishlistCubit>().toggle(product.id),
                              onTap: () => context.push('/product/${product.id}'),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SectionHeader(title: l10n.t('new_arrivals')),
                const SizedBox(height: AppSpacing.sm),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.newArrivals.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: .63,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, i) {
                    final product = state.newArrivals[i];
                    return BlocBuilder<WishlistCubit, WishlistState>(
                      builder: (context, wishState) {
                        return ProductCard(
                          product: product,
                          isWished: wishState.productIds.contains(product.id),
                          enableHero: false,
                          onWishlistTap: () => context.read<WishlistCubit>().toggle(product.id),
                          onTap: () => context.push('/product/${product.id}'),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                _SectionHeader(title: l10n.t('top_brands')),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: brands
                      .map(
                        (brand) => Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                            ),
                            child: Text(brand, textAlign: TextAlign.center),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_offer_outlined),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.t('sale'), style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text('Ends in 12:19:45', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      SecondaryButton(label: 'Shop now', onPressed: () => context.push('/catalog/Sale')),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onViewAll});

  final String title;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        if (onViewAll != null)
          TextButton(onPressed: onViewAll, child: const Text('View all')),
      ],
    );
  }
}
