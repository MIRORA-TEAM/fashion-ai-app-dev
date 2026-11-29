import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../services/recommendation_service.dart';
import '../models/outfit_recommendation_model.dart';
import '../models/product_model.dart';
import '../providers/catalogue_provider.dart';
import '../../cart/providers/cart_provider.dart';

// ── Provider: currently selected outfit style filter ─────────────────────────
final _selectedStyleProvider = StateProvider.autoDispose<OutfitStyle>(
  (ref) => OutfitStyle.casual,
);

Map<String, dynamic> _productToMap(Product p) => {
  'id': p.id,
  'name': p.name,
  'category': p.category,
  'gender': p.gender,
  'image_url': p.imageUrl,
  'style': p.style,
  'fabric': p.fabric,
  'colors': p.colorValues,
};

// ── Provider: live recommendations from the backend ──────────────────────────
// Key format: "<baseProductId>|<occasion>"
final _liveRecoProvider = FutureProvider.autoDispose.family<LiveResult, String>(
  (ref, key) async {
    final parts = key.split('|');
    final baseId = parts[0];
    final occasion = parts[1];

    final all = ref.read(productsProvider);
    final pool = all.isEmpty ? mockProducts : all;
    final base = pool.firstWhere(
      (p) => p.id == baseId,
      orElse: () => pool.first,
    );

    return RecommendationService().recommendFromProducts(
      baseId: base.id,
      occasion: occasion,
      products: pool.map(_productToMap).toList(),
    );
  },
);

// ── Screen ────────────────────────────────────────────────────────────────────

/// Displays outfit combinations that coordinate with a given base product.
/// Combos come from the MIRORA recommendation backend (/recommend-products).
class MatchingOutfitsScreen extends ConsumerWidget {
  const MatchingOutfitsScreen({super.key, required this.baseProductId});

  final String baseProductId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final baseProduct = products.isEmpty
        ? null
        : products.firstWhere(
            (p) => p.id == baseProductId,
            orElse: () => mockProducts.firstWhere(
              (p) => p.id == baseProductId,
              orElse: () => mockProducts.first,
            ),
          );

    final selectedStyle = ref.watch(_selectedStyleProvider);
    final occasion = selectedStyle.label.toLowerCase();
    final liveKey = '$baseProductId|$occasion';
    final live = ref.watch(_liveRecoProvider(liveKey));

    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: _buildAppBar(context),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.pagePaddingH,
              20,
              AppDimensions.pagePaddingH,
              0,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (baseProduct != null)
                  _BaseItemCard(
                    product: baseProduct,
                    onChange: () => _showPieceSelector(
                      context,
                      products.isEmpty ? mockProducts : products,
                    ),
                  ),
                const SizedBox(height: 20),
                _StyleFilterRow(
                  selected: selectedStyle,
                  onSelected: (style) =>
                      ref.read(_selectedStyleProvider.notifier).state = style,
                ),
                const SizedBox(height: 20),
              ]),
            ),
          ),

          // ── Live recommendation cards ─────────────────────────────────────
          live.when(
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.gold),
                ),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: _InfoBox(
                message: 'Could not get recommendations. Check that the backend is running.',
                onRetry: () => ref.invalidate(_liveRecoProvider(liveKey)),
              ),
            ),
            data: (r) => SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pagePaddingH,
              ),
              sliver: r.combos.isEmpty
                  ? const SliverToBoxAdapter(
                      child: _InfoBox(
                        message: 'No matching items found for this occasion.',
                      ),
                    )
                  : SliverList.separated(
                      itemCount: r.combos.length + 1,
                      separatorBuilder: (_, i) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return _WeatherBanner(temp: r.temp, rain: r.rain);
                        }
                        final combo = r.combos[index - 1];
                        return _OutfitRecommendationCard(
                          combo: combo,
                          onAdd: () =>
                              _onAddToCart(context, ref, combo, products),
                        );
                      },
                    ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: Container(
        color: const Color(0xFF3A2E1E),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: Colors.white,
              size: 28,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(
            'Matching outfits',
            style: GoogleFonts.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.goldOnDark,
            ),
          ),
          centerTitle: false,
        ),
      ),
    );
  }

  /// Adds every piece of the recommended outfit to the cart.
  void _onAddToCart(
    BuildContext context,
    WidgetRef ref,
    LiveCombo combo,
    List<Product> products,
  ) {
    final pool = products.isEmpty ? mockProducts : products;
    var added = 0;
    for (final id in combo.productIds) {
      final found = pool.where((p) => p.id == id);
      if (found.isEmpty) continue;
      ref.read(cartProvider.notifier).addItem(found.first, size: 'M');
      added++;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added == 0
              ? 'Items not available in catalogue'
              : '$added item${added == 1 ? '' : 's'} added to cart',
        ),
        backgroundColor: added == 0
            ? AppColors.textMedium
            : AppColors.goldButton,
        behavior: SnackBarBehavior.floating,
        action: added == 0
            ? null
            : SnackBarAction(
                label: 'View Cart',
                textColor: Colors.white,
                onPressed: () => context.go('/cart'),
              ),
      ),
    );
  }

  void _showPieceSelector(BuildContext context, List<Product> products) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFEFE6D5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Garment to Style',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 320,
                child: ListView.separated(
                  itemCount: products.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (ctx, idx) {
                    final p = products[idx];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: CachedNetworkImage(
                          imageUrl: p.imageUrl,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(
                        p.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      subtitle: Text(
                        '${p.category} • ${p.formattedPrice}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMedium,
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12),
                      onTap: () {
                        Navigator.pop(ctx);
                        context.pushReplacement('/matching-outfits/${p.id}');
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

/// White card showing the base garment the recommendations are built around
class _BaseItemCard extends StatelessWidget {
  const _BaseItemCard({required this.product, this.onChange});

  final Product product;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: product.imageUrl,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 56,
                height: 56,
                color: const Color(0xFFDDD2BE),
              ),
              errorWidget: (context, url, err) => Container(
                width: 56,
                height: 56,
                color: const Color(0xFFDDD2BE),
                child: const Icon(
                  Icons.checkroom_outlined,
                  color: AppColors.gold,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Base item (${product.category})',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textHint,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (onChange != null)
            GestureDetector(
              onTap: onChange,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.35),
                  ),
                ),
                child: const Text(
                  'Change',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Row of occasion filter chips: Casual | Office | Party
class _StyleFilterRow extends StatelessWidget {
  const _StyleFilterRow({required this.selected, required this.onSelected});

  final OutfitStyle selected;
  final ValueChanged<OutfitStyle> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: OutfitStyle.values.map((style) {
        final isSelected = selected == style;
        return Padding(
          padding: const EdgeInsets.only(right: 10),
          child: _OccasionChip(
            label: style.label,
            isSelected: isSelected,
            onTap: () => onSelected(style),
          ),
        );
      }).toList(),
    );
  }
}

class _OccasionChip extends StatelessWidget {
  const _OccasionChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2D2520) : Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.chipRadius),
          border: isSelected
              ? null
              : Border.all(color: AppColors.divider, width: 1),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}

/// Live weather used for the recommendations.
class _WeatherBanner extends StatelessWidget {
  const _WeatherBanner({required this.temp, required this.rain});

  final double temp;
  final bool rain;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            rain ? Icons.umbrella_outlined : Icons.wb_sunny_outlined,
            size: 14,
            color: AppColors.gold,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Styled for today: ${temp.toStringAsFixed(0)}°C, '
              '${rain ? 'rain expected' : 'dry'}',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.gold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple message box used for errors and empty results.
class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pagePaddingH,
        vertical: 24,
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textMedium,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ],
      ),
    );
  }
}

/// Dark outfit recommendation card.
/// Layout: [thumbnail] | [title + matches] | [Add button]
class _OutfitRecommendationCard extends StatelessWidget {
  const _OutfitRecommendationCard({required this.combo, required this.onAdd});

  final LiveCombo combo;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF4A4035),
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: combo.imageUrl,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 60,
                  height: 60,
                  color: const Color(0xFF5E5244),
                ),
                errorWidget: (context, url, err) => Container(
                  width: 60,
                  height: 60,
                  color: const Color(0xFF5E5244),
                  child: const Icon(
                    Icons.checkroom_outlined,
                    color: AppColors.goldOnDark,
                    size: 24,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    combo.title,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.goldOnDark,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    combo.matchLabel,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _AddButton(onPressed: onAdd),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.gold,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'Add',
          style: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
