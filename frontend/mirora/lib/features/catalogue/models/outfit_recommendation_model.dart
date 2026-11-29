// MIRORA – Outfit Recommendation Data Model
//
// Represents a coordinated outfit suggestion for a given base garment.
// [matchReasons] lists the attributes that make this combination work
// (e.g. 'color', 'style', 'category').
//
// NOTE: Sample data below is for development/demo purposes only.
// Replace [sampleRecommendations] with real AI-recommendation API
// results when the backend is integrated.

class OutfitRecommendation {
  const OutfitRecommendation({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.matchReasons,
    this.productId,
  });

  /// Unique ID for this recommendation (used as list key)
  final String id;

  /// Human-readable outfit combination label, e.g. "Beige chinos + white sneakers"
  final String title;

  /// Product image URL for the combination preview thumbnail
  final String imageUrl;

  /// Why this outfit matches — shown as "Matches: {reasons}" subtitle
  final List<String> matchReasons;

  /// Optional: linked product ID for navigation to product details / try-on
  final String? productId;

  String get matchLabel => 'Matches: ${matchReasons.join(', ')}';
}

// ── Style-filter categories ───────────────────────────────────────────────────

/// The three occasion filters shown in the Figma design
enum OutfitStyle { casual, office, party }

extension OutfitStyleLabel on OutfitStyle {
  String get label {
    switch (this) {
      case OutfitStyle.casual:
        return 'Casual';
      case OutfitStyle.office:
        return 'Office';
      case OutfitStyle.party:
        return 'Party';
    }
  }
}

// ── Sample Data (replace with API results) ───────────────────────────────────

/// Sample outfit recommendations keyed by [OutfitStyle].
/// These are placeholder suggestions only — not real AI output.
const Map<OutfitStyle, List<OutfitRecommendation>> sampleRecommendations = {
  OutfitStyle.casual: [
    OutfitRecommendation(
      id: 'c1',
      title: 'Beige chinos + white sneakers',
      imageUrl: 'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=400&q=80',
      matchReasons: ['color', 'style'],
      productId: 'p5',
    ),
    OutfitRecommendation(
      id: 'c2',
      title: 'Navy trousers + loafers',
      imageUrl: 'https://images.unsplash.com/photo-1552902865-b72c031ac5ea?w=400&q=80',
      matchReasons: ['color', 'category'],
    ),
    OutfitRecommendation(
      id: 'c3',
      title: 'Denim jacket + sandals',
      imageUrl: 'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=400&q=80',
      matchReasons: ['style', 'category'],
      productId: 'p6',
    ),
  ],
  OutfitStyle.office: [
    OutfitRecommendation(
      id: 'o1',
      title: 'Tailored trousers + oxford shoes',
      imageUrl: 'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=400&q=80',
      matchReasons: ['style', 'color'],
    ),
    OutfitRecommendation(
      id: 'o2',
      title: 'Slim chinos + leather belt',
      imageUrl: 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=400&q=80',
      matchReasons: ['category', 'color'],
      productId: 'p1',
    ),
    OutfitRecommendation(
      id: 'o3',
      title: 'Blazer + pressed trousers',
      imageUrl: 'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=400&q=80',
      matchReasons: ['style', 'fabric'],
      productId: 'p2',
    ),
  ],
  OutfitStyle.party: [
    OutfitRecommendation(
      id: 'pa1',
      title: 'Floral dress + block heels',
      imageUrl: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=400&q=80',
      matchReasons: ['style', 'color'],
      productId: 'p4',
    ),
    OutfitRecommendation(
      id: 'pa2',
      title: 'Jogger pants + graphic tee',
      imageUrl: 'https://images.unsplash.com/photo-1552902865-b72c031ac5ea?w=400&q=80',
      matchReasons: ['category', 'style'],
    ),
    OutfitRecommendation(
      id: 'pa3',
      title: 'Satin jacket + slim trousers',
      imageUrl: 'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=400&q=80',
      matchReasons: ['color', 'fabric'],
      productId: 'p6',
    ),
  ],
};
