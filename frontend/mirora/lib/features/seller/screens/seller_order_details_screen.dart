import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../models/seller_order_model.dart';
import '../providers/seller_orders_provider.dart';

class SellerOrderDetailsScreen extends ConsumerWidget {
  const SellerOrderDetailsScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(sellerOrdersProvider);
    final order = orders.firstWhere(
      (o) => o.id == orderId || o.orderNumber == orderId,
      orElse: () => initialSellerOrders.first,
    );

    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        backgroundColor: AppColors.beige,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.chevron_left_rounded,
            color: Color(0xFF1C1208),
            size: 30,
          ),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Order ${order.orderNumber}',
          style: GoogleFonts.dmSans(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1C1208),
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: _OrderStatusBadge(status: order.status),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pagePaddingH,
          vertical: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Order Placed Date & Time Row ────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order Placed',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: const Color(0xFF1C1208),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${order.orderDate}   ${order.orderTime}',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: const Color(0xFF1C1208),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Customer Information Card ───────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEAE1D2), // Soft beige card from Figma
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer: ${order.customerName}',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1C1208),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 68,
                        child: Text(
                          'Address:',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: const Color(0xFF7A6B56),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          order.customerAddress,
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: const Color(0xFF1C1208),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      SizedBox(
                        width: 68,
                        child: Text(
                          'Phone:',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: const Color(0xFF7A6B56),
                          ),
                        ),
                      ),
                      Text(
                        order.customerPhone,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: const Color(0xFF1C1208),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── "Ordered Items (N)" Section ─────────────────────────────────
            Text(
              'Ordered Items (${order.items.length})',
              style: GoogleFonts.dmSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1C1208),
              ),
            ),
            const SizedBox(height: 10),

            // Ordered Items Cards
            ...order.items.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAE1D2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedNetworkImage(
                        imageUrl: item.imageUrl,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 52,
                          height: 52,
                          color: const Color(0xFFDDD2BE),
                        ),
                        errorWidget: (context, url, err) => Container(
                          width: 52,
                          height: 52,
                          color: const Color(0xFFDDD2BE),
                          child: const Icon(Icons.checkroom, color: AppColors.gold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1C1208),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                'Size: ${item.size}',
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: const Color(0xFF5C4A2A),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                'Qty: ${item.quantity}',
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: const Color(0xFF5C4A2A),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                item.formattedPrice,
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1C1208),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),

            // ── Pricing & Payment Summary Card ──────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEAE1D2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: const Color(0xFF5C4A2A),
                        ),
                      ),
                      Text(
                        order.formattedSubtotal,
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: const Color(0xFF1C1208),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Shipping',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: const Color(0xFF5C4A2A),
                        ),
                      ),
                      Text(
                        order.formattedShipping,
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: const Color(0xFF1C1208),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(color: Color(0xFFD4C4A8), height: 1),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1C1208),
                        ),
                      ),
                      Text(
                        order.formattedTotal,
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1C1208),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Payment Method: ${order.paymentMethod}',
                      style: GoogleFonts.dmSans(
                        fontSize: 10,
                        color: const Color(0xFF7A6B56),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Action Buttons (Confirm Order | Cancel Order) ───────────────
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(sellerOrdersProvider.notifier).confirmOrder(order.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Order ${order.orderNumber} confirmed & marked as Shipped'),
                      backgroundColor: AppColors.gold,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B6914),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Confirm Order',
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(sellerOrdersProvider.notifier).cancelOrder(order.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Order ${order.orderNumber} cancelled'),
                      backgroundColor: const Color(0xFF2D2520),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1C1208),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Cancel Order',
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1C1208),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 36),
          ],
        ),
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
