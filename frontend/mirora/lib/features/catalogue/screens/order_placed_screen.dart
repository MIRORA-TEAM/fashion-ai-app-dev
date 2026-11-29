-import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class OrderPlacedScreen extends StatefulWidget {
  const OrderPlacedScreen({
    super.key,
    this.orderNumber = '#AV-2041',
    this.itemsCount = 2,
    this.deliveryDays = '3-5 working days',
    this.paymentMethod = 'Cash on delivery',
    this.totalPaid = 'Rs. 8,500',
  });

  final String orderNumber;
  final int itemsCount;
  final String deliveryDays;
  final String paymentMethod;
  final String totalPaid;

  @override
  State<OrderPlacedScreen> createState() => _OrderPlacedScreenState();
}

class _OrderPlacedScreenState extends State<OrderPlacedScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  // Delivery update choice: 0 = SMS + email, 1 = SMS only, 2 = email only
  int _notifChoice = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                    onPressed: () => context.go('/home'),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'THE Mirora',
                        style: TextStyle(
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

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),

                    // ── Animated checkmark badge ───────────────────────────
                    ScaleTransition(
                      scale: _scaleAnim,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFEAE1D2),
                          border: Border.all(
                            color: const Color(0xFFD4C4A8),
                            width: 6,
                          ),
                        ),
                        child: Center(
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF8C6212),
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── "Order placed" title ────────────────────────────────
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: Column(
                        children: [
                          Text(
                            'Order placed',
                            style: GoogleFonts.dmSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF221B12),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Thank you for shopping with\nus. We\'ll let you know as soon\nas it ships.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              height: 1.55,
                              color: const Color(0xFF7A7063),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Order Summary Card ──────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAE1D2),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          _OrderInfoRow(
                            label: 'Order number',
                            value: widget.orderNumber,
                            isNormal: true,
                          ),
                          const SizedBox(height: 10),
                          _OrderInfoRow(
                            label: 'Items',
                            value: '${widget.itemsCount}',
                            isNormal: true,
                          ),
                          const SizedBox(height: 10),
                          _OrderInfoRow(
                            label: 'Estimated delivery',
                            value: widget.deliveryDays,
                            isNormal: true,
                          ),
                          const SizedBox(height: 10),
                          _OrderInfoRow(
                            label: 'Delivery method',
                            value: widget.paymentMethod,
                            isNormal: true,
                          ),
                          const Divider(height: 20, color: Color(0xFFCDC0AB)),
                          _OrderInfoRow(
                            label: 'Total paid',
                            value: widget.totalPaid,
                            isNormal: false,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ── Delivery updates selector ───────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFE7D8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Delivery updates',
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF221B12),
                                ),
                              ),
                              _NotifBadge(
                                label: _notifLabel,
                                onTap: _cycleNotif,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'We\'ll send tracking details when your order ships.',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              color: const Color(0xFF9A8C7C),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ── "View order" button ─────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => context.go('/orders'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7A5210),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'View order',
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ── "Continue shopping" button ──────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => context.go('/home'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF221B12),
                          side: const BorderSide(
                            color: Color(0xFFC7B89A),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Continue shopping',
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF221B12),
                          ),
                        ),
                      ),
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

  String get _notifLabel {
    switch (_notifChoice) {
      case 0:
        return 'SMS + email ✓';
      case 1:
        return 'SMS only ✓';
      default:
        return 'Email only ✓';
    }
  }

  void _cycleNotif() {
    setState(() {
      _notifChoice = (_notifChoice + 1) % 3;
    });
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _OrderInfoRow extends StatelessWidget {
  const _OrderInfoRow({
    required this.label,
    required this.value,
    required this.isNormal,
  });

  final String label;
  final String value;
  final bool isNormal;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: isNormal ? 12 : 13,
            color: const Color(0xFF7A7063),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.dmSans(
            fontSize: isNormal ? 12 : 14,
            fontWeight: isNormal ? FontWeight.w600 : FontWeight.w800,
            color: const Color(0xFF221B12),
          ),
        ),
      ],
    );
  }
}

class _NotifBadge extends StatelessWidget {
  const _NotifBadge({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFD4C4A8),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF5A4B30),
          ),
        ),
      ),
    );
  }
}
