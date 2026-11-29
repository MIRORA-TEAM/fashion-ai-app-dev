import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/mirora_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../../catalogue/providers/catalogue_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        backgroundColor: AppColors.beige,
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.textDark),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pagePaddingH,
          vertical: 8,
        ),
        child: Column(
          children: [
            // ── Top User Profile Card ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE9DEC9),
                borderRadius: BorderRadius.circular(AppDimensions.cardRadius + 2),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.gold, width: 1.5),
                      image: const DecorationImage(
                        image: NetworkImage(
                          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&q=80',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Your Name',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? 'you@example.com',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMedium,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.school_outlined, size: 12, color: AppColors.gold),
                              SizedBox(width: 4),
                              Text(
                                'Student',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.gold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_note_rounded, color: AppColors.gold, size: 26),
                    onPressed: () => context.push('/profile/edit'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Stats Row (Orders · Favorites · Reviews · Saved Carts) ─────
            Row(
              children: [
                _StatTile(
                  count: '${user?.ordersCount ?? 5}',
                  label: 'My Orders',
                  icon: Icons.receipt_long_outlined,
                  onTap: () => context.push('/orders'),
                ),
                const SizedBox(width: 8),
                _StatTile(
                  count: '${favorites.length}',
                  label: 'Favorites',
                  icon: Icons.favorite_border_rounded,
                  onTap: () => context.push('/profile/favorites'),
                ),
                const SizedBox(width: 8),
                _StatTile(
                  count: '3',
                  label: 'Reviews',
                  icon: Icons.star_border_rounded,
                  onTap: () => context.push('/reviews/p1'),
                ),
                const SizedBox(width: 8),
                _StatTile(
                  count: '${user?.savedCartsCount ?? 2}',
                  label: 'Saved Carts',
                  icon: Icons.shopping_bag_outlined,
                  onTap: () => context.go('/cart'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Menu List Items ────────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  _ProfileMenuItem(
                    icon: Icons.person_outline_rounded,
                    title: 'Edit Profile',
                    subtitle: 'Update your personal information',
                    onTap: () => context.push('/profile/edit'),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _ProfileMenuItem(
                    icon: Icons.checkroom_outlined,
                    title: 'Saved try -ons',
                    subtitle: 'View your saved virtual try -ons',
                    onTap: () => context.push('/saved-try-ons'),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _ProfileMenuItem(
                    icon: Icons.auto_awesome_mosaic_outlined,
                    title: 'AI Recommendations',
                    subtitle: 'Smart matching outfit combos',
                    trailingText: 'AI Studio',
                    onTap: () => context.push('/matching-outfits'),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _ProfileMenuItem(
                    icon: Icons.favorite_border_rounded,
                    title: 'Favorites',
                    subtitle: 'Your liked items',
                    onTap: () => context.push('/profile/favorites'),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _ProfileMenuItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'My orders',
                    subtitle: 'Track and manage your orders',
                    onTap: () => context.push('/orders'),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _ProfileMenuItem(
                    icon: Icons.language_rounded,
                    title: 'Language',
                    subtitle: 'Change your preferred language',
                    trailingText: user?.preferredLanguage ?? 'English',
                    onTap: () => context.push('/settings/language'),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _ProfileMenuItem(
                    icon: Icons.location_on_outlined,
                    title: 'Delivery Addresses',
                    subtitle: 'Manage and add delivery addresses',
                    onTap: () => context.push('/add-address'),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _ProfileMenuItem(
                    icon: Icons.storefront_outlined,
                    title: 'Seller Portal',
                    subtitle: 'Manage products, stock & inventory',
                    trailingText: 'Shop Owner',
                    onTap: () => context.push('/seller/dashboard'),
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.divider),
                  _ProfileMenuItem(
                    icon: Icons.headset_mic_outlined,
                    title: 'Help and Support',
                    subtitle: 'Get help, contact us, FAQs',
                    onTap: () => context.push('/help-support'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Log Out Button ─────────────────────────────────────────────
            MiroraButton(
              label: 'Log Out',
              onPressed: () {
                ref.read(authStateProvider.notifier).logout();
                context.go('/login');
              },
            ),
            const SizedBox(height: 90),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.count,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String count;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFEFE6D5),
            borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: AppColors.gold),
              const SizedBox(height: 4),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMedium,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.beige.withValues(alpha: 0.5),
        ),
        child: Icon(icon, color: AppColors.gold, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.textMedium,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                trailingText!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.gold,
                ),
              ),
            ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMedium),
        ],
      ),
    );
  }
}
