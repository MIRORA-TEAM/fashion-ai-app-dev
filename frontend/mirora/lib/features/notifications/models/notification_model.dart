// MIRORA – Notification Model & Sample Data
//
// Replace [sampleNotifications] with real push-notification / API data
// when the backend is connected.

import 'package:flutter/foundation.dart';

enum NotificationCategory { orders, tryOn, offers, general }

extension NotificationCategoryLabel on NotificationCategory {
  String get label {
    switch (this) {
      case NotificationCategory.orders:
        return 'Orders';
      case NotificationCategory.tryOn:
        return 'Try-on';
      case NotificationCategory.offers:
        return 'Offers';
      case NotificationCategory.general:
        return 'General';
    }
  }
}

@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.category,
    required this.icon,
    this.isRead = false,
    this.isToday = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final NotificationCategory category;
  final String icon; // emoji-style icon name key
  final bool isRead;
  final bool isToday;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        timeAgo: timeAgo,
        category: category,
        icon: icon,
        isRead: isRead ?? this.isRead,
        isToday: isToday,
      );
}

// ── Sample data ───────────────────────────────────────────────────────────────

final List<AppNotification> sampleNotifications = [
  const AppNotification(
    id: 'n1',
    title: 'Order shipped',
    body: 'Order #1024 is on its way to you.',
    timeAgo: '1 hours ago',
    category: NotificationCategory.orders,
    icon: 'package',
    isRead: false,
    isToday: true,
  ),
  const AppNotification(
    id: 'n2',
    title: 'Try-on ready',
    body: 'Your Linen Shirt preview is ready. See how it looks on you.',
    timeAgo: '2 hours ago',
    category: NotificationCategory.tryOn,
    icon: 'tryon',
    isRead: false,
    isToday: true,
  ),
  const AppNotification(
    id: 'n3',
    title: 'New Arrivals',
    body: '5 new styles were added this week.',
    timeAgo: 'Yesterday',
    category: NotificationCategory.general,
    icon: 'shirt',
    isRead: true,
    isToday: false,
  ),
  const AppNotification(
    id: 'n4',
    title: 'Order Delivered',
    body: 'Order #1019 was delivered.',
    timeAgo: '2 days ago',
    category: NotificationCategory.orders,
    icon: 'check',
    isRead: true,
    isToday: false,
  ),
  const AppNotification(
    id: 'n5',
    title: 'Exclusive Offer',
    body: 'Enjoy up to 15% off on selected new items.',
    timeAgo: '2 days ago',
    category: NotificationCategory.offers,
    icon: 'offer',
    isRead: true,
    isToday: false,
  ),
];
