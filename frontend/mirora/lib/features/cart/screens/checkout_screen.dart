import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../services/api_client.dart';
import '../models/order_model.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../../profile/providers/address_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  // 0: Standard (Rs 350), 1: Express (Rs 750)
  int _selectedDelivery = 0;

  // 0: Credit / Debit Card, 1: Cash on Delivery, 2: Mobile Wallet
  int _selectedPayment = 0;

  bool _isSubmitting = false;

  final TextEditingController _promoController = TextEditingController(
    text: 'MIRORA15',
  );
  String? _appliedPromo = 'MIRORA15';
  double _promoDiscountRate = 0.15;
  String? _promoError;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final code = _promoController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    if (code == 'MIRORA15' || code == 'FASHION15') {
      setState(() {
        _appliedPromo = code;
        _promoDiscountRate = 0.15;
        _promoError = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo code "$code" (15% OFF) applied!'),
          backgroundColor: AppColors.goldButton,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (code == 'VIP20' || code == 'STYLIST20') {
      setState(() {
        _appliedPromo = code;
        _promoDiscountRate = 0.20;
        _promoError = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('VIP Promo code "$code" (20% OFF) applied!'),
          backgroundColor: AppColors.goldButton,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      setState(() {
        _promoError = 'Invalid code. Try "MIRORA15" or "VIP20"';
      });
    }
  }

  void _removePromo() {
    setState(() {
      _appliedPromo = null;
      _promoDiscountRate = 0.0;
      _promoError = null;
      _promoController.clear();
    });
  }

  void _showCheckoutOptions() {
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
              ListTile(
                leading: const Icon(
                  Icons.note_alt_outlined,
                  color: AppColors.gold,
                ),
                title: const Text(
                  'Add Order Note / Instructions',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showOrderNoteDialog();
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.headset_mic_outlined,
                  color: AppColors.gold,
                ),
                title: const Text(
                  'Need Help with Checkout?',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/help-support');
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.close_rounded,
                  color: AppColors.error,
                ),
                title: const Text(
                  'Cancel & Return to Cart',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  context.pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOrderNoteDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.beige,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Order Notes',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: const TextField(
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'e.g. Leave package by the porch, call before arrival...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Save Note',
              style: TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onPlaceOrder(
    List<OrderItemInfo> items,
    double subtotal,
    double deliveryFee,
    double total,
    String address,
  ) async {
    setState(() => _isSubmitting = true);

    final paymentName = switch (_selectedPayment) {
      0 => 'Credit / Debit Card',
      1 => 'Cash on Delivery',
      _ => 'Mobile Wallet',
    };

    try {
      final newOrder = await ref
          .read(customerOrdersProvider.notifier)
          .createOrder(address);
      if (!mounted) return;

      // Clear local cart since the backend already emptied the cart during order placement
      ref.read(cartProvider.notifier).clearLocal();

      setState(() => _isSubmitting = false);

      // Navigate to Order Placed screen
      context.push(
        '/order-placed',
        extra: {
          'orderNumber': newOrder.orderNumber,
          'itemsCount': newOrder.itemsCount,
          'deliveryDays': _selectedDelivery == 0
              ? '3-5 working days'
              : '1-2 working days',
          'paymentMethod': paymentName,
          'totalPaid': newOrder.formattedTotal,
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to place order: ${e.toString()}'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final deliveryAddress = ref.watch(defaultAddressProvider);

    // Build the items list: if cart has items use them, otherwise use fallback items matching Figma screenshot
    final List<OrderItemInfo> checkoutItems = cartState.items.isNotEmpty
        ? cartState.items
              .map(
                (item) => OrderItemInfo(
                  name: item.product.name,
                  size: item.size,
                  quantity: item.quantity,
                  price: item.product.price,
                  imageUrl: item.product.imageUrl,
                ),
              )
              .toList()
        : const [
            OrderItemInfo(
              name: 'Floral Dress',
              size: 'M',
              quantity: 1,
              price: 7200,
              imageUrl: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=400&q=80',
            ),
            OrderItemInfo(
              name: 'Sun Midi',
              size: 'M',
              quantity: 1,
              price: 4200,
              imageUrl: 'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=400&q=80',
            ),
          ];

    final double subtotal = checkoutItems.fold(
      0.0,
      (sum, item) => sum + (item.price * item.quantity),
    );
    final double deliveryFee = _selectedDelivery == 0 ? 350.0 : 750.0;
    final double discountRate = _promoDiscountRate;
    final double discount = subtotal * discountRate;
    final double grandTotal = (subtotal - discount) + deliveryFee;

    final String addressText = deliveryAddress != null
        ? '${deliveryAddress.fullName}\n${deliveryAddress.streetAddress}, ${deliveryAddress.city}\n${deliveryAddress.postalCode}'
        : 'S.M. Perera\n307/2 Pitipana North, Homagama\n00928';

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
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/cart');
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
                    icon: const Icon(
                      Icons.favorite_border_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => context.push('/profile/favorites'),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.more_horiz_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: _showCheckoutOptions,
                  ),
                ],
              ),
            ),

            // ── Main Scrollable Body ────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title: "Checkout"
                    Text(
                      'Checkout',
                      style: GoogleFonts.dmSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF221B12),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ── Stepper Header: [✔] Cart ── [2] Checkout ── [3] Done ─
                    _CheckoutStepper(),
                    const SizedBox(height: 20),

                    // ── Section 1: Delivery Address ─────────────────────────
                    Text(
                      'Delivery Address',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF221B12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAE1D2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF221B12),
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Home',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF221B12),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  addressText,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    height: 1.4,
                                    color: const Color(0xFF6B6051),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push('/add-address'),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                'Change',
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF8C6212),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ── Section 2: Delivery Options ─────────────────────────
                    Text(
                      'Delivery',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF221B12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Standard Card
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedDelivery = 0),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _selectedDelivery == 0
                                    ? const Color(0xFFEFE7D8)
                                    : const Color(0xFFEAE1D2),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _selectedDelivery == 0
                                      ? const Color(0xFF8C6212)
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Standard',
                                        style: GoogleFonts.dmSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF221B12),
                                        ),
                                      ),
                                      _RadioIcon(
                                        isSelected: _selectedDelivery == 0,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '2-4 days',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 11,
                                      color: const Color(0xFF7A7063),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rs 350',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF221B12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Express Card
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedDelivery = 1),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _selectedDelivery == 1
                                    ? const Color(0xFFEFE7D8)
                                    : const Color(0xFFEAE1D2),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _selectedDelivery == 1
                                      ? const Color(0xFF8C6212)
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Express',
                                        style: GoogleFonts.dmSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF221B12),
                                        ),
                                      ),
                                      _RadioIcon(
                                        isSelected: _selectedDelivery == 1,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Next Day',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 11,
                                      color: const Color(0xFF7A7063),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rs 750',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF221B12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // ── Section 3: Order Summary ────────────────────────────
                    Text(
                      'Order Summary',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF221B12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...checkoutItems.map(
                      (item) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAE1D2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 54,
                                height: 54,
                                child: CachedNetworkImage(
                                  imageUrl: item.imageUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      Container(color: const Color(0xFFD8C7B0)),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                        color: const Color(0xFFD8C7B0),
                                        child: const Icon(
                                          Icons.checkroom_outlined,
                                          size: 24,
                                          color: AppColors.gold,
                                        ),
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
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ── Section 4: Payment Method ───────────────────────────
                    Text(
                      'Payment Method',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF221B12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _PaymentOptionTile(
                      label: 'Credit /Debit Card',
                      isSelected: _selectedPayment == 0,
                      onTap: () => setState(() => _selectedPayment = 0),
                    ),
                    const SizedBox(height: 8),
                    _PaymentOptionTile(
                      label: 'Cash on Delivery',
                      isSelected: _selectedPayment == 1,
                      onTap: () => setState(() => _selectedPayment = 1),
                    ),
                    const SizedBox(height: 8),
                    _PaymentOptionTile(
                      label: 'Mobile Wallet',
                      isSelected: _selectedPayment == 2,
                      onTap: () => setState(() => _selectedPayment = 2),
                    ),
                    const SizedBox(height: 18),

                    // ── Promo / Coupon Code Section ─────────────────────────
                    Text(
                      'Promo Code',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF221B12),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFE7D8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _promoError != null
                              ? AppColors.error
                              : (_appliedPromo != null
                                    ? AppColors.gold
                                    : const Color(0xFFDCCFBC)),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            size: 20,
                            color: AppColors.gold,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _promoController,
                              style: GoogleFonts.dmSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF221B12),
                              ),
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                hintText: 'Enter code (e.g. MIRORA15)',
                                hintStyle: TextStyle(
                                  color: Color(0xFF9A8C7C),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          if (_appliedPromo != null)
                            GestureDetector(
                              onTap: _removePromo,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE2D6C0),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Remove',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF5A4B30),
                                  ),
                                ),
                              ),
                            )
                          else
                            GestureDetector(
                              onTap: _applyPromo,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7A5210),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Apply',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_promoError != null) ...[
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          _promoError!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),

                    // ── Section 5: Pricing Card ─────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAE1D2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          _PriceRow(
                            label: 'Subtotal',
                            value:
                                'Rs. ${subtotal.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}',
                          ),
                          const SizedBox(height: 8),
                          _PriceRow(
                            label: 'Delivery',
                            value: 'Rs. ${deliveryFee.toInt()}',
                          ),
                          if (discount > 0) ...[
                            const SizedBox(height: 8),
                            _PriceRow(
                              label:
                                  'Discount (${(_promoDiscountRate * 100).toInt()}% Off)',
                              value:
                                  '-Rs. ${discount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}',
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Total Row
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF221B12),
                            ),
                          ),
                          Text(
                            'Rs. ${grandTotal.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}',
                            style: GoogleFonts.dmSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF221B12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Place Order Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => _onPlaceOrder(
                                checkoutItems,
                                subtotal,
                                deliveryFee,
                                grandTotal,
                                addressText,
                              ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7A5210),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Place Order',
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stepper Component ────────────────────────────────────────────────────────

class _CheckoutStepper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Step 1: Cart (Checked)
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF221B12),
          ),
          child: const Icon(Icons.check, size: 12, color: Colors.white),
        ),
        const SizedBox(width: 4),
        Text(
          'Cart',
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: const Color(0xFF6B6051),
            decoration: TextDecoration.lineThrough,
          ),
        ),
        const SizedBox(width: 8),
        Container(width: 32, height: 1, color: const Color(0xFFC7BBA8)),
        const SizedBox(width: 8),

        // Step 2: Checkout (Active Gold)
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF8C6212),
          ),
          child: Center(
            child: Text(
              '2',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'Checkout',
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF8C6212),
          ),
        ),
        const SizedBox(width: 8),
        Container(width: 32, height: 1, color: const Color(0xFFC7BBA8)),
        const SizedBox(width: 8),

        // Step 3: Done (Upcoming)
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFC7BBA8),
          ),
          child: Center(
            child: Text(
              '3',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'Done',
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: const Color(0xFF8A7D6C),
          ),
        ),
      ],
    );
  }
}

// ── Radio Icon Widget ────────────────────────────────────────────────────────

class _RadioIcon extends StatelessWidget {
  const _RadioIcon({required this.isSelected});
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? const Color(0xFF8C6212) : const Color(0xFFA89A86),
          width: 1.5,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF8C6212),
                ),
              ),
            )
          : null,
    );
  }
}

// ── Payment Option Tile ──────────────────────────────────────────────────────

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEFE7D8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF8C6212)
                : const Color(0xFFDCCFBC),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: const Color(0xFF221B12),
              ),
            ),
            _RadioIcon(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}

// ── Price Row Component ──────────────────────────────────────────────────────

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: const Color(0xFF7A7063),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF221B12),
          ),
        ),
      ],
    );
  }
}
