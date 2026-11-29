import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../models/order_model.dart';
import '../providers/orders_provider.dart';

class CustomerOrdersScreen extends ConsumerWidget {
  const CustomerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allOrders = ref.watch(customerOrdersProvider);
    final activeFilter = ref.watch(customerOrdersFilterProvider);
    final filtered = ref.watch(filteredCustomerOrdersProvider);
    final isLoading = ref.watch(ordersLoadingProvider);
    final errorMessage = ref.watch(ordersErrorProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Navigation Bar ──────────────────────────────────────────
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
                          color: Colors.white,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.favorite_border_rounded,
                        color: Colors.white, size: 20),
                    onPressed: () => context.push('/profile/favorites'),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),

            // ── Main Body ──────────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row: "My Orders" + count badge
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimensions.pagePaddingH,
                      18,
                      AppDimensions.pagePaddingH,
                      10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'My Orders',
                          style: GoogleFonts.dmSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF221B12),
                          ),
                        ),
                        Text(
                          '${allOrders.length} Orders',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF8A7D6C),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Filter Tabs ─────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        AppDimensions.pagePaddingH, 0, AppDimensions.pagePaddingH, 12),
                    child: Row(
                      children: ['All', 'Active', 'Delivered', 'Cancelled']
                          .map(
                            (tab) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _FilterTab(
                                label: tab,
                                isSelected: activeFilter == tab,
                                onTap: () => ref
                                    .read(customerOrdersFilterProvider.notifier)
                                    .state = tab,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),

                  // ── Order Cards List ─────────────────────────────────────
                  Expanded(
                    child: isLoading && allOrders.isEmpty
                        ? const Center(
                            child: CircularProgressIndicator(color: AppColors.gold),
                          )
                        : errorMessage != null && allOrders.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.cloud_off_rounded, size: 48, color: AppColors.textMedium),
                                      const SizedBox(height: 12),
                                      Text(
                                        errorMessage,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(color: AppColors.textMedium),
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton(
                                        onPressed: () => ref.read(customerOrdersProvider.notifier).refreshOrders(),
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
                            : filtered.isEmpty
                                ? _EmptyState(filter: activeFilter)
                                : RefreshIndicator(
                                    onRefresh: () => ref.read(customerOrdersProvider.notifier).refreshOrders(),
                                    color: AppColors.gold,
                                    child: ListView.builder(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppDimensions.pagePaddingH,
                                        vertical: 4,
                                      ),
                                      itemCount: filtered.length,
                                      itemBuilder: (context, index) {
                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 14),
                                          child: _OrderCard(order: filtered[index]),
                                        );
                                      },
                                    ),
                                  ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filter Tab ───────────────────────────────────────────────────────────────

class _FilterTab extends StatelessWidget {
  const _FilterTab({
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7A5210) : const Color(0xFFEFE7D8),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF7A7063),
          ),
        ),
      ),
    );
  }
}

// ── Order Card ───────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final CustomerOrder order;

  Color _statusColor(CustomerOrderStatus s) {
    switch (s) {
      case CustomerOrderStatus.delivered:
        return const Color(0xFF2D9A6B);
      case CustomerOrderStatus.shipped:
        return const Color(0xFF1A73C2);
      case CustomerOrderStatus.processing:
        return const Color(0xFF8C6212);
      case CustomerOrderStatus.confirmed:
        return const Color(0xFF8C6212);
      case CustomerOrderStatus.cancelled:
        return const Color(0xFFB0413E);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/orders/${order.id}'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEAE1D2),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Row 1: Order Number + Status Pill ──────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderNumber,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF221B12),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: _statusColor(order.status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _statusColor(order.status).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    order.status.label,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _statusColor(order.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              order.placedDate,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: const Color(0xFF8A7D6C),
              ),
            ),
            const SizedBox(height: 12),

            // ── Row 2: Item Thumbnails + summary ───────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnails (up to 2)
                Row(
                  children: order.items
                      .take(2)
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 54,
                              height: 64,
                              child: CachedNetworkImage(
                                imageUrl: item.imageUrl,
                                fit: BoxFit.cover,
                                placeholder: (ctx, url) => Container(
                                    color: const Color(0xFFD8C7B0)),
                                errorWidget: (ctx, url, err) => Container(
                                  color: const Color(0xFFD8C7B0),
                                  child: const Icon(Icons.checkroom_outlined,
                                      size: 20, color: AppColors.gold),
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.itemsCount} item${order.itemsCount != 1 ? 's' : ''}',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF221B12),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.formattedTotal,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: const Color(0xFF7A7063),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Row 3: Progress Bar ──────────────────────────────────────
            _OrderProgressBar(step: order.progressStep),
            const SizedBox(height: 6),
            Text(
              order.statusMessage,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: const Color(0xFF8A7D6C),
              ),
            ),
            const SizedBox(height: 12),

            // ── Row 4: View Details Button ─────────────────────────────────
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => context.push('/orders/${order.id}'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7A5210),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'View Details',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 3-Segment Progress Bar ───────────────────────────────────────────────────

class _OrderProgressBar extends StatelessWidget {
  const _OrderProgressBar({required this.step});

  /// step 1 = Processing, 2 = Confirmed/Shipped, 3 = Delivered
  final int step;

  @override
  Widget build(BuildContext context) {
    // Map 4-step to 3-bar segments:
    // progressStep: 1 → 1 gold segment
    // progressStep: 2 → 2 gold segments (some 'Confirmed')
    // progressStep: 3 → 2 gold segments (Shipped)
    // progressStep: 4 → 3 gold segments (Delivered)
    final int goldSegments = step == 1
        ? 1
        : step == 2
            ? 2
            : step == 3
                ? 2
                : 3;

    return Row(
      children: List.generate(3, (i) {
        final bool filled = i < goldSegments;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.only(right: 4),
            height: 4,
            decoration: BoxDecoration(
              color: filled
                  ? const Color(0xFF8C6212)
                  : const Color(0xFFC7B89A),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

// ── Empty State ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});

  final String filter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 52,
              color: AppColors.gold,
            ),
            const SizedBox(height: 16),
            Text(
              filter == 'All'
                  ? 'No orders yet.'
                  : 'No $filter orders.',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF221B12),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your fashion journey is waiting.',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: const Color(0xFF8A7D6C),
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => context.go('/home'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF7A5210),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Start shopping',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
