import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../models/seller_product_model.dart';
import '../providers/seller_products_provider.dart';

class SellerDashboardScreen extends ConsumerWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(sellerProductsProvider);
    final lowStockCount =
        products.where((p) => p.status == ProductStatus.lowStock).length;

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar: back arrow + THE Mirora ───────────────────────────
            Container(
              color: const Color(0xFF1E1A16),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded,
                        color: Colors.white, size: 28),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/profile');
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
                          color: AppColors.goldOnDark,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),
                  // Balance the back icon so title stays centred
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // ── Main Scrollable Dashboard Content ───────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: "Seller dashboard" + Bell & Avatar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Seller dashboard',
                          style: GoogleFonts.dmSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1C1208),
                          ),
                        ),
                        Row(
                          children: [
                            // Notification bell
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.notifications_none_rounded,
                                    color: Color(0xFF1C1208),
                                    size: 22,
                                  ),
                                  onPressed: () =>
                                      context.push('/notifications'),
                                ),
                                Positioned(
                                  top: 10,
                                  right: 12,
                                  child: Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFD4A017),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            // Seller Avatar
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.gold,
                                  width: 1.5,
                                ),
                                image: const DecorationImage(
                                  image: NetworkImage(
                                    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&q=80',
                                  ),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── 2x2 Metric Cards Grid ───────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            label: 'Total Revenue',
                            value: 'Rs. 142,800',
                            isLargeValue: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetricCard(
                            label: 'Active Orders',
                            value: '14',
                            isLargeValue: false,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            label: 'Low Stock',
                            value: '$lowStockCount',
                            isLargeValue: false,
                            valueColor: const Color(0xFF8B6914),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetricCard(
                            label: 'AI Try-on Views',
                            value: '284',
                            isLargeValue: false,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // ── Quick Action Buttons Row ────────────────────────────
                    Row(
                      children: [
                        // "+ Add Product"
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.add_rounded,
                            label: 'Add Product',
                            onTap: () => context.push('/seller/add-product'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // "Orders"
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.receipt_long_outlined,
                            label: 'Orders',
                            onTap: () => context.push('/seller/orders'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // "AI Insights"
                        Expanded(
                          child: _ActionButton(
                            icon: Icons.auto_awesome_rounded,
                            label: 'AI Insights',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'AI Insights: Linen Shirt has +48% try-on conversion this week!',
                                  ),
                                  backgroundColor: AppColors.gold,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Recent Orders Section ───────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Orders',
                          style: GoogleFonts.dmSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1C1208),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push('/seller/orders'),
                          child: Text(
                            'See all',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.gold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Order 1: #4582 Pending
                    _OrderCard(
                      orderId: '#4582',
                      status: 'Pending',
                      statusBgColor: const Color(0xFFEADBCE),
                      statusTextColor: const Color(0xFF8B6914),
                      buyer: 'Nadeesha',
                      itemsCount: 18,
                      orderValue: 'Rs. 2,000',
                    ),
                    const SizedBox(height: 10),

                    // Order 2: #4581 Shipped
                    _OrderCard(
                      orderId: '#4581',
                      status: 'Shipped',
                      statusBgColor: const Color(0xFFD4E6E8),
                      statusTextColor: const Color(0xFF267278),
                      buyer: 'Sanduni',
                      itemsCount: 23,
                      orderValue: 'Rs. 3,000',
                    ),
                    const SizedBox(height: 24),

                    // ── Low Stock Alerts & Inventory Section ────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Low Stock Alerts & Inventory',
                          style: GoogleFonts.dmSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1C1208),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push('/seller/inventory'),
                          child: Text(
                            'See all',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.gold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Alert 1: Linen Shirt
                    _LowStockAlertCard(
                      name: 'Linen Shirt',
                      leftCount: 2,
                      imageUrl:
                          'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=400&q=80',
                      onRestock: () =>
                          context.push('/seller/edit-product/sp_1'),
                    ),
                    const SizedBox(height: 10),

                    // Alert 2: Waist Cami Dress
                    _LowStockAlertCard(
                      name: 'Waist Cami Dress',
                      leftCount: 8,
                      imageUrl:
                          'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=400&q=80',
                      onRestock: () =>
                          context.push('/seller/edit-product/sp_4'),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // ── Seller Navigation Bar ───────────────────────────────────────
            _SellerBottomNavBar(
              selectedIndex: 0, // 0 = Dashboard
              onTabSelected: (idx) {
                if (idx == 1) {
                  context.pushReplacement('/seller/products');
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

// ── Metric Card Widget ───────────────────────────────────────────────────────

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    this.isLargeValue = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isLargeValue;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF7A6B56),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: isLargeValue ? 16 : 22,
              fontWeight: FontWeight.w800,
              color: valueColor ?? const Color(0xFF1C1208),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Action Button (Pill with Icon) ───────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF8B6914),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Dark Recent Order Card ───────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.orderId,
    required this.status,
    required this.statusBgColor,
    required this.statusTextColor,
    required this.buyer,
    required this.itemsCount,
    required this.orderValue,
  });

  final String orderId;
  final String status;
  final Color statusBgColor;
  final Color statusTextColor;
  final String buyer;
  final int itemsCount;
  final String orderValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF423A32), // Dark card from screenshot
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                orderId,
                style: GoogleFonts.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusTextColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Buyer: $buyer',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Items',
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                  Text(
                    '$itemsCount',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Order value',
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                  Text(
                    orderValue,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.goldOnDark,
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

// ── Dark Low Stock Alert Card ────────────────────────────────────────────────

class _LowStockAlertCard extends StatelessWidget {
  const _LowStockAlertCard({
    required this.name,
    required this.leftCount,
    required this.imageUrl,
    required this.onRestock,
  });

  final String name;
  final int leftCount;
  final String imageUrl;
  final VoidCallback onRestock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF423A32), // Dark card from screenshot
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 48,
                height: 48,
                color: const Color(0xFF5E5244),
              ),
              errorWidget: (context, url, err) => Container(
                width: 48,
                height: 48,
                color: const Color(0xFF5E5244),
                child: const Icon(Icons.checkroom, color: AppColors.goldOnDark),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$leftCount Left in stock',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onRestock,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                'Restock',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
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
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w400,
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
