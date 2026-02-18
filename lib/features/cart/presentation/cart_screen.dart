import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/load_status.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../shared/cubit/cart_cubit.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      appBar: AppBar(title: Text(l10n.t('cart'))),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading || state.status == LoadStatus.initial) {
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: const [
                LoadingSkeleton(height: 120, radius: 16),
                SizedBox(height: 10),
                LoadingSkeleton(height: 120, radius: 16),
              ],
            );
          }

          if (state.status == LoadStatus.error) {
            return ErrorState(
              message: state.errorMessage ?? 'Failed to load cart',
              onRetry: () => context.read<CartCubit>().load(),
            );
          }

          if (state.items.isEmpty) {
            return EmptyState(
              title: 'Your cart is empty',
              subtitle: 'Add a pair to start your checkout.',
              ctaText: l10n.t('browse_products'),
              onTap: () => context.go('/home'),
              icon: Icons.shopping_bag_outlined,
            );
          }

          final shipping = state.subtotal >= 200 ? 0.0 : 12.0;
          final total = state.subtotal - state.discount + shipping;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  state.subtotal >= 200
                      ? 'You unlocked free shipping!'
                      : 'Free shipping over ${AppFormatters.currency(200)}',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ...state.items.map((item) {
                final product = state.productsMap[item.productId];
                if (product == null) return const SizedBox.shrink();
                return ProductRowTile(
                  product: product,
                  trailing: Column(
                    children: [
                      IconButton(
                        onPressed: () => context.read<CartCubit>().remove(item),
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                      QuantityStepper(
                        value: item.qty,
                        onChanged: (v) => context.read<CartCubit>().updateQty(item, v),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.md),
              AppTextField(hint: 'Promo code'),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      _SummaryRow(label: 'Subtotal', value: AppFormatters.currency(state.subtotal)),
                      _SummaryRow(label: 'Discount', value: '-${AppFormatters.currency(state.discount)}'),
                      _SummaryRow(label: 'Shipping', value: shipping == 0 ? 'Free' : AppFormatters.currency(shipping)),
                      const Divider(height: AppSpacing.lg),
                      _SummaryRow(
                        label: 'Total',
                        value: AppFormatters.currency(total),
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: l10n.t('checkout'),
                onPressed: () => context.push('/checkout'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.isBold = false});

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(value, style: style),
        ],
      ),
    );
  }
}
