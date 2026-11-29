import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../services/api_client.dart';
import '../../../services/product_service.dart';
import '../../../services/recommendation_service.dart';
import '../../../shared/widgets/mirora_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../models/product_model.dart';
import '../providers/catalogue_provider.dart';

// Single product fetcher for details screen
final singleProductProvider = FutureProvider.autoDispose.family<Product, String>((ref, id) async {
  final products = ref.watch(productsProvider);
  final match = products.where((p) => p.id == id).firstOrNull;
  if (match != null) return match;
  return ref.watch(productServiceProvider).getProductById(id);
});

// Live outfit suggestions for the product page preview (casual by default)
final _detailsRecoProvider = FutureProvider.autoDispose
    .family<LiveResult, String>((ref, baseId) async {
      final all = ref.read(productsProvider);
      final pool = all.isEmpty ? mockProducts : all;
      return RecommendationService().recommendFromProducts(
        baseId: baseId,
        occasion: 'casual',
        products: pool
            .map(
              (p) => {
                'id': p.id,
                'name': p.name,
                'category': p.category,
                'gender': p.gender,
                'image_url': p.imageUrl,
                'style': p.style,
                'fabric': p.fabric,
                'colors': p.colorValues,
              },
            )
            .toList(),
      );
    });

class ProductDetailsScreen extends ConsumerStatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _selectedColorIndex = 0;
  String _selectedSize = 'M';

  @override
  Widget build(BuildContext context) {
    final asyncProduct = ref.watch(singleProductProvider(widget.productId));
    final products = ref.watch(productsProvider);
    final fallbackProduct = products.where((p) => p.id == widget.productId).firstOrNull ?? mockProducts.first;
    final product = asyncProduct.valueOrNull ?? fallbackProduct;

    // AI outfit suggestions from the MIRORA recommendation backend
    final reco = ref.watch(_detailsRecoProvider(widget.productId));

    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        backgroundColor: AppColors.beige,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textDark,
            size: 20,
          ),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Product details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.favorite_border_rounded,
              color: AppColors.textDark,
            ),
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggleFavorite(product);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pagePaddingH,
          vertical: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Large Product Image ───────────────────────────────────────
            Container(
              height: 320,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  AppDimensions.cardRadius + 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: CachedNetworkImage(
                imageUrl: product.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: const Color(0xFFDDD2BE),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.gold),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: const Color(0xFFDDD2BE),
                  child: const Icon(
                    Icons.checkroom_outlined,
                    size: 64,
                    color: AppColors.gold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Title & Price Row ──────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: AppTextStyles.headlineMedium.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(product.formattedPrice, style: AppTextStyles.priceLarge),
              ],
            ),
            const SizedBox(height: 8),

            // ── Description ────────────────────────────────────────────────
            Text(
              product.description,
              style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
            ),
            const SizedBox(height: 20),

            // ── Color Options ──────────────────────────────────────────────
            const Text(
              'Color',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: List.generate(product.colorValues.length, (index) {
                final isSelected = _selectedColorIndex == index;
                final color = Color(product.colorValues[index]);

                return GestureDetector(
                  onTap: () => setState(() => _selectedColorIndex = index),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? AppColors.gold : AppColors.divider,
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),

            // ── Size Options ───────────────────────────────────────────────
            const Text(
              'Size',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: product.sizes.map((size) {
                final isSelected = _selectedSize == size;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSize = size),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.goldButton : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: isSelected
                          ? null
                          : Border.all(color: AppColors.divider),
                    ),
                    child: Text(
                      size,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : AppColors.textDark,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ── Matching Outfits (AI Recommendation) ───────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Matching outfits',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                GestureDetector(
                  onTap: () => context.push('/matching-outfits/${product.id}'),
                  child: const Text(
                    'See all',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.gold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            reco.when(
              loading: () => const SizedBox(
                height: 100,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.gold),
                ),
              ),
              error: (e, _) => const SizedBox(
                height: 100,
                child: Center(
                  child: Text(
                    'Recommendations unavailable right now',
                    style: TextStyle(fontSize: 12, color: AppColors.textMedium),
                  ),
                ),
              ),
              data: (r) => r.combos.isEmpty
                  ? const SizedBox(
                      height: 100,
                      child: Center(
                        child: Text(
                          'No matching outfits yet',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMedium,
                          ),
                        ),
                      ),
                    )
                  : Row(
                      children: r.combos.map((combo) {
                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                context.push('/matching-outfits/${product.id}'),
                            child: Container(
                              height: 100,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDDD2BE),
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.cardRadius,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: CachedNetworkImage(
                                imageUrl: combo.imageUrl,
                                fit: BoxFit.cover,
                                placeholder: (context, url) =>
                                    Container(color: const Color(0xFFDDD2BE)),
                                errorWidget: (context, url, err) => const Icon(
                                  Icons.checkroom_outlined,
                                  color: AppColors.gold,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 24),

            // ── Ratings & Reviews Preview ───────────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFE6D5),
                borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF1E1A16),
                    ),
                    child: const Center(
                      child: Text(
                        '4.8',
                        style: TextStyle(
                          color: AppColors.goldOnDark,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: AppColors.gold,
                              size: 16,
                            ),
                            Icon(
                              Icons.star_rounded,
                              color: AppColors.gold,
                              size: 16,
                            ),
                            Icon(
                              Icons.star_rounded,
                              color: AppColors.gold,
                              size: 16,
                            ),
                            Icon(
                              Icons.star_rounded,
                              color: AppColors.gold,
                              size: 16,
                            ),
                            Icon(
                              Icons.star_half_rounded,
                              color: AppColors.gold,
                              size: 16,
                            ),
                          ],
                        ),
                        SizedBox(height: 2),
                        Text(
                          '24 verified customer reviews',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMedium,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/reviews/${product.id}'),
                    child: const Text(
                      'See all',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Action Buttons ─────────────────────────────────────────────
            MiroraButton.outlined(
              label: '✦ AI Matching Recommendations',
              onPressed: () {
                context.push('/matching-outfits/${product.id}');
              },
            ),
            const SizedBox(height: 12),
            MiroraButton.outlined(
              label: 'Try it on',
              onPressed: () {
                context.push('/try-on?productId=${product.id}');
              },
            ),
            const SizedBox(height: 12),
            MiroraButton(
              label: 'Add to cart',
              onPressed: () async {
                final auth = ref.read(authStateProvider);
                if (!auth.isAuthenticated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please log in to add items to your cart.'),
                      backgroundColor: AppColors.goldButton,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  context.push('/login');
                  return;
                }
                try {
                  await ref
                      .read(cartProvider.notifier)
                      .addItem(
                        product,
                        size: _selectedSize,
                        colorValue: product.colorValues.isNotEmpty
                            ? product.colorValues[_selectedColorIndex]
                            : 0xFF1C1208,
                      );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to cart!'),
                      backgroundColor: AppColors.goldButton,
                      action: SnackBarAction(
                        label: 'View Cart',
                        textColor: Colors.white,
                        onPressed: () => context.go('/cart'),
                      ),
                    ),
                  );
                } on ApiException catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.message),
                      backgroundColor: AppColors.error,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceFirst('Exception: ', '')),
                      backgroundColor: AppColors.error,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
