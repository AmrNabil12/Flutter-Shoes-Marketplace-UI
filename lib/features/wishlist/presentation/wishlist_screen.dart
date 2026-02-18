import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/load_status.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../shared/cubit/wishlist_cubit.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      appBar: AppBar(title: Text(l10n.t('wishlist'))),
      body: BlocBuilder<WishlistCubit, WishlistState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading || state.status == LoadStatus.initial) {
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: const [
                LoadingSkeleton(height: 110, radius: 16),
                SizedBox(height: 10),
                LoadingSkeleton(height: 110, radius: 16),
              ],
            );
          }
          if (state.status == LoadStatus.error) {
            return ErrorState(
              message: state.errorMessage ?? 'Could not load wishlist',
              onRetry: () => context.read<WishlistCubit>().load(),
            );
          }
          if (state.products.isEmpty) {
            return EmptyState(
              title: 'Your wishlist is empty',
              subtitle: 'Save products you love and buy them later.',
              ctaText: l10n.t('browse_products'),
              onTap: () => context.go('/home'),
              icon: Icons.favorite_border_rounded,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: state.products.length,
            itemBuilder: (context, i) {
              final product = state.products[i];
              return Dismissible(
                key: ValueKey('${product.id}-$i'),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                ),
                onDismissed: (_) => context.read<WishlistCubit>().toggle(product.id),
                child: ProductRowTile(
                  product: product,
                  onTap: () => context.push('/product/${product.id}'),
                  trailing: IconButton(
                    onPressed: () => context.read<WishlistCubit>().toggle(product.id),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
