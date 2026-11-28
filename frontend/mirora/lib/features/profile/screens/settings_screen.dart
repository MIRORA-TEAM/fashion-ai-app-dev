import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../auth/providers/auth_provider.dart';

// ── Providers ─────────────────────────────────────────────────────────────────
final _pushNotifProvider = StateProvider<bool>((ref) => true);
final _emailNotifProvider = StateProvider<bool>((ref) => true);
final _smsNotifProvider = StateProvider<bool>((ref) => false);
final _orderUpdatesProvider = StateProvider<bool>((ref) => true);
final _promoAlertsProvider = StateProvider<bool>((ref) => true);
final _darkModeProvider = StateProvider<bool>((ref) => false);
final _biometricProvider = StateProvider<bool>((ref) => false);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pushNotif = ref.watch(_pushNotifProvider);
    final emailNotif = ref.watch(_emailNotifProvider);
    final smsNotif = ref.watch(_smsNotifProvider);
    final orderUpdates = ref.watch(_orderUpdatesProvider);
    final promoAlerts = ref.watch(_promoAlertsProvider);
    final darkMode = ref.watch(_darkModeProvider);
    final biometric = ref.watch(_biometricProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        backgroundColor: AppColors.beige,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textDark, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pagePaddingH,
          vertical: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Notifications Section ──────────────────────────────────────
            _SectionHeader(title: 'Notifications'),
            _SettingsCard(
              children: [
                _ToggleTile(
                  icon: Icons.notifications_outlined,
                  title: 'Push Notifications',
                  subtitle: 'Alerts on your device',
                  value: pushNotif,
                  onChanged: (v) =>
                      ref.read(_pushNotifProvider.notifier).state = v,
                ),
                const _Divider(),
                _ToggleTile(
                  icon: Icons.email_outlined,
                  title: 'Email Notifications',
                  subtitle: 'Updates sent to your email',
                  value: emailNotif,
                  onChanged: (v) =>
                      ref.read(_emailNotifProvider.notifier).state = v,
                ),
                const _Divider(),
                _ToggleTile(
                  icon: Icons.sms_outlined,
                  title: 'SMS Notifications',
                  subtitle: 'Text message alerts',
                  value: smsNotif,
                  onChanged: (v) =>
                      ref.read(_smsNotifProvider.notifier).state = v,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Alert Types ────────────────────────────────────────────────
            _SectionHeader(title: 'Alert Types'),
            _SettingsCard(
              children: [
                _ToggleTile(
                  icon: Icons.inventory_2_outlined,
                  title: 'Order Updates',
                  subtitle: 'Shipped, delivered, etc.',
                  value: orderUpdates,
                  onChanged: (v) =>
                      ref.read(_orderUpdatesProvider.notifier).state = v,
                ),
                const _Divider(),
                _ToggleTile(
                  icon: Icons.local_offer_outlined,
                  title: 'Promotions & Offers',
                  subtitle: 'Deals, discounts, flash sales',
                  value: promoAlerts,
                  onChanged: (v) =>
                      ref.read(_promoAlertsProvider.notifier).state = v,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Appearance ─────────────────────────────────────────────────
            _SectionHeader(title: 'Appearance'),
            _SettingsCard(
              children: [
                _ToggleTile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark Mode',
                  subtitle: 'Switch to dark theme',
                  value: darkMode,
                  onChanged: (v) =>
                      ref.read(_darkModeProvider.notifier).state = v,
                ),
                const _Divider(),
                _NavTile(
                  icon: Icons.language_rounded,
                  title: 'Language & Region',
                  trailing: 'English',
                  onTap: () => context.push('/settings/language'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Security ───────────────────────────────────────────────────
            _SectionHeader(title: 'Security'),
            _SettingsCard(
              children: [
                _ToggleTile(
                  icon: Icons.fingerprint_rounded,
                  title: 'Biometric Login',
                  subtitle: 'Use fingerprint or Face ID',
                  value: biometric,
                  onChanged: (v) =>
                      ref.read(_biometricProvider.notifier).state = v,
                ),
                const _Divider(),
                _NavTile(
                  icon: Icons.lock_outline_rounded,
                  title: 'Change Password',
                  onTap: () => context.push('/forgot-password'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Account ────────────────────────────────────────────────────
            _SectionHeader(title: 'Account'),
            _SettingsCard(
              children: [
                _NavTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Edit Profile',
                  onTap: () => context.push('/profile/edit'),
                ),
                const _Divider(),
                _NavTile(
                  icon: Icons.location_on_outlined,
                  title: 'Delivery Addresses',
                  onTap: () => context.push('/add-address'),
                ),
                const _Divider(),
                _NavTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () {},
                ),
                const _Divider(),
                _NavTile(
                  icon: Icons.description_outlined,
                  title: 'Terms of Service',
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── App Info ───────────────────────────────────────────────────
            _SectionHeader(title: 'App'),
            _SettingsCard(
              children: [
                _NavTile(
                  icon: Icons.info_outline_rounded,
                  title: 'About MIRORA',
                  trailing: 'v1.0.0',
                  onTap: () => _showAboutDialog(context),
                ),
                const _Divider(),
                _NavTile(
                  icon: Icons.star_outline_rounded,
                  title: 'Rate the App',
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Danger Zone ────────────────────────────────────────────────
            _SettingsCard(
              children: [
                _NavTile(
                  icon: Icons.logout_rounded,
                  title: 'Log Out',
                  titleColor: AppColors.error,
                  onTap: () {
                    ref.read(authStateProvider.notifier).logout();
                    context.go('/login');
                  },
                ),
                const _Divider(),
                _NavTile(
                  icon: Icons.delete_forever_outlined,
                  title: 'Delete Account',
                  titleColor: AppColors.error,
                  onTap: () => _showDeleteAccountDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'MIRORA',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2026 MIRORA. AI-Powered Virtual Fashion Studio.',
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.beige,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Account',
          style: TextStyle(
              fontWeight: FontWeight.w700, color: AppColors.textDark),
        ),
        content: const Text(
          'This will permanently delete your account, orders and saved data. This action cannot be undone.',
          style: TextStyle(color: AppColors.textMedium, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.gold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: AppColors.textMedium,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEFE6D5),
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(children: children),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.beige.withValues(alpha: 0.6),
        ),
        child: Icon(icon, color: AppColors.gold, size: 18),
      ),
      title: Text(title,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark)),
      subtitle: subtitle != null
          ? Text(subtitle!,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textMedium))
          : null,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: Colors.white,
        activeTrackColor: AppColors.gold,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: const Color(0xFFC7B89A),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? trailing;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.beige.withValues(alpha: 0.6),
        ),
        child: Icon(icon,
            color: titleColor != null ? titleColor! : AppColors.gold, size: 18),
      ),
      title: Text(title,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: titleColor ?? AppColors.textDark)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(trailing!,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMedium)),
            ),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: AppColors.textMedium),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
        height: 1, indent: 56, endIndent: 0, color: AppColors.divider);
  }
}
