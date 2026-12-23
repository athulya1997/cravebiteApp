import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/theme_provider.dart';
import '../../repositories/seed_data.dart';

/// User profile & settings hub including Dark Mode, Rewards, Admin Dashboard, and Legal.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final user = auth.user ?? SeedData.demoUser;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final notificationsOn = ref.watch(notificationsEnabledProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // User Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'C',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 19,
                        ),
                      ),
                      Text(
                        user.email,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${user.rewardPoints} Reward Points',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.editProfile),
                  icon: const Icon(Icons.edit_rounded, color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Admin Panel Card
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x22FF6B00),
                    child: Icon(Icons.admin_panel_settings_rounded,
                        color: AppColors.primaryOrange),
                  ),
                  title: const Text('Admin Dashboard',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text(
                      'Manage restaurants, menu, orders, riders & analytics'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.adminDashboard),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Edit Personal Information',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.editProfile),
                ),
                const Divider(height: 1),
                _MenuTile(
                  icon: Icons.location_on_outlined,
                  title: 'Manage Addresses',
                  subtitle: '${user.addresses.length} saved address(es)',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.manageAddresses),
                ),
                const Divider(height: 1),
                _MenuTile(
                  icon: Icons.credit_card_outlined,
                  title: 'Payment Methods',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.paymentMethods),
                ),
                const Divider(height: 1),
                _MenuTile(
                  icon: Icons.favorite_border_rounded,
                  title: 'Favorites',
                  onTap: () =>
                      ref.read(bottomNavIndexProvider.notifier).state = 2,
                ),
                const Divider(height: 1),
                _MenuTile(
                  icon: Icons.card_giftcard_rounded,
                  title: 'Refer & Earn Rewards',
                  subtitle: 'Code: ${user.referralCode}',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.referralRewards),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Dark Mode'),
                  value: isDark,
                  activeColor: AppColors.primaryOrange,
                  onChanged: (_) =>
                      ref.read(themeModeProvider.notifier).toggleTheme(),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Push Notifications'),
                  value: notificationsOn,
                  activeColor: AppColors.primaryOrange,
                  onChanged: (v) => ref
                      .read(notificationsEnabledProvider.notifier)
                      .state = v,
                ),
                const Divider(height: 1),
                _MenuTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notification Center',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.notifications),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & Support',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.helpSupport),
                ),
                const Divider(height: 1),
                _MenuTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.legal,
                    arguments: 'privacy',
                  ),
                ),
                const Divider(height: 1),
                _MenuTile(
                  icon: Icons.description_outlined,
                  title: 'Terms & Conditions',
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.legal,
                    arguments: 'terms',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (_) => false,
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
