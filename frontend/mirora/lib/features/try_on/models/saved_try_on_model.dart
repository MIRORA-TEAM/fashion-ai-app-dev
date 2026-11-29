import 'package:flutter/foundation.dart';

import '../../../services/api_config.dart';

@immutable
class SavedTryOn {
  const SavedTryOn({
    required this.id,
    required this.garmentName,
    required this.timeAgo,
    required this.imageUrl,
    this.productId,
  });

  final String id;
  final String garmentName;
  final String timeAgo;
  final String imageUrl;
  final String? productId;

  factory SavedTryOn.fromJson(Map<String, dynamic> json) {
    final rawUrl = json['image_url'] as String? ?? '';
    final fullUrl = rawUrl.startsWith('/')
        ? '${ApiConfig.baseUrl}$rawUrl'
        : rawUrl;

    String formattedTime = 'Saved recently';
    if (json['created_at'] != null) {
      final dt = DateTime.tryParse(json['created_at'].toString());
      if (dt != null) {
        final diff = DateTime.now().difference(dt);
        if (diff.inMinutes < 60) {
          formattedTime = diff.inMinutes <= 1
              ? 'Saved just now'
              : 'Saved ${diff.inMinutes}m ago';
        } else if (diff.inHours < 24) {
          formattedTime = 'Saved ${diff.inHours}h ago';
        } else if (diff.inDays < 7) {
          formattedTime = 'Saved ${diff.inDays}d ago';
        } else {
          formattedTime = 'Saved ${(diff.inDays / 7).floor()}w ago';
        }
      }
    }

    return SavedTryOn(
      id: json['id'].toString(),
      garmentName: json['garment_name'] as String? ?? 'Custom Look',
      timeAgo: formattedTime,
      imageUrl: fullUrl,
      productId: json['product_id']?.toString(),
    );
  }
}

final List<SavedTryOn> initialSavedTryOns = [
  const SavedTryOn(
    id: 's1',
    garmentName: 'Linen Shirt',
    timeAgo: 'Saved 2 days ago',
    imageUrl: 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=500&q=80',
    productId: 'p3',
  ),
  const SavedTryOn(
    id: 's2',
    garmentName: 'Floral Dress',
    timeAgo: 'Saved last week',
    imageUrl: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=500&q=80',
    productId: 'p4',
  ),
  const SavedTryOn(
    id: 's3',
    garmentName: 'Denim Jacket',
    timeAgo: 'Saved 2 weeks ago',
    imageUrl: 'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=500&q=80',
    productId: 'p6',
  ),
];
