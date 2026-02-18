import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../shared/cubit/cart_cubit.dart';
import '../../shared/cubit/orders_cubit.dart';
import '../../shared/models/address.dart';
import '../../shared/repositories/mock_cart_repository.dart';
import '../../shared/repositories/mock_orders_repository.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _step = 0;
  bool _loading = true;
  bool _placing = false;
  List<Address> _addresses = [];
  Address? _selectedAddress;
  bool _showAddAddress = false;
  String _deliveryType = 'Standard';
  String _paymentMethod = 'Card';

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _streetController = TextEditingController();
  final _buildingController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _streetController.dispose();
    _buildingController.dispose();
    super.dispose();
  }

  Future<void> _loadAddresses() async {
    setState(() => _loading = true);
    final addresses = await context.read<MockCartRepository>().getAddresses();
    if (!mounted) return;
    setState(() {
      _addresses = addresses;
      _selectedAddress = addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cartState = context.watch<CartCubit>().state;
    final subtotal = cartState.subtotal;
    final discount = cartState.discount;
    final shipping = subtotal >= 200 ? 0.0 : (_deliveryType == 'Express' ? 20.0 : 12.0);
    final total = subtotal - discount + shipping;

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.t('checkout'))),
      body: _loading
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: const [
                LoadingSkeleton(height: 20, width: 180),
                SizedBox(height: 12),
                LoadingSkeleton(height: 140, radius: 16),
              ],
            )
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  _CheckoutStepper(step: _step),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: IndexedStack(
                      index: _step,
                      children: [
                        _AddressStep(
                          addresses: _addresses,
                          selectedAddress: _selectedAddress,
                          onSelect: (address) => setState(() => _selectedAddress = address),
                          showAddAddress: _showAddAddress,
                          onToggleAddAddress: () => setState(() => _showAddAddress = !_showAddAddress),
                          nameController: _nameController,
                          phoneController: _phoneController,
                          cityController: _cityController,
                          streetController: _streetController,
                          buildingController: _buildingController,
                          onSaveAddress: _saveAddress,
                        ),
                        _DeliveryStep(
                          selected: _deliveryType,
                          onChanged: (value) => setState(() => _deliveryType = value),
                        ),
                        _PaymentStep(
                          selectedPayment: _paymentMethod,
                          onChanged: (value) => setState(() => _paymentMethod = value),
                          itemsCount: cartState.items.length,
                          subtotal: subtotal,
                          discount: discount,
                          shipping: shipping,
                          total: total,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      if (_step > 0)
                        Expanded(
                          child: AppOutlineButton(
                            label: 'Back',
                            onPressed: () => setState(() => _step -= 1),
                          ),
                        ),
                      if (_step > 0) const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: PrimaryButton(
                          label: _step == 2 ? l10n.t('place_order') : 'Continue',
                          isLoading: _placing,
                          onPressed: () => _onPrimary(total),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _saveAddress() async {
    if (_nameController.text.isEmpty || _cityController.text.isEmpty || _streetController.text.isEmpty) {
      return;
    }
    final address = Address(
      id: 'a${DateTime.now().millisecondsSinceEpoch}',
      label: 'New',
      fullName: _nameController.text,
      phone: _phoneController.text,
      city: _cityController.text,
      street: _streetController.text,
      building: _buildingController.text,
    );
    await context.read<MockCartRepository>().addAddress(address);
    if (!mounted) return;
    await _loadAddresses();
    setState(() {
      _showAddAddress = false;
      _selectedAddress = address;
    });
  }

  Future<void> _onPrimary(double total) async {
    if (_step < 2) {
      setState(() => _step += 1);
      return;
    }
    final cartCubit = context.read<CartCubit>();
    if (cartCubit.state.items.isEmpty || _selectedAddress == null) return;
    setState(() => _placing = true);
    await context.read<MockOrdersRepository>().placeOrder(
          items: cartCubit.state.items,
          address: _selectedAddress!,
          total: total,
          paymentMethod: _paymentMethod,
        );
    await cartCubit.clear();
    await context.read<OrdersCubit>().load();
    if (!mounted) return;
    setState(() => _placing = false);
    context.go('/checkout/success');
  }
}

class CheckoutSuccessScreen extends StatelessWidget {
  const CheckoutSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                builder: (context, value, _) => Transform.scale(
                  scale: value,
                  child: const CircleAvatar(
                    radius: 48,
                    backgroundColor: Color(0xFF4CAF50),
                    child: Icon(Icons.check_rounded, color: Colors.white, size: 52),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Order placed successfully!', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Your order is confirmed and will be prepared shortly.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(label: 'Track order', onPressed: () => context.go('/orders')),
              const SizedBox(height: AppSpacing.xs),
              AppOutlineButton(label: 'Back to Home', onPressed: () => context.go('/home')),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckoutStepper extends StatelessWidget {
  const _CheckoutStepper({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    const labels = ['Address', 'Delivery', 'Payment'];
    return Row(
      children: List.generate(labels.length, (i) {
        final active = i <= step;
        return Expanded(
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: active
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outlineVariant,
                child: Text('${i + 1}', style: const TextStyle(fontSize: 12, color: Colors.white)),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  labels[i],
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _AddressStep extends StatelessWidget {
  const _AddressStep({
    required this.addresses,
    required this.selectedAddress,
    required this.onSelect,
    required this.showAddAddress,
    required this.onToggleAddAddress,
    required this.nameController,
    required this.phoneController,
    required this.cityController,
    required this.streetController,
    required this.buildingController,
    required this.onSaveAddress,
  });

  final List<Address> addresses;
  final Address? selectedAddress;
  final ValueChanged<Address> onSelect;
  final bool showAddAddress;
  final VoidCallback onToggleAddAddress;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController cityController;
  final TextEditingController streetController;
  final TextEditingController buildingController;
  final VoidCallback onSaveAddress;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ...addresses.map(
          (address) => RadioListTile<Address>(
            value: address,
            groupValue: selectedAddress,
            onChanged: (value) {
              if (value != null) onSelect(value);
            },
            title: Text(address.label),
            subtitle: Text('${address.fullName}\n${address.summary}'),
            isThreeLine: true,
          ),
        ),
        TextButton.icon(
          onPressed: onToggleAddAddress,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add new address'),
        ),
        if (showAddAddress) ...[
          AppTextField(hint: 'Full name', controller: nameController),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(hint: 'Phone', controller: phoneController),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(hint: 'City', controller: cityController),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(hint: 'Street', controller: streetController),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(hint: 'Building', controller: buildingController),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: SecondaryButton(label: 'Save address', onPressed: onSaveAddress),
          ),
        ],
      ],
    );
  }
}

class _DeliveryStep extends StatelessWidget {
  const _DeliveryStep({required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        RadioListTile<String>(
          value: 'Standard',
          groupValue: selected,
          onChanged: (v) => onChanged(v ?? 'Standard'),
          title: const Text('Standard delivery'),
          subtitle: const Text('2-4 business days • 12 USD'),
        ),
        RadioListTile<String>(
          value: 'Express',
          groupValue: selected,
          onChanged: (v) => onChanged(v ?? 'Express'),
          title: const Text('Express delivery'),
          subtitle: const Text('Next day • 20 USD'),
        ),
      ],
    );
  }
}

class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    required this.selectedPayment,
    required this.onChanged,
    required this.itemsCount,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.total,
  });

  final String selectedPayment;
  final ValueChanged<String> onChanged;
  final int itemsCount;
  final double subtotal;
  final double discount;
  final double shipping;
  final double total;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        RadioListTile<String>(
          value: 'Card',
          groupValue: selectedPayment,
          onChanged: (v) => onChanged(v ?? 'Card'),
          title: const Text('Card'),
        ),
        RadioListTile<String>(
          value: 'Cash on Delivery',
          groupValue: selectedPayment,
          onChanged: (v) => onChanged(v ?? 'Cash on Delivery'),
          title: const Text('Cash on Delivery'),
        ),
        RadioListTile<String>(
          value: 'Wallet',
          groupValue: selectedPayment,
          onChanged: (v) => onChanged(v ?? 'Wallet'),
          title: const Text('Wallet'),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                _Line(label: 'Items', value: '$itemsCount'),
                _Line(label: 'Subtotal', value: AppFormatters.currency(subtotal)),
                _Line(label: 'Discount', value: '-${AppFormatters.currency(discount)}'),
                _Line(label: 'Shipping', value: shipping == 0 ? 'Free' : AppFormatters.currency(shipping)),
                const Divider(height: 20),
                _Line(label: 'Total', value: AppFormatters.currency(total), bold: true),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'By placing order, you agree to return and privacy policies.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold ? Theme.of(context).textTheme.titleMedium : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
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
