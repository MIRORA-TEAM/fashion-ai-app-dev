import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../services/api_client.dart';
import '../../../services/tryon_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../cart/providers/cart_provider.dart';
import '../../catalogue/providers/catalogue_provider.dart';

import '../providers/saved_try_on_provider.dart';

class TryOnResultScreen extends ConsumerStatefulWidget {
  const TryOnResultScreen({
    super.key,
    this.userImagePath,
    this.garmentImageUrl,
    this.garmentName,
    this.garmentPrice,
    this.garmentSize,
    this.resultBytes,
  });

  final String? userImagePath;
  final String? garmentImageUrl;
  final String? garmentName;
  final String? garmentPrice;
  final String? garmentSize;

  /// The AI-generated try-on image (from the backend).
  final Uint8List? resultBytes;

  @override
  ConsumerState<TryOnResultScreen> createState() => _TryOnResultScreenState();
}

class _TryOnResultScreenState extends ConsumerState<TryOnResultScreen> {
  double _zoomLevel = 1.0;
  bool _isSaved = false;
  bool _isSaving = false;
  String? _savedLookId;
  bool _fitCover = false;
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    // Use the image from the router if present, otherwise the one the
    // service just produced.
    _bytes = widget.resultBytes ?? LastTryOnResult.take();
    debugPrint('RESULT BYTES: ${_bytes?.length}');
    final savedList = ref.read(savedTryOnProvider);
    final existing = savedList
        .where((s) => s.garmentName == (widget.garmentName ?? ''))
        .firstOrNull;
    if (existing != null) {
      _isSaved = true;
      _savedLookId = existing.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.garmentName ?? 'Linen Shirt';
    final price = widget.garmentPrice ?? 'Rs. 4,500';
    final size = widget.garmentSize ?? 'Size M';

    return Scaffold(
      backgroundColor: AppColors.beige,
      // ── Dark Top Navigation Bar (Frame 3: "Your Preview") ──────────────
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: const Color(0xFF1E1A16),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Your Preview',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pagePaddingH,
          vertical: 14,
        ),
        child: Column(
          children: [
            // ── Floating Pill: "Estimated preview — fit may vary" ─────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.35),
                  width: 0.8,
                ),
              ),
              child: Text(
                'Estimated preview — fit may vary',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMedium.withValues(alpha: 0.9),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── AI Generated Preview Canvas ───────────────────────────────
            Container(
              height: 350,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFD6C8B4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFB8A995), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Preview image
                  Transform.scale(
                    scale: _zoomLevel,
                    child: _bytes != null
                        ? Image.memory(
                            _bytes!,
                            fit: _fitCover ? BoxFit.cover : BoxFit.contain,
                          )
                        : widget.garmentImageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: widget.garmentImageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, _) => const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.gold,
                              ),
                            ),
                          )
                        : (widget.userImagePath != null
                              ? Image.file(
                                  File(widget.userImagePath!),
                                  fit: BoxFit.cover,
                                )
                              : const Center(
                                  child: Text(
                                    'AI-generated preview',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                )),
                  ),

                  // Floating Tools Stack on right
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Column(
                      children: [
                        _CanvasToolButton(
                          icon: Icons.zoom_in_rounded,
                          onTap: () {
                            setState(() {
                              _zoomLevel = _zoomLevel == 1.0 ? 1.25 : 1.0;
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        _CanvasToolButton(
                          icon: Icons.crop_free_rounded,
                          onTap: () {
                            setState(() {
                              _fitCover = !_fitCover;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  _fitCover
                                      ? 'Full cover view'
                                      : 'Fit preview view',
                                ),
                                duration: const Duration(milliseconds: 600),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        _CanvasToolButton(
                          icon: Icons.sync_rounded,
                          onTap: () {
                            context.pop();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Garment Details Row (Name, Size, Price) ────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      size,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMedium.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── Save & Share Dual Buttons (Tan/Gold) ────────────────────────
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: ElevatedButton(
                      onPressed: _isSaving
                          ? null
                          : () async {
                              final auth = ref.read(authStateProvider);
                              if (!auth.isAuthenticated) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'Please log in to save looks.',
                                    ),
                                    backgroundColor: AppColors.error,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                context.push('/login');
                                return;
                              }
                              if (_isSaved) {
                                // Unsave
                                if (_savedLookId != null) {
                                  await ref
                                      .read(savedTryOnProvider.notifier)
                                      .remove(_savedLookId!);
                                }
                                setState(() {
                                  _isSaved = false;
                                  _savedLookId = null;
                                });
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Look unsaved'),
                                    backgroundColor: AppColors.goldButton,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              } else {
                                // Save
                                if (_bytes == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'No image to save. Please generate a try-on first.',
                                      ),
                                      backgroundColor: AppColors.error,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }
                                setState(() => _isSaving = true);
                                try {
                                  final savedItem = await ref
                                      .read(savedTryOnProvider.notifier)
                                      .saveLook(
                                        imageBytes: _bytes!,
                                        garmentName: title,
                                      );
                                  if (!context.mounted) return;
                                  setState(() {
                                    _isSaved = true;
                                    _isSaving = false;
                                    _savedLookId = savedItem.id;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Look saved to profile!'),
                                      backgroundColor: AppColors.goldButton,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                } on ApiException catch (e) {
                                  if (!context.mounted) return;
                                  setState(() => _isSaving = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(e.message),
                                      backgroundColor: AppColors.error,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                } catch (e) {
                                  if (!context.mounted) return;
                                  setState(() => _isSaving = false);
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
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDCC8B0),
                        foregroundColor: AppColors.textDark,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.textDark,
                              ),
                            )
                          : Text(
                              _isSaved ? 'Saved ✓' : 'Save',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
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
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Look link copied to share with friends!',
                            ),
                            backgroundColor: AppColors.goldButton,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDCC8B0),
                        foregroundColor: AppColors.textDark,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Share',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // ── Primary: "Add to cart" (Dark Button) ────────────────────────
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  final products = ref.read(productsProvider);
                  final matchingProduct = products.firstWhere(
                    (p) => p.name.toLowerCase() == title.toLowerCase(),
                    orElse: () => products.first,
                  );
                  ref
                      .read(cartProvider.notifier)
                      .addItem(
                        matchingProduct,
                        size:
                            widget.garmentSize?.replaceAll('Size ', '') ?? 'M',
                      );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$title added to cart!'),
                      backgroundColor: AppColors.goldButton,
                      behavior: SnackBarBehavior.floating,
                      action: SnackBarAction(
                        label: 'View Cart',
                        textColor: Colors.white,
                        onPressed: () => context.go('/cart'),
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E1A16), // Dark button
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.buttonRadius,
                    ),
                  ),
                ),
                child: const Text(
                  'Add to cart',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // ── Secondary: "See matching outfits" (Outlined) ───────────────
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                // Navigate to Matching Outfits screen for the garment being tried on
                onPressed: () => context.push('/matching-outfits/p3'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.textDark,
                  side: const BorderSide(color: Color(0xFFD0C0A8), width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.buttonRadius,
                    ),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'See matching outfits',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _CanvasToolButton extends StatelessWidget {
  const _CanvasToolButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1A16).withValues(alpha: 0.75),
          shape: BoxShape.circle,
        ),
        child: Center(child: Icon(icon, color: Colors.white, size: 16)),
      ),
    );
  }
}
