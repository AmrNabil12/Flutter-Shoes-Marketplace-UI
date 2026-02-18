import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/load_status.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../shared/cubit/orders_cubit.dart';
import '../../shared/models/order.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: BlocBuilder<OrdersCubit, OrdersState>(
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
              message: state.errorMessage ?? 'Failed to load orders',
              onRetry: () => context.read<OrdersCubit>().load(),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    _StatusChip(
                      label: 'Active',
                      isSelected: state.selected == OrderStatus.active,
                      onTap: () => context.read<OrdersCubit>().setTab(OrderStatus.active),
                    ),
                    _StatusChip(
                      label: 'Completed',
                      isSelected: state.selected == OrderStatus.completed,
                      onTap: () => context.read<OrdersCubit>().setTab(OrderStatus.completed),
                    ),
                    _StatusChip(
                      label: 'Cancelled',
                      isSelected: state.selected == OrderStatus.cancelled,
                      onTap: () => context.read<OrdersCubit>().setTab(OrderStatus.cancelled),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.filtered.isEmpty
                    ? EmptyState(
                        title: 'No orders here',
                        subtitle: 'This tab has no orders yet.',
                        ctaText: 'Go shopping',
                        onTap: () => context.go('/home'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        itemCount: state.filtered.length,
                        itemBuilder: (context, i) {
                          final order = state.filtered[i];
                          return Card(
                            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => context.push('/orders/${order.id}'),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(order.id, style: Theme.of(context).textTheme.titleMedium),
                                        ),
                                        Text(AppFormatters.compactDate(order.createdAt)),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text('${order.items.length} item(s) • ${AppFormatters.currency(order.total)}'),
                                    const SizedBox(height: 8),
                                    Text('Status: ${order.status.name}'),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = context.read<OrdersCubit>().state.orders.where((o) => o.id == orderId).cast<Order?>().firstOrNull;
    if (order == null) {
      return AppScaffold(
        appBar: AppBar(),
        body: EmptyState(title: 'Order not found', subtitle: 'Could not find this order.'),
      );
    }
    return AppScaffold(
      appBar: AppBar(title: Text(order.id)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Timeline', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ...order.timeline.map(
            (step) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle_outline_rounded),
              title: Text(step),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Items', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          ...order.items.map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Product: ${item.productId}'),
              subtitle: Text('Size ${item.size} • ${item.color.name} • Qty ${item.qty}'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Address', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(order.address.fullName),
          Text(order.address.summary),
          const SizedBox(height: AppSpacing.md),
          Text('Payment', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(order.paymentMethod),
          Text('Total: ${AppFormatters.currency(order.total)}'),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(label: 'Contact support', onPressed: () {}),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ChoiceChip(
          selected: isSelected,
          onSelected: (_) => onTap(),
          label: Center(child: Text(label)),
        ),
      ),
    );
  }
}

extension _FirstOrNullX<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
