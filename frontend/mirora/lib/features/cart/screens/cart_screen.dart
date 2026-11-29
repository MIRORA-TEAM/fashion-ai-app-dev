import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../services/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../../catalogue/providers/catalogue_provider.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Navigation Bar matching Figma ───────────────────────────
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
                        context.go('/home');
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
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: const Color(0xFFEFE6D5),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (ctx) => SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: const Icon(
                                    Icons.auto_awesome,
                                    color: AppColors.gold,
                                  ),
                                  title: const Text(
                                    'View Saved Try-Ons',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    context.push('/saved-try-ons');
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.headset_mic_outlined,
                                    color: AppColors.gold,
                                  ),
                                  title: const Text(
                                    'Help & Shopping FAQs',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    context.push('/help-support');
                                  },
                                ),
                                if (cartState.items.isNotEmpty)
                                  ListTile(
                                    leading: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppColors.error,
                                    ),
                                    title: const Text(
                                      'Clear Cart',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.error,
                                      ),
                                    ),
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      ref
                                          .read(cartProvider.notifier)
                                          .clearCart();
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── Screen Content: Loading / Error / Empty State vs Loaded Cart ──
            Expanded(
              child: cartState.isLoading && cartState.items.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.gold),
                    )
                  : cartState.errorMessage != null && cartState.items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              size: 48,
                              color: AppColors.textMedium,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              cartState.errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textMedium,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () =>
                                  ref.read(cartProvider.notifier).loadCart(),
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
                  : cartState.items.isEmpty
                  ? _EmptyCartView()
                  : _FilledCartView(cartState: cartState),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filled Cart View matching Figma ──────────────────────────────────────────

class _FilledCartView extends ConsumerWidget {
  const _FilledCartView({required this.cartState});
  final CartState cartState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pagePaddingH,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: "Your Cart" + "cart (N)"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Cart',
                    style: GoogleFonts.dmSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1C1208),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Your picks, beautifully considered',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: const Color(0xFF7A6B56),
                    ),
                  ),
                ],
              ),
              Text(
                'cart (${cartState.items.length})',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF7A6B56),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Items List
          ...cartState.items.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFE6D5), // Soft beige card
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD4C4A8), width: 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: item.product.imageUrl,
                      width: 66,
                      height: 66,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 66,
                        height: 66,
                        color: const Color(0xFFDDD2BE),
                      ),
                      errorWidget: (context, url, err) => Container(
                        width: 66,
                        height: 66,
                        color: const Color(0xFFDDD2BE),
                        child: const Icon(
                          Icons.checkroom,
                          color: AppColors.gold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Middle details + Actions
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.name,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1C1208),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Size: ${item.size}',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: const Color(0xFF7A6B56),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // "Try on with AI" Pill Button
                        GestureDetector(
                          onTap: () => context.push(
                            '/try-on?productId=${item.product.id}',
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2D6C3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Try on with AI',
                              style: GoogleFonts.dmSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF5C4A2A),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Stepper: + 1 -
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  try {
                                    await ref
                                        .read(cartProvider.notifier)
                                        .updateQuantity(
                                          item.id,
                                          item.quantity + 1,
                                        );
                                  } on ApiException catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(e.message),
                                        backgroundColor: AppColors.error,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.toString().replaceFirst(
                                            'Exception: ',
                                            '',
                                          ),
                                        ),
                                        backgroundColor: AppColors.error,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                                child: const Icon(
                                  Icons.add,
                                  size: 14,
                                  color: Color(0xFF1C1208),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text(
                                  '${item.quantity}',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1C1208),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  try {
                                    await ref
                                        .read(cartProvider.notifier)
                                        .updateQuantity(
                                          item.id,
                                          item.quantity - 1,
                                        );
                                  } on ApiException catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(e.message),
                                        backgroundColor: AppColors.error,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.toString().replaceFirst(
                                            'Exception: ',
                                            '',
                                          ),
                                        ),
                                        backgroundColor: AppColors.error,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                                child: const Icon(
                                  Icons.remove,
                                  size: 14,
                                  color: Color(0xFF1C1208),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Right: Price & Delete Icon
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.formattedTotalPrice,
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1C1208),
                        ),
                      ),
                      const SizedBox(height: 38),
                      GestureDetector(
                        onTap: () async {
                          try {
                            await ref
                                .read(cartProvider.notifier)
                                .removeItem(item.id);
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceFirst('Exception: ', ''),
                                ),
                                backgroundColor: AppColors.error,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: Color(0xFF8B6914),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),

          // Pricing Summary Box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE5DAC6),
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
                      cartState.formattedSubtotal,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1C1208),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delivery',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: const Color(0xFF5C4A2A),
                      ),
                    ),
                    Text(
                      'Rs. 350',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1C1208),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1C1208),
                      ),
                    ),
                    Text(
                      'Rs. ${(cartState.subtotal + 350).toInt()}',
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1C1208),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Trust text: "✓ Free returns within 7 days"
          Center(
            child: Text(
              '✓ Free returns within 7 days',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: const Color(0xFF7A6B56),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // "Proceed to Checkout" Button
          SizedBox(
            width: double.infinity,
            height: AppDimensions.buttonHeight,
            child: ElevatedButton(
              onPressed: () {
                final auth = ref.read(authStateProvider);
                if (!auth.isAuthenticated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please log in to proceed to checkout.'),
                      backgroundColor: AppColors.goldButton,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  context.push('/login');
                  return;
                }
                context.push('/cart/checkout');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B6914),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.buttonRadius,
                  ),
                ),
                elevation: 0,
              ),
              child: Text(
                'Proceed to Checkout',
                style: GoogleFonts.dmSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// ── Empty Cart View matching Figma ───────────────────────────────────────────

class _EmptyCartView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pagePaddingH,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: "Your Cart" + "cart (0)"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Cart',
                style: GoogleFonts.dmSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1C1208),
                ),
              ),
              Text(
                'cart (0)',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF7A6B56),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Center Graphic: Circle with "0"
          Center(
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFDDD0BA),
                  ),
                  child: Center(
                    child: Text(
                      '0',
                      style: GoogleFonts.dmSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF5C4A2A),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Nothing in your cart\nYet.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1C1208),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Browse the catalogue, or try something on\nwith AI to find pieces that suit you.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: const Color(0xFF7A6B56),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Your next look starts here',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF8B6914),
                  ),
                ),
                const SizedBox(height: 12),

                // "Start shopping"
                SizedBox(
                  width: 220,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () => context.go('/explore'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B6914),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      elevation: 0,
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
                const SizedBox(height: 10),

                // "Try on with AI"
                SizedBox(
                  width: 220,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () => context.push('/try-on'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE2D6C3),
                      foregroundColor: const Color(0xFF1C1208),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Try on with AI',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF5C4A2A),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // ── "Recommended for you" Section ────────────────────────────────
          Text(
            'Recommended for you',
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1C1208),
            ),
          ),
          const SizedBox(height: 12),

          // 2-Column Recommended Items Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.3,
            children: [
              _MiniProductCard(
                name: 'Linen Shirt',
                sizeInfo: 'Size: M',
                price: 'Rs. 4,500',
                imageUrl: 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=300&q=80',
                onTap: () {
                  ref
                      .read(cartProvider.notifier)
                      .addItem(mockProducts[2], size: 'M');
                },
              ),
              _MiniProductCard(
                name: 'Chino Trousers',
                sizeInfo: '32 size',
                price: 'Rs. 5,800',
                imageUrl: 'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=300&q=80',
                onTap: () {
                  ref
                      .read(cartProvider.notifier)
                      .addItem(mockProducts[4], size: '32');
                },
              ),
              _MiniProductCard(
                name: 'Floral Dress',
                sizeInfo: 'Size: M',
                price: 'Rs. 7,200',
                imageUrl: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=300&q=80',
                onTap: () {
                  ref
                      .read(cartProvider.notifier)
                      .addItem(mockProducts[3], size: 'M');
                },
              ),
              _MiniProductCard(
                name: 'Sun Midi',
                sizeInfo: 'Size: M',
                price: 'Rs. 4,200',
                imageUrl: 'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=300&q=80',
                onTap: () {
                  ref
                      .read(cartProvider.notifier)
                      .addItem(mockProducts[3], size: 'M');
                },
              ),
              _MiniProductCard(
                name: 'Denim Jacket',
                sizeInfo: 'Size: M',
                price: 'Rs. 9,500',
                imageUrl: 'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=300&q=80',
                onTap: () {
                  ref
                      .read(cartProvider.notifier)
                      .addItem(mockProducts[5], size: 'M');
                },
              ),
              _MiniProductCard(
                name: 'Boot Cut Jeans',
                sizeInfo: '32 size',
                price: 'Rs. 6,900',
                imageUrl: 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=300&q=80',
                onTap: () {
                  ref
                      .read(cartProvider.notifier)
                      .addItem(mockProducts[4], size: '32');
                },
              ),
            ],
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _MiniProductCard extends StatelessWidget {
  const _MiniProductCard({
    required this.name,
    required this.sizeInfo,
    required this.price,
    required this.imageUrl,
    required this.onTap,
  });

  final String name;
  final String sizeInfo;
  final String price;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFEFE6D5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 44,
                  height: 44,
                  color: const Color(0xFFDDD2BE),
                ),
                errorWidget: (context, url, err) => Container(
                  width: 44,
                  height: 44,
                  color: const Color(0xFFDDD2BE),
                  child: const Icon(
                    Icons.checkroom,
                    color: AppColors.gold,
                    size: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1C1208),
                    ),
                  ),
                  Text(
                    sizeInfo,
                    style: GoogleFonts.dmSans(
                      fontSize: 9,
                      color: const Color(0xFF7A6B56),
                    ),
                  ),
                  Text(
                    price,
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF5C4A2A),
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
