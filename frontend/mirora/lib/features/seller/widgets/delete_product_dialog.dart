import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';
import '../models/seller_product_model.dart';

/// Modal dialog matching the Figma screenshot: "Delete product"
class DeleteProductDialog extends StatelessWidget {
  const DeleteProductDialog({
    super.key,
    required this.product,
    required this.onConfirmDelete,
  });

  final SellerProduct product;
  final VoidCallback onConfirmDelete;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        decoration: BoxDecoration(
          color: const Color(0xFFEFE6D5), // Warm beige container from Figma
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Circular gold trash icon badge ─────────────────────────────
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFDDD0BA),
              ),
              child: const Center(
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFF8B6914),
                  size: 28,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Heading ────────────────────────────────────────────────────
            Text(
              'Delete this product ?',
              style: GoogleFonts.dmSans(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1C1208),
              ),
            ),
            const SizedBox(height: 16),

            // ── White product preview card ─────────────────────────────────
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: product.imageUrl.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: product.imageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              width: 50,
                              height: 50,
                              color: const Color(0xFFDDD2BE),
                            ),
                            errorWidget: (context, url, err) => Container(
                              width: 50,
                              height: 50,
                              color: const Color(0xFFDDD2BE),
                              child: const Icon(Icons.checkroom, color: AppColors.gold),
                            ),
                          )
                        : Image.file(
                            File(product.imageUrl),
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, err, st) => Container(
                              width: 50,
                              height: 50,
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
                          product.name,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1C1208),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          product.formattedPrice,
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF7A6B56),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Warning text ───────────────────────────────────────────────
            Text(
              '${product.name} will be removed from the\ncatalogue. You cannot undo this action.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                color: const Color(0xFF6B583E),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),

            // ── Action Buttons (Cancel | Delete) ───────────────────────────
            Row(
              children: [
                // Cancel Button
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1C1208),
                        side: const BorderSide(
                          color: Color(0xFFD4C4A8),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1C1208),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Delete Button
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onConfirmDelete();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B6914), // Gold/brown from screenshot
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Delete',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
