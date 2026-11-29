import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/product_card.dart';
import '../../catalogue/providers/catalogue_provider.dart';
import '../widgets/home_header.dart';
import '../widgets/ai_tryon_card.dart';
import '../widgets/ai_recommendation_card.dart';
import '../widgets/deals_banner.dart';
import '../widgets/category_pills.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();

  static const List<String> _genders = ['All', 'Women', 'Men', 'Kids', 'Unisex'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedGender = ref.watch(selectedGenderProvider);
    final catalogue = ref.watch(catalogueProvider);
    final products = ref.watch(productsProvider);
    final bestSellers = products.where((p) => p.isBestSeller).toList();
    final displayProducts = bestSellers.isNotEmpty ? bestSellers : products.take(6).toList();

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: AppDimensions.pagePaddingV,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header (Greeting + Bell + Profile Avatar) ────────────────
              const HomeHeader(),
              const SizedBox(height: 16),

              // ── Search Bar ───────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppDimensions.inputRadius),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onSubmitted: (query) {
                          if (query.trim().isNotEmpty) {
                            context.push('/explore?q=${Uri.encodeComponent(query)}');
                          }
                        },
                        style: const TextStyle(fontSize: 14, color: AppColors.textDark),
                        decoration: InputDecoration(
                          hintText: 'Search cloths',
                          hintStyle: TextStyle(
                            fontSize: 14,
                            color: AppColors.textMedium.withValues(alpha: 0.6),
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: AppColors.textMedium,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // ── Gender Chips ─────────────────────────────────────────────
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _genders.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final gender = _genders[index];
                    final isSelected = selectedGender == gender;

                    return GestureDetector(
                      onTap: () {
                        ref.read(selectedGenderProvider.notifier).state = gender;
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.goldButton : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: isSelected
                              ? null
                              : Border.all(color: AppColors.divider, width: 1),
                        ),
                        child: Text(
                          gender,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? Colors.white : AppColors.textMedium,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // ── AI Studio Cards ─────────────────────────────────────────
              const AiTryOnCard(),
              const SizedBox(height: 16),
              const AiRecommendationCard(),
              const SizedBox(height: 24),

              // ── New Arrivals Section ─────────────────────────────────────
              _SectionHeader(
                title: 'New arrivals',
                onSeeAll: () => context.go('/explore'),
              ),
              const SizedBox(height: 12),
              const DealsBanner(),
              const SizedBox(height: 24),

              // ── Shop by Category Section ─────────────────────────────────
              _SectionHeader(
                title: 'Shop by Category',
                onSeeAll: () => context.go('/explore'),
              ),
              const SizedBox(height: 12),
              const CategoryPills(),
              const SizedBox(height: 24),

              // ── Best Seller Product Section ──────────────────────────────
              _SectionHeader(
                title: 'Best Seller Product',
                onSeeAll: () => context.go('/explore'),
              ),
              const SizedBox(height: 12),

              // Product Grid / Loading / Error
              if (catalogue.isLoading && products.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.gold),
                  ),
                )
              else if (catalogue.errorMessage != null && products.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.textMedium),
                        const SizedBox(height: 8),
                        Text(
                          catalogue.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: AppColors.textMedium),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => ref.read(catalogueProvider.notifier).refresh(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E1A16),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayProducts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) {
                    final product = displayProducts[index];
                    return ProductCard(
                      product: product,
                      onTap: () => context.push('/product/${product.id}'),
                    );
                  },
                ),

              // Bottom breathing room for bottom navigation bar
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onSeeAll});

  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            'See all',
            style: AppTextStyles.labelGold.copyWith(
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
