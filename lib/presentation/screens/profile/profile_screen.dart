import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/app/theme_cubit.dart';
import '../../widgets/app_shell.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppShell(
      title: 'Profile',
      currentIndex: 3,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              'AB',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onPrimary,
                fontSize: 24,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Alex Bennett', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'alex.bennett@email.com',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: () {},
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit profile'),
          ),
          const SizedBox(height: 32),
          _buildTile(icon: Icons.history, title: 'Order history', onTap: () {}),
          _buildTile(
            icon: Icons.favorite_outline,
            title: 'Saved items',
            onTap: () => context.push('/favorites'),
          ),
          _buildTile(
            icon: Icons.settings_outlined,
            title: 'Account settings',
            onTap: () {},
          ),
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            child: BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, mode) {
                final isDark = mode == ThemeMode.dark;
                return SwitchListTile(
                  value: isDark,
                  onChanged: (_) => context.read<ThemeCubit>().toggle(),
                  secondary: const Icon(Icons.brightness_6_outlined),
                  title: const Text('Dark mode'),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
