import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../models/seller_order_model.dart';
import '../providers/seller_orders_provider.dart';

class SellerOrdersScreen extends ConsumerWidget {
  const SellerOrdersScreen({super.key});

  static const List<String> _filters = [
    'All',
    'Pending',
    'Shipped',
    'Delivered',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayedOrders = ref.watch(filteredSellerOrdersProvider);
    final currentFilter = ref.watch(sellerOrdersFilterProvider);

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

            // ── Header: "Orders" + Notification Bell ───────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Orders',
                    style: GoogleFonts.dmSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1C1208),
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: Color(0xFF1C1208),
                          size: 22,
                        ),
                        onPressed: () => context.push('/notifications'),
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
                ],
              ),
            ),

            // ── Status Filter Pills (All | Pending | Shipped | Delivered) ───
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: _filters.map((filter) {
                  final isSelected = currentFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        ref.read(sellerOrdersFilterProvider.notifier).state =
                            filter;
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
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

            // ── Orders List ─────────────────────────────────────────────────
            Expanded(
              child: displayedOrders.isEmpty
                  ? Center(
                      child: Text(
                        'No orders found',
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
                      itemCount: displayedOrders.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final order = displayedOrders[index];
                        return _SellerOrderCard(
                          order: order,
                          onConfirm: () {
                            ref
                                .read(sellerOrdersProvider.notifier)
                                .confirmOrder(order.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Order ${order.orderNumber} confirmed & marked as shipped',
                                ),
                                backgroundColor: AppColors.gold,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          onDetails: () =>
                              context.push('/seller/orders/${order.id}'),
                        );
                      },
                    ),
            ),

            // ── Seller Navigation Bar ───────────────────────────────────────
            _SellerBottomNavBar(
              selectedIndex: 2, // 2 = Orders
              onTabSelected: (idx) {
                if (idx == 0) {
                  context.pushReplacement('/seller/dashboard');
                } else if (idx == 1) {
                  context.pushReplacement('/seller/products');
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

// ── Seller Order Item Card ───────────────────────────────────────────────────

class _SellerOrderCard extends StatelessWidget {
  const _SellerOrderCard({
    required this.order,
    required this.onConfirm,
    required this.onDetails,
  });

  final SellerOrder order;
  final VoidCallback onConfirm;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final isPending = order.status == OrderStatus.pending;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAE1D2), // Soft warm beige card from screenshot
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Order Number & Date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order.orderNumber,
                style: GoogleFonts.dmSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1C1208),
                ),
              ),
              Text(
                order.orderDate,
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: const Color(0xFF7A6B56),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Row 2: Customer Name & Status Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order.customerName,
                style: GoogleFonts.dmSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1C1208),
                ),
              ),
              _OrderStatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 6),

          // Row 3: Items Count
          Text(
            '${order.itemsCount} items',
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: const Color(0xFF5C4A2A),
            ),
          ),
          const SizedBox(height: 2),

          // Row 4: Order Total Price
          Text(
            order.formattedTotal,
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1C1208),
            ),
          ),
          const SizedBox(height: 14),

          // Action Buttons:
          // If pending: [Confirm] and [Details] side by side
          // If shipped or delivered: [Details] right-aligned
          if (isPending)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: ElevatedButton(
                      onPressed: onConfirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B6914),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Confirm',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: ElevatedButton(
                      onPressed: onDetails,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1C1208),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Details',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1C1208),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 140,
                height: 42,
                child: ElevatedButton(
                  onPressed: onDetails,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1C1208),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Details',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1C1208),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OrderStatusBadge extends StatelessWidget {
  const _OrderStatusBadge({required this.status});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case OrderStatus.pending:
        bgColor = const Color(0xFFF0F4C3);
        textColor = const Color(0xFF689F38);
        break;
      case OrderStatus.shipped:
        bgColor = const Color(0xFFD4E6E8);
        textColor = const Color(0xFF267278);
        break;
      case OrderStatus.delivered:
        bgColor = const Color(0xFFDCEDC8);
        textColor = const Color(0xFF2E7D32);
        break;
      case OrderStatus.cancelled:
        bgColor = const Color(0xFFFFCDD2);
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
