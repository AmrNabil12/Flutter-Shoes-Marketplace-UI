import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../shared/cubit/app_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      appBar: AppBar(title: Text(l10n.t('settings'))),
      body: BlocBuilder<AppCubit, AppState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(l10n.t('language')),
                  subtitle: Text(state.locale.languageCode == 'en' ? l10n.t('english') : l10n.t('arabic')),
                  trailing: Switch.adaptive(
                    value: state.locale.languageCode == 'ar',
                    onChanged: (_) => context.read<AppCubit>().toggleLanguage(),
                  ),
                ),
              ),
              Card(
                child: SwitchListTile.adaptive(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(l10n.t('dark_mode')),
                  value: state.themeMode == ThemeMode.dark,
                  onChanged: (_) => context.read<AppCubit>().toggleTheme(),
                ),
              ),
              Card(
                child: SwitchListTile.adaptive(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: Text(l10n.t('notifications')),
                  value: state.notificationsEnabled,
                  onChanged: context.read<AppCubit>().setNotifications,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About'),
                  subtitle: const Text('Shoes Marketplace UI Demo • Frontend only'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
