import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../models/notification_model.dart';
import '../providers/notifications_provider.dart';

// ── Filter tab state ──────────────────────────────────────────────────────────
final _notifFilterProvider =
    StateProvider.autoDispose<NotificationCategory?>((ref) => null); // null = All

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final filter = ref.watch(_notifFilterProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);

    final filtered = filter == null
        ? notifications
        : notifications.where((n) => n.category == filter).toList();

    final todayItems = filtered.where((n) => n.isToday).toList();
    final earlierItems = filtered.where((n) => !n.isToday).toList();

    void handleTap(AppNotification n) {
      ref.read(notificationsProvider.notifier).markRead(n.id);
      switch (n.category) {
        case NotificationCategory.orders:
          context.push('/orders');
          break;
        case NotificationCategory.tryOn:
          context.push('/saved-try-ons');
          break;
        case NotificationCategory.offers:
          context.push('/explore');
          break;
        case NotificationCategory.general:
          context.push('/home');
          break;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            _NotifAppBar(unread: unread),

            // ── "You have N unread" ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                unread > 0 ? 'You have $unread unread' : 'All caught up',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ),

            // ── Big heading + mark all read ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notification',
                    style: GoogleFonts.dmSans(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        ref.read(notificationsProvider.notifier).markAllRead(),
                    child: Text(
                      'Mark all read',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.goldOnDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Filter tabs ──────────────────────────────────────────────────
            _FilterTabRow(selected: filter),
            const SizedBox(height: 20),

            // ── Notification list ────────────────────────────────────────────
            Expanded(
              child: notifications.isEmpty
                  ? _EmptyState()
                  : ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        if (todayItems.isNotEmpty) ...[
                          _SectionLabel(label: 'TODAY'),
                          const SizedBox(height: 10),
                          ...todayItems.map(
                            (n) => _NotificationTile(
                              notification: n,
                              onTap: () => handleTap(n),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        if (earlierItems.isNotEmpty) ...[
                          _SectionLabel(label: 'EALIER'),
                          const SizedBox(height: 10),
                          ...earlierItems.map(
                            (n) => _NotificationTile(
                              notification: n,
                              onTap: () => handleTap(n),
                            ),
                          ),
                        ],
                        const SizedBox(height: 80),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── App bar ───────────────────────────────────────────────────────────────────

class _NotifAppBar extends StatelessWidget {
  const _NotifAppBar({required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded,
                color: Colors.white, size: 28),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/home'),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'THE Mirora',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 2.0,
                  ),
                ),
                Text(
                  'Notifications',
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: AppColors.goldOnDark.withValues(alpha: 0.8),
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

// ── Filter tabs (All | Orders | Try-on | Offers) ──────────────────────────────

class _FilterTabRow extends ConsumerWidget {
  const _FilterTabRow({required this.selected});
  final NotificationCategory? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabs = <(String, NotificationCategory?)>[
      ('All', null),
      ('Orders', NotificationCategory.orders),
      ('Try-on', NotificationCategory.tryOn),
      ('Offers', NotificationCategory.offers),
    ];

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: tabs.map((tab) {
          final isSelected = selected == tab.$2;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () =>
                  ref.read(_notifFilterProvider.notifier).state = tab.$2,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.gold
                      : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: isSelected
                      ? null
                      : Border.all(
                          color: Colors.white.withValues(alpha: 0.15)),
                ),
                child: Text(
                  tab.$1,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Section label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.white.withValues(alpha: 0.35),
        letterSpacing: 1.5,
      ),
    );
  }
}

// ── Individual notification tile ──────────────────────────────────────────────

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon badge
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _iconBgColor(notification.category),
              ),
              child: Center(
                child: Icon(
                  _iconData(notification.icon),
                  size: 20,
                  color: _iconColor(notification.category),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1C1208),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    notification.body,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: const Color(0xFF5C4A2A),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    notification.timeAgo,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: const Color(0xFFA89880),
                    ),
                  ),
                ],
              ),
            ),

            // Unread dot
            if (!notification.isRead)
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 4, left: 8),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFD4A017), // gold unread dot
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _iconData(String key) {
    switch (key) {
      case 'package':
        return Icons.inventory_2_outlined;
      case 'tryon':
        return Icons.auto_awesome;
      case 'shirt':
        return Icons.checkroom_outlined;
      case 'check':
        return Icons.check_circle_outline_rounded;
      case 'offer':
        return Icons.local_offer_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color _iconBgColor(NotificationCategory cat) {
    switch (cat) {
      case NotificationCategory.orders:
        return const Color(0xFFFFF3E0);
      case NotificationCategory.tryOn:
        return const Color(0xFFF3E5F5);
      case NotificationCategory.offers:
        return const Color(0xFFE8F5E9);
      case NotificationCategory.general:
        return const Color(0xFFF0E6D3);
    }
  }

  Color _iconColor(NotificationCategory cat) {
    switch (cat) {
      case NotificationCategory.orders:
        return const Color(0xFFF57C00);
      case NotificationCategory.tryOn:
        return const Color(0xFF7B1FA2);
      case NotificationCategory.offers:
        return const Color(0xFF388E3C);
      case NotificationCategory.general:
        return AppColors.gold;
    }
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined,
              size: 48, color: Colors.white.withValues(alpha: 0.25)),
          const SizedBox(height: 16),
          Text(
            'No notifications yet',
            style: GoogleFonts.dmSans(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}
