import 'dart:convert';

import 'package:http/http.dart' as http;

import 'tryon_service.dart';

class OutfitPiece {
  final String category, name, imageUrl;
  final int score;
  final List<String> reasons;
  OutfitPiece(
    this.category,
    this.name,
    this.imageUrl,
    this.score,
    this.reasons,
  );

  factory OutfitPiece.fromJson(Map<String, dynamic> j) => OutfitPiece(
    j['category'] as String,
    j['item']['name'] as String,
    (j['item']['image_url'] ?? '') as String,
    j['score'] as int,
    List<String>.from(j['reasons'] ?? []),
  );
}

class OutfitResult {
  final String baseName, occasion;
  final double temp;
  final bool rain;
  final List<OutfitPiece> pieces;
  OutfitResult(this.baseName, this.occasion, this.temp, this.rain, this.pieces);
}

/// One recommended outfit built from the app's own products.
class LiveCombo {
  final String title, imageUrl;
  final List<String> matches, productIds;
  LiveCombo(this.title, this.imageUrl, this.matches, this.productIds);

  String get matchLabel =>
      matches.isEmpty ? 'Matches: style' : 'Matches: ${matches.join(', ')}';

  factory LiveCombo.fromJson(Map<String, dynamic> j) => LiveCombo(
    j['title'] as String,
    (j['image_url'] ?? '') as String,
    List<String>.from(j['matches'] ?? []),
    List<String>.from(j['product_ids'] ?? []),
  );
}

class LiveResult {
  final double temp;
  final bool rain;
  final List<LiveCombo> combos;
  LiveResult(this.temp, this.rain, this.combos);
}

class RecommendationService {
  Future<OutfitResult> recommend({
    required String garmentId,
    required String occasion,
    double? temp,
    bool? rain,
  }) async {
    final query = {
      'garment_id': garmentId,
      'occasion': occasion,
      if (temp != null) 'temp': temp.toString(),
      if (rain != null) 'rain': rain.toString(),
    };
    final uri = Uri.parse('${TryOnService.baseUrl}/recommend')
        .replace(queryParameters: query);

    final res = await http.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('Recommendation failed (${res.statusCode})');
    }
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    return OutfitResult(
      j['base']['name'] as String,
      j['occasion'] as String,
      (j['weather']['temp'] as num).toDouble(),
      j['weather']['rain'] as bool,
      (j['outfit'] as List).map((e) => OutfitPiece.fromJson(e)).toList(),
    );
  }

  /// Sends the app's product list to the backend and gets outfit combos.
  Future<LiveResult> recommendFromProducts({
    required String baseId,
    required String occasion,
    required List<Map<String, dynamic>> products,
  }) async {
    final res = await http
        .post(
          Uri.parse('${TryOnService.baseUrl}/recommend-products'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'base_id': baseId,
            'occasion': occasion,
            'products': products,
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('Recommendation failed (${res.statusCode})');
    }
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    return LiveResult(
      (j['weather']['temp'] as num).toDouble(),
      j['weather']['rain'] as bool,
      (j['combos'] as List).map((e) => LiveCombo.fromJson(e)).toList(),
    );
  }
}
