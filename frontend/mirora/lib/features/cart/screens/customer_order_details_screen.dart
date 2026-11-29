import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../services/order_service.dart';
import '../models/order_model.dart';
import '../providers/orders_provider.dart';

final singleOrderProvider = FutureProvider.autoDispose.family<CustomerOrder, String>((ref, id) async {
  final orders = ref.watch(customerOrdersProvider);
  final match = orders.where((o) => o.id == id).firstOrNull;
  if (match != null) return match;
  return ref.watch(orderServiceProvider).getOrderById(id);
});

class CustomerOrderDetailsScreen extends ConsumerWidget {
  const CustomerOrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncOrder = ref.watch(singleOrderProvider(orderId));
    final orders = ref.watch(customerOrdersProvider);
    final CustomerOrder? order =
        asyncOrder.valueOrNull ?? orders.where((o) => o.id == orderId).firstOrNull;

    if (asyncOrder.isLoading && order == null) {
      return Scaffold(
        backgroundColor: AppColors.beige,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(onBack: () {
                if (context.canPop()) { context.pop(); }
                else { context.go('/orders'); }
              }),
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.gold),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (order == null) {
      return Scaffold(
        backgroundColor: AppColors.beige,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(onBack: () {
                if (context.canPop()) { context.pop(); }
                else { context.go('/orders'); }
              }),
              const Expanded(
                child: Center(
                  child: Text(
                    'Order not found.',
                    style: TextStyle(color: AppColors.textMedium),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Navigation Bar ──────────────────────────────────────────
            _TopBar(onBack: () {
              if (context.canPop()) { context.pop(); }
              else { context.go('/orders'); }
            }),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header: Order Number + Status Pill ─────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order ${order.orderNumber}',
                              style: GoogleFonts.dmSans(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF221B12),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Placed ${order.placedDate}',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                color: const Color(0xFF8A7D6C),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _statusColor(order.status)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _statusColor(order.status)
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            order.status.label,
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _statusColor(order.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── 4-Step Stepper Card ─────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAE1D2),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: _OrderStepper(currentStep: order.progressStep),
                    ),
                    const SizedBox(height: 16),

                    // ── Ordered Items ───────────────────────────────────────
                    Text(
                      'Ordered Items',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF221B12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...order.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _OrderItemCard(item: item),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ── Shipping & Payment Info ─────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFE7D8),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          _InfoRow(
                              label: 'Deliver to',
                              value:
                                  '${order.recipientName}\n${order.recipientAddress}'),
                          const SizedBox(height: 10),
                          _InfoRow(
                              label: 'Payment', value: order.paymentMethod),
                          const SizedBox(height: 10),
                          _InfoRow(
                              label: 'Delivery', value: order.deliveryMethod),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Pricing Breakdown ───────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAE1D2),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          _PricingRow(
                              label: 'Subtotal',
                              value: order.formattedSubtotal),
                          const SizedBox(height: 8),
                          _PricingRow(
                              label: 'Delivery',
                              value: order.formattedDeliveryFee),
                          const Divider(height: 16, color: Color(0xFFCDC0AB)),
                          _PricingRow(
                            label: 'Total',
                            value: order.formattedTotal,
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Action Buttons ──────────────────────────────────────
                    _ActionButton(
                      label: 'Contact seller',
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: const Color(0xFFEFE6D5),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: (ctx) => SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.storefront_outlined, color: AppColors.gold, size: 24),
                                        const SizedBox(width: 10),
                                        Text(
                                          'Contact Seller (MIRORA Studio)',
                                          style: GoogleFonts.dmSans(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Divider(color: AppColors.divider),
                                  ListTile(
                                    leading: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.gold),
                                    title: const Text('Send Message via App Chat',
                                        style: TextStyle(fontWeight: FontWeight.w600)),
                                    subtitle: const Text('Direct styling & sizing queries'),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      context.push('/chat');
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.phone_outlined, color: AppColors.gold),
                                    title: const Text('Call Seller Hotline',
                                        style: TextStyle(fontWeight: FontWeight.w600)),
                                    subtitle: const Text('+94 77 123 4567'),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Calling seller +94 77 123 4567...'),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.email_outlined, color: AppColors.gold),
                                    title: const Text('Email Seller',
                                        style: TextStyle(fontWeight: FontWeight.w600)),
                                    subtitle: const Text('orders@mirorafashion.lk'),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Opening mail to orders@mirorafashion.lk'),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      bgColor: const Color(0xFFEFE7D8),
                      textColor: const Color(0xFF221B12),
                    ),
                    const SizedBox(height: 10),
                    _ActionButton(
                      label: 'Need Help?',
                      onTap: () => context.push('/help-support'),
                      bgColor: const Color(0xFFEFE7D8),
                      textColor: const Color(0xFF221B12),
                    ),
                    const SizedBox(height: 10),
                    _ActionButton(
                      label: 'Track Order',
                      onTap: () => context.push('/track-order/${order.id}'),
                      bgColor: const Color(0xFF221B12),
                      textColor: Colors.white,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(CustomerOrderStatus s) {
    switch (s) {
      case CustomerOrderStatus.delivered:
        return const Color(0xFF2D9A6B);
      case CustomerOrderStatus.shipped:
        return const Color(0xFF1A73C2);
      case CustomerOrderStatus.processing:
      case CustomerOrderStatus.confirmed:
        return const Color(0xFF8C6212);
      case CustomerOrderStatus.cancelled:
        return const Color(0xFFB0413E);
    }
  }
}

// ── Top Navigation Bar ───────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1A16),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded,
                color: Colors.white, size: 28),
            onPressed: onBack,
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
    );
  }
}

// ── 4-Step Stepper ───────────────────────────────────────────────────────────

class _OrderStepper extends StatelessWidget {
  const _OrderStepper({required this.currentStep});

  /// 1=Placed, 2=Confirmed, 3=Shipped, 4=Delivered
  final int currentStep;

  static const List<String> _labels = [
    'Placed',
    'Confirmed',
    'Shipped',
    'Delivered',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_labels.length * 2 - 1, (index) {
        if (index.isOdd) {
          // Connector line
          final int stepBefore = (index ~/ 2) + 1; // 1-indexed step before this line
          final bool filled = currentStep > stepBefore;
          return Expanded(
            child: Container(
              height: 2,
              color: filled
                  ? const Color(0xFF8C6212)
                  : const Color(0xFFC7B89A),
            ),
          );
        } else {
          // Circle + label
          final int step = (index ~/ 2) + 1;
          final bool done = currentStep >= step;
          return Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? const Color(0xFF7A5210)
                      : const Color(0xFFC7B89A),
                  border: Border.all(
                    color: done
                        ? const Color(0xFF7A5210)
                        : const Color(0xFFC7B89A),
                    width: 2,
                  ),
                ),
                child: done
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 14)
                    : null,
              ),
              const SizedBox(height: 4),
              Text(
                _labels[index ~/ 2],
                style: GoogleFonts.dmSans(
                  fontSize: 9,
                  fontWeight: done ? FontWeight.w700 : FontWeight.w400,
                  color: done
                      ? const Color(0xFF221B12)
                      : const Color(0xFF8A7D6C),
                ),
              ),
            ],
          );
        }
      }),
    );
  }
}

// ── Order Item Card ──────────────────────────────────────────────────────────

class _OrderItemCard extends StatelessWidget {
  const _OrderItemCard({required this.item});

  final OrderItemInfo item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFE7D8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 54,
              height: 64,
              child: CachedNetworkImage(
                imageUrl: item.imageUrl,
                fit: BoxFit.cover,
                placeholder: (ctx, url) =>
                    Container(color: const Color(0xFFD8C7B0)),
                errorWidget: (ctx, url, err) => Container(
                  color: const Color(0xFFD8C7B0),
                  child: const Icon(Icons.checkroom_outlined,
                      size: 22, color: AppColors.gold),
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
                  item.name,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF221B12),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Size: ${item.size}',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: const Color(0xFF7A7063),
                  ),
                ),
                Text(
                  'Qty: ${item.quantity}',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: const Color(0xFF7A7063),
                  ),
                ),
              ],
            ),
          ),
          Text(
            item.formattedPrice,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF221B12),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Info Row ─────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: const Color(0xFF7A7063),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF221B12),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Pricing Row ──────────────────────────────────────────────────────────────

class _PricingRow extends StatelessWidget {
  const _PricingRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: isBold ? 14 : 12,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
            color: isBold ? const Color(0xFF221B12) : const Color(0xFF7A7063),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.dmSans(
            fontSize: isBold ? 14 : 12,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: const Color(0xFF221B12),
          ),
        ),
      ],
    );
  }
}

// ── Action Button ────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.onTap,
    required this.bgColor,
    required this.textColor,
  });

  final String label;
  final VoidCallback onTap;
  final Color bgColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: textColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
