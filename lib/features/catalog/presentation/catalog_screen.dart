import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/load_status.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../shared/cubit/catalog_cubit.dart';
import '../../shared/cubit/wishlist_cubit.dart';
import '../../shared/models/catalog_filter.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.category});

  final String category;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogCubit>().loadInitial(category: widget.category);
    });
    _scrollController.addListener(() {
      if (_scrollController.position.pixels > _scrollController.position.maxScrollExtent - 250) {
        context.read<CatalogCubit>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text('${widget.category} Catalog')),
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading || state.status == LoadStatus.initial) {
            return GridView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: 6,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: .66,
              ),
              itemBuilder: (_, __) => const LoadingSkeleton(height: 220, radius: 16),
            );
          }
          if (state.status == LoadStatus.error) {
            return ErrorState(
              message: state.errorMessage ?? 'Could not load products',
              onRetry: () => context.read<CatalogCubit>().loadInitial(category: widget.category),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<CatalogCubit>().refresh(),
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.all(AppSpacing.md),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(colors: [Color(0xFF111111), Color(0xFF424242)]),
                    ),
                    child: Text(
                      '${widget.category} Essentials\nCurated for your style',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
                SliverAppBar(
                  pinned: true,
                  automaticallyImplyLeading: false,
                  toolbarHeight: 72,
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
                  titleSpacing: AppSpacing.md,
                  title: Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: 'Sort',
                          onPressed: () => _showSortSheet(context, state.sortOption),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: SecondaryButton(
                          label: 'Filter',
                          onPressed: () => _showFilterSheet(context, state),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconPillButton(
                        icon: state.isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded,
                        onPressed: () => context.read<CatalogCubit>().toggleView(),
                      ),
                    ],
                  ),
                ),
                if (state.products.isEmpty)
                  SliverFillRemaining(
                    child: EmptyState(
                      title: 'No products found',
                      subtitle: 'Try adjusting filters and sort.',
                      ctaText: 'Reset',
                      onTap: () => context.read<CatalogCubit>().setFilter(CatalogFilter.defaults()),
                    ),
                  )
                else
                  state.isGrid
                      ? SliverPadding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          sliver: SliverGrid(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final product = state.products[index];
                                return BlocBuilder<WishlistCubit, WishlistState>(
                                  builder: (context, wishState) {
                                    return ProductCard(
                                      product: product,
                                      isWished: wishState.productIds.contains(product.id),
                                      onTap: () => context.push('/product/${product.id}'),
                                      onWishlistTap: () => context.read<WishlistCubit>().toggle(product.id),
                                    );
                                  },
                                );
                              },
                              childCount: state.products.length,
                            ),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: .62,
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          sliver: SliverList.separated(
                            itemBuilder: (context, index) {
                              final product = state.products[index];
                              return ProductRowTile(
                                product: product,
                                onTap: () => context.push('/product/${product.id}'),
                              );
                            },
                            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
                            itemCount: state.products.length,
                          ),
                        ),
                SliverToBoxAdapter(
                  child: state.status == LoadStatus.loadingMore
                      ? const Padding(
                          padding: EdgeInsets.all(AppSpacing.md),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : const SizedBox(height: 32),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSortSheet(BuildContext context, SortOption selected) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final options = <SortOption, String>{
          SortOption.popular: 'Popular',
          SortOption.newest: 'New',
          SortOption.priceLowHigh: 'Price low/high',
          SortOption.priceHighLow: 'Price high/low',
          SortOption.rating: 'Rating',
        };
        return BottomSheetContainer(
          title: 'Sort by',
          child: ListView(
            shrinkWrap: true,
            children: options.entries
                .map(
                  (entry) => RadioListTile<SortOption>(
                    value: entry.key,
                    groupValue: selected,
                    onChanged: (value) {
                      if (value != null) {
                        context.read<CatalogCubit>().setSort(value);
                        Navigator.pop(context);
                      }
                    },
                    title: Text(entry.value),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  void _showFilterSheet(BuildContext context, CatalogState state) {
    final filter = state.filter ?? CatalogFilter.defaults();
    var temp = filter;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return BottomSheetContainer(
              title: 'Filters',
              trailing: TextButton(
                onPressed: () => setSheetState(() => temp = CatalogFilter.defaults()),
                child: const Text('Reset'),
              ),
              child: ListView(
                children: [
                  Text('Price range', style: Theme.of(context).textTheme.titleMedium),
                  RangeSlider(
                    min: 50,
                    max: 500,
                    values: temp.priceRange,
                    labels: RangeLabels(temp.priceRange.start.toStringAsFixed(0), temp.priceRange.end.toStringAsFixed(0)),
                    onChanged: (v) => setSheetState(() => temp = temp.copyWith(priceRange: v)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Sizes (${temp.sizeUnit})', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: ['EU', 'UK', 'US']
                        .map(
                          (unit) => ChoiceChip(
                            label: Text(unit),
                            selected: temp.sizeUnit == unit,
                            onSelected: (_) => setSheetState(() => temp = temp.copyWith(sizeUnit: unit)),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  FilterChipGroup(
                    options: const ['38', '39', '40', '41', '42', '43', '44', '45'],
                    selected: temp.sizes,
                    onToggle: (size) {
                      final selected = Set<String>.from(temp.sizes);
                      selected.contains(size) ? selected.remove(size) : selected.add(size);
                      setSheetState(() => temp = temp.copyWith(sizes: selected));
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Colors', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  FilterChipGroup(
                    options: const ['Black', 'White', 'Blue', 'Red', 'Brown', 'Grey', 'Orange'],
                    selected: temp.colorNames,
                    onToggle: (c) {
                      final selected = Set<String>.from(temp.colorNames);
                      selected.contains(c) ? selected.remove(c) : selected.add(c);
                      setSheetState(() => temp = temp.copyWith(colorNames: selected));
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Brands', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  FilterChipGroup(
                    options: const ['Nike', 'Adidas', 'Puma', 'New Balance', 'Asics', 'Reebok'],
                    selected: temp.brands,
                    onToggle: (brand) {
                      final selected = Set<String>.from(temp.brands);
                      selected.contains(brand) ? selected.remove(brand) : selected.add(brand);
                      setSheetState(() => temp = temp.copyWith(brands: selected));
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Minimum rating (${temp.minRating.toStringAsFixed(1)})', style: Theme.of(context).textTheme.titleMedium),
                  Slider(
                    value: temp.minRating,
                    min: 0,
                    max: 5,
                    divisions: 10,
                    onChanged: (v) => setSheetState(() => temp = temp.copyWith(minRating: v)),
                  ),
                  SwitchListTile.adaptive(
                    value: temp.inStockOnly,
                    title: const Text('In stock only'),
                    onChanged: (v) => setSheetState(() => temp = temp.copyWith(inStockOnly: v)),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'Apply filters',
                    onPressed: () {
                      context.read<CatalogCubit>().setFilter(temp);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
