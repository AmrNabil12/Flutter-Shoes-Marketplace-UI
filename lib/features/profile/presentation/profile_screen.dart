import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/core_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      appBar: AppBar(title: Text(l10n.t('profile'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  const CircleAvatar(radius: 30, child: Icon(Icons.person_rounded, size: 30)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Amr Salah', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text('amr@example.com', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _Tile(title: 'My Orders', icon: Icons.inventory_2_outlined, onTap: () => context.push('/orders')),
          _Tile(title: 'Addresses', icon: Icons.location_on_outlined, onTap: () {}),
          _Tile(title: 'Payments', icon: Icons.credit_card_outlined, onTap: () {}),
          _Tile(title: l10n.t('settings'), icon: Icons.settings_outlined, onTap: () => context.push('/settings')),
          _Tile(title: 'Help & About', icon: Icons.help_outline_rounded, onTap: () {}),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.title, required this.icon, required this.onTap});

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
