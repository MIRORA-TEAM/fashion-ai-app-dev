import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../models/order_model.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key, required this.order});

  final CustomerOrder order;

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _progressAnim;

  static const List<_TrackingEvent> _events = [
    _TrackingEvent(
      title: 'Order Placed',
      subtitle: 'Your order has been confirmed.',
      icon: Icons.check_circle_outline_rounded,
      time: 'Oct 12, 2026  09:14 AM',
    ),
    _TrackingEvent(
      title: 'Processing',
      subtitle: 'Seller is preparing your items.',
      icon: Icons.inventory_2_outlined,
      time: 'Oct 12, 2026  11:30 AM',
    ),
    _TrackingEvent(
      title: 'Dispatched',
      subtitle: 'Package handed to courier.',
      icon: Icons.local_shipping_outlined,
      time: 'Oct 13, 2026  08:00 AM',
    ),
    _TrackingEvent(
      title: 'In Transit',
      subtitle: 'Package is on its way to you.',
      icon: Icons.directions_transit_outlined,
      time: 'Oct 14, 2026  02:15 PM',
    ),
    _TrackingEvent(
      title: 'Delivered',
      subtitle: 'Package delivered successfully.',
      icon: Icons.home_outlined,
      time: null,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _progressAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  /// Map order progressStep (1–4) to how many events are "done"
  int get _doneSoFar {
    return switch (widget.order.progressStep) {
      1 => 2, // Placed + Processing
      2 => 3, // + Dispatched
      3 => 4, // + In Transit
      _ => 5, // All done
    };
  }

  @override
  Widget build(BuildContext context) {
    final doneSoFar = _doneSoFar;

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
        title: Text(
          'Track Order',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pagePaddingH,
          vertical: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Order info card ──────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1A16),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.order.orderNumber,
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.goldOnDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Placed ${widget.order.placedDate}',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.order.itemsCount} item${widget.order.itemsCount != 1 ? 's' : ''}  •  ${widget.order.deliveryMethod}',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(widget.order.status)
                          .withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _statusColor(widget.order.status)
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      widget.order.status.label,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _statusColor(widget.order.status),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Delivery address card ────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFE6D5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.gold,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Delivering to',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMedium,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.order.recipientName} — ${widget.order.recipientAddress}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Timeline ─────────────────────────────────────────────────
            Text(
              'TRACKING TIMELINE',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppColors.textMedium,
              ),
            ),
            const SizedBox(height: 14),

            AnimatedBuilder(
              animation: _progressAnim,
              builder: (context, _) {
                return Column(
                  children: List.generate(_events.length, (i) {
                    final isCurrent =
                        i == doneSoFar - 1 && doneSoFar < _events.length;
                    final isLast = i == _events.length - 1;
                    final event = _events[i];

                    // Animate filling
                    final filled = i < (doneSoFar * _progressAnim.value).ceil();

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Left column: circle + line ──────────────────
                        SizedBox(
                          width: 32,
                          child: Column(
                            children: [
                              // Circle
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: filled
                                      ? AppColors.gold
                                      : const Color(0xFFD4C4A8),
                                ),
                                child: Icon(
                                  filled
                                      ? (isCurrent
                                            ? Icons.radio_button_checked
                                            : event.icon)
                                      : Icons.radio_button_unchecked,
                                  color: filled
                                      ? Colors.white
                                      : const Color(0xFFA89A86),
                                  size: 14,
                                ),
                              ),
                              // Connector line
                              if (!isLast)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 400),
                                  width: 2,
                                  height: 56,
                                  color: filled
                                      ? AppColors.gold
                                      : const Color(0xFFD4C4A8),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),

                        // ── Right column: text ──────────────────────────
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: 4,
                              bottom: isLast ? 0 : 44,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: filled
                                        ? AppColors.textDark
                                        : AppColors.textMedium,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  event.subtitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMedium,
                                  ),
                                ),
                                if (event.time != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    event.time!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.gold,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                );
              },
            ),
            const SizedBox(height: 24),

            // ── Need help banner ─────────────────────────────────────────
            GestureDetector(
              onTap: () => context.push('/help-support'),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFE6D5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.headset_mic_outlined,
                      color: AppColors.gold,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Need help with this order?',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            'Contact our support team',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.textMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Color _statusColor(CustomerOrderStatus s) {
    return switch (s) {
      CustomerOrderStatus.delivered => const Color(0xFF2D9A6B),
      CustomerOrderStatus.shipped => const Color(0xFF1A73C2),
      CustomerOrderStatus.processing ||
      CustomerOrderStatus.confirmed => const Color(0xFF8C6212),
      CustomerOrderStatus.cancelled => const Color(0xFFB0413E),
    };
  }
}

class _TrackingEvent {
  const _TrackingEvent({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.time,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? time;
}
