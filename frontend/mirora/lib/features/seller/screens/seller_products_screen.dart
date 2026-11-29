import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../models/seller_product_model.dart';
import '../providers/seller_products_provider.dart';
import '../widgets/delete_product_dialog.dart';

class SellerProductsScreen extends ConsumerStatefulWidget {
  const SellerProductsScreen({super.key});

  @override
  ConsumerState<SellerProductsScreen> createState() =>
      _SellerProductsScreenState();
}

class _SellerProductsScreenState extends ConsumerState<SellerProductsScreen> {
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _statusFilters = [
    'All',
    'Active',
    'Low Stock',
    'Out of Stock',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDeleteDialog(SellerProduct product) {
    showDialog(
      context: context,
      builder: (context) => DeleteProductDialog(
        product: product,
        onConfirmDelete: () {
          ref.read(sellerProductsProvider.notifier).deleteProduct(product.id);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${product.name} deleted'),
              backgroundColor: const Color(0xFF2D2520),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedProducts = ref.watch(filteredSellerProductsProvider);
    final currentStatusFilter = ref.watch(sellerStatusFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Nav Bar ─────────────────────────────────────────────────
            Container(
              color: const Color(0xFF1E1A16),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/seller/dashboard');
                      }
                    },
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'THE Mirora',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // ── Header: "Products" + "+ Add Product" ──────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Products',
                    style: GoogleFonts.dmSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1C1208),
                    ),
                  ),
                  // "+ Add Product" Button
                  GestureDetector(
                    onTap: () => context.push('/seller/add-product'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF8B6914),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.add_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Add Product',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Search Bar + Filter Button ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          ref.read(sellerSearchQueryProvider.notifier).state =
                              val;
                        },
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: const Color(0xFF1C1208),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search Product by......',
                          hintStyle: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: const Color(0xFFA89880),
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: Color(0xFF7A6B56),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Filter Button
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B6914),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Status Filter Chips (All | Active | Low Stock | Out of Stock) ─
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: _statusFilters.map((filter) {
                  final isSelected = currentStatusFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        ref.read(sellerStatusFilterProvider.notifier).state =
                            filter;
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF8B6914)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          filter,
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF1C1208),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // ── Products List ───────────────────────────────────────────────
            Expanded(
              child: displayedProducts.isEmpty
                  ? Center(
                      child: Text(
                        'No products matching filter',
                        style: GoogleFonts.dmSans(
                          color: const Color(0xFF7A6B56),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.pagePaddingH,
                        vertical: 4,
                      ),
                      itemCount: displayedProducts.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final product = displayedProducts[index];
                        return _SellerProductCard(
                          product: product,
                          onEdit: () => context.push(
                            '/seller/edit-product/${product.id}',
                          ),
                          onDelete: () => _showDeleteDialog(product),
                        );
                      },
                    ),
            ),

            // ── Seller Bottom Navigation Bar ────────────────────────────────
            _SellerBottomNavBar(
              selectedIndex: 1, // 1 = Products
              onTabSelected: (idx) {
                if (idx == 0) {
                  context.pushReplacement('/seller/dashboard');
                } else if (idx == 2) {
                  context.pushReplacement('/seller/orders');
                } else if (idx == 3) {
                  context.pushReplacement('/seller/inventory');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Seller Product Item Card matching Figma ──────────────────────────────────

class _SellerProductCard extends StatelessWidget {
  const _SellerProductCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final SellerProduct product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(
          0xFFEAE1D2,
        ), // Soft warm beige card from Figma screenshot
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: product.imageUrl.startsWith('http')
                ? CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    width: 58,
                    height: 58,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 58,
                      height: 58,
                      color: const Color(0xFFDDD2BE),
                    ),
                    errorWidget: (context, url, err) => Container(
                      width: 58,
                      height: 58,
                      color: const Color(0xFFDDD2BE),
                      child: const Icon(Icons.checkroom, color: AppColors.gold),
                    ),
                  )
                : Image.file(
                    File(product.imageUrl),
                    width: 58,
                    height: 58,
                    fit: BoxFit.cover,
                    errorBuilder: (context, err, st) => Container(
                      width: 58,
                      height: 58,
                      color: const Color(0xFFDDD2BE),
                      child: const Icon(Icons.checkroom, color: AppColors.gold),
                    ),
                  ),
          ),
          const SizedBox(width: 14),

          // Details (Name, Price, Qty)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1C1208),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  product.formattedPrice,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF5C4A2A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Qty: ${product.quantity}',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: const Color(0xFF7A6B56),
                  ),
                ),
              ],
            ),
          ),

          // Status Badge + Action Icons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StatusBadge(status: product.status),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: onEdit,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.edit_outlined,
                        color: Color(0xFF8B6914),
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  GestureDetector(
                    onTap: onDelete,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFF8B6914),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Status Pill Badge matching Figma ─────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final ProductStatus status;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case ProductStatus.active:
        bgColor = const Color(0xFFDCEDC8); // Soft green
        textColor = const Color(0xFF2E7D32);
        break;
      case ProductStatus.lowStock:
        bgColor = const Color(0xFFF0F4C3); // Soft yellow/lime
        textColor = const Color(0xFF689F38);
        break;
      case ProductStatus.outOfStock:
        bgColor = const Color(0xFFFFCDD2); // Soft red/pink
        textColor = const Color(0xFFC62828);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: GoogleFonts.dmSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

// ── Shared Seller Navigation Bar ─────────────────────────────────────────────

class _SellerBottomNavBar extends StatelessWidget {
  const _SellerBottomNavBar({
    required this.selectedIndex,
    required this.onTabSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    const items = [
      ('Dashboard', Icons.grid_view_outlined),
      ('Products', Icons.widgets_outlined),
      ('Orders', Icons.receipt_long_outlined),
      ('Inventory', Icons.store_outlined),
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: List.generate(items.length, (idx) {
          final isSelected = selectedIndex == idx;
          final color = isSelected
              ? AppColors.goldOnDark
              : Colors.white.withValues(alpha: 0.45);

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTabSelected(idx),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(items[idx].$2, color: color, size: 22),
                  const SizedBox(height: 3),
                  Text(
                    items[idx].$1,
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
