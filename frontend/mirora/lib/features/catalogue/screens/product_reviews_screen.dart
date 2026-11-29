import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

// ── Review model ─────────────────────────────────────────────────────────────

class ProductReview {
  const ProductReview({
    required this.id,
    required this.reviewer,
    required this.rating,
    required this.comment,
    required this.date,
    this.avatarUrl = '',
    this.isVerified = true,
    this.helpfulCount = 0,
  });

  final String id;
  final String reviewer;
  final double rating;
  final String comment;
  final String date;
  final String avatarUrl;
  final bool isVerified;
  final int helpfulCount;
}

// ── Sample reviews provider ───────────────────────────────────────────────────

final _reviewsProvider =
    StateNotifierProvider.family<_ReviewsNotifier, List<ProductReview>, String>(
  (ref, productId) => _ReviewsNotifier(productId),
);

class _ReviewsNotifier extends StateNotifier<List<ProductReview>> {
  _ReviewsNotifier(String productId)
      : super(_seedReviews(productId));

  void addReview(ProductReview review) {
    state = [review, ...state];
  }

  void markHelpful(String id) {
    state = state.map((r) {
      if (r.id == id) {
        return ProductReview(
          id: r.id,
          reviewer: r.reviewer,
          rating: r.rating,
          comment: r.comment,
          date: r.date,
          avatarUrl: r.avatarUrl,
          isVerified: r.isVerified,
          helpfulCount: r.helpfulCount + 1,
        );
      }
      return r;
    }).toList();
  }

  static List<ProductReview> _seedReviews(String productId) => [
        ProductReview(
          id: 'r1',
          reviewer: 'Amaya Fernando',
          rating: 5,
          comment:
              'Absolutely love this! The fabric is premium quality and fits perfectly. The Virtual Try-On feature helped me choose the right size without any doubt.',
          date: 'Oct 18, 2026',
          isVerified: true,
          helpfulCount: 12,
        ),
        ProductReview(
          id: 'r2',
          reviewer: 'Kasun Perera',
          rating: 4,
          comment:
              'Great quality for the price. Delivery was fast and packaging was neat. Colour is exactly as shown in photos.',
          date: 'Oct 10, 2026',
          isVerified: true,
          helpfulCount: 7,
        ),
        ProductReview(
          id: 'r3',
          reviewer: 'Nimesha Silva',
          rating: 5,
          comment:
              'Second time ordering. Never disappoints. The AI styling recommendation was spot on — paired it with the matching outfit suggestion and got so many compliments!',
          date: 'Sep 28, 2026',
          isVerified: true,
          helpfulCount: 21,
        ),
        ProductReview(
          id: 'r4',
          reviewer: 'Ravindu Wijesinghe',
          rating: 3,
          comment:
              'Good product but runs slightly large. Would suggest sizing down. Otherwise nice material.',
          date: 'Sep 15, 2026',
          isVerified: false,
          helpfulCount: 3,
        ),
      ];
}

// ── Screen ────────────────────────────────────────────────────────────────────

class ProductReviewsScreen extends ConsumerStatefulWidget {
  const ProductReviewsScreen({
    super.key,
    required this.productId,
    required this.productName,
  });

  final String productId;
  final String productName;

  @override
  ConsumerState<ProductReviewsScreen> createState() =>
      _ProductReviewsScreenState();
}

class _ProductReviewsScreenState
    extends ConsumerState<ProductReviewsScreen> {
  double _newRating = 5;
  final _commentCtrl = TextEditingController();
  bool _showForm = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _submitReview() {
    if (_commentCtrl.text.trim().isEmpty) return;

    ref.read(_reviewsProvider(widget.productId).notifier).addReview(
          ProductReview(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            reviewer: 'You',
            rating: _newRating,
            comment: _commentCtrl.text.trim(),
            date: 'Nov 2026',
            isVerified: true,
            helpfulCount: 0,
          ),
        );
    _commentCtrl.clear();
    setState(() => _showForm = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Review submitted!'),
        backgroundColor: AppColors.goldButton,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviews = ref.watch(_reviewsProvider(widget.productId));
    final avgRating = reviews.isEmpty
        ? 0.0
        : reviews.fold(0.0, (s, r) => s + r.rating) / reviews.length;

    final Map<int, int> starCounts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final r in reviews) {
      starCounts[r.rating.round()] =
          (starCounts[r.rating.round()] ?? 0) + 1;
    }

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
        title: Text(
          'Reviews',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _showForm = !_showForm),
            child: Text(
              _showForm ? 'Cancel' : '+ Write',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.gold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pagePaddingH,
          vertical: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product name subtitle
            Text(
              widget.productName,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textMedium,
              ),
            ),
            const SizedBox(height: 16),

            // ── Rating Summary Card ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFE6D5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  // Big rating number
                  Column(
                    children: [
                      Text(
                        avgRating.toStringAsFixed(1),
                        style: GoogleFonts.dmSans(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                          height: 1,
                        ),
                      ),
                      _StarRow(rating: avgRating, size: 16),
                      const SizedBox(height: 4),
                      Text(
                        '${reviews.length} reviews',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 20),

                  // Star distribution bars
                  Expanded(
                    child: Column(
                      children: [5, 4, 3, 2, 1].map((star) {
                        final count = starCounts[star] ?? 0;
                        final pct = reviews.isEmpty
                            ? 0.0
                            : count / reviews.length;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Text('$star',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMedium)),
                              const SizedBox(width: 4),
                              const Icon(Icons.star_rounded,
                                  size: 11, color: AppColors.gold),
                              const SizedBox(width: 6),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: pct,
                                    minHeight: 6,
                                    backgroundColor:
                                        AppColors.divider,
                                    valueColor:
                                        const AlwaysStoppedAnimation(
                                            AppColors.gold),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 20,
                                child: Text('$count',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMedium)),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Write Review Form ────────────────────────────────────────
            if (_showForm) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFE6D5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Write a Review',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Star picker
                    Row(
                      children: List.generate(5, (i) {
                        final filled = i < _newRating;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _newRating = (i + 1).toDouble()),
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 2),
                            child: Icon(
                              filled
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: AppColors.gold,
                              size: 28,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: _commentCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Share your experience...',
                        hintStyle: const TextStyle(
                            color: AppColors.textHint, fontSize: 13),
                        filled: true,
                        fillColor: AppColors.beige,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.divider),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.divider),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.gold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _submitReview,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.goldButton,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Submit Review',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // ── Review Cards ─────────────────────────────────────────────
            if (reviews.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      const Icon(Icons.rate_review_outlined,
                          size: 48, color: AppColors.gold),
                      const SizedBox(height: 12),
                      const Text(
                        'No reviews yet.',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Be the first to share your experience!',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.textMedium),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...reviews.map((r) => _ReviewCard(
                    review: r,
                    onHelpful: () => ref
                        .read(_reviewsProvider(widget.productId).notifier)
                        .markHelpful(r.id),
                  )),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ── Review Card ───────────────────────────────────────────────────────────────

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, required this.onHelpful});

  final ProductReview review;
  final VoidCallback onHelpful;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFE6D5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar initials circle
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF1E1A16),
                ),
                child: Center(
                  child: Text(
                    review.reviewer.isNotEmpty
                        ? review.reviewer[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: AppColors.goldOnDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          review.reviewer,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        if (review.isVerified) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Verified',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: AppColors.success,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      review.date,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMedium,
                      ),
                    ),
                  ],
                ),
              ),
              _StarRow(rating: review.rating, size: 13),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.comment,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMedium,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onHelpful,
            child: Row(
              children: [
                const Icon(Icons.thumb_up_outlined,
                    size: 14, color: AppColors.textMedium),
                const SizedBox(width: 4),
                Text(
                  'Helpful (${review.helpfulCount})',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Star Row ─────────────────────────────────────────────────────────────────

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating, required this.size});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        if (i < rating.floor()) {
          return Icon(Icons.star_rounded, color: AppColors.gold, size: size);
        } else if (i < rating) {
          return Icon(Icons.star_half_rounded, color: AppColors.gold, size: size);
        } else {
          return Icon(Icons.star_outline_rounded,
              color: AppColors.divider, size: size);
        }
      }),
    );
  }
}
