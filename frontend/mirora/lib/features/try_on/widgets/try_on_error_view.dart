import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

/// Error state view for Virtual Try-On matching Frame 4 of the Figma design.
class TryOnErrorView extends StatelessWidget {
  const TryOnErrorView({
    super.key,
    required this.onTryAgain,
    required this.onChooseAnotherPhoto,
    required this.onContinueShopping,
    this.onSimulateDemo,
  });

  final VoidCallback onTryAgain;
  final VoidCallback onChooseAnotherPhoto;
  final VoidCallback onContinueShopping;
  final VoidCallback? onSimulateDemo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pagePaddingH * 1.5,
        vertical: 32,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),

          // ── Warning Icon Circle (Tan/Gold) ───────────────────────────
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFDCC8B0),
            ),
            child: const Center(
              child: Text(
                '!',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF8B6914),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Heading ──────────────────────────────────────────────────
          const Text(
            "We couldn't create the preview",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 10),

          // ── Explanation ──────────────────────────────────────────────
          Text(
            'The photo may be unclear or the service is busy. A full-body photo in good light works best.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMedium.withValues(alpha: 0.8),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 32),

          // ── "Try again" Button (Dark) ─────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: AppDimensions.buttonHeight,
            child: ElevatedButton(
              onPressed: onTryAgain,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1A16),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Try again',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── "Choose another photo" Button ────────────────────────────
          SizedBox(
            width: double.infinity,
            height: AppDimensions.buttonHeight,
            child: OutlinedButton(
              onPressed: onChooseAnotherPhoto,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.textDark,
                side: const BorderSide(color: Color(0xFFD0C0A8), width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Choose another photo',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          if (onSimulateDemo != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: TextButton.icon(
                onPressed: onSimulateDemo,
                icon: const Icon(Icons.auto_awesome, color: AppColors.gold, size: 18),
                label: const Text(
                  'Preview in Demo Simulation Mode',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.gold.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),

          // ── "Continue shopping" Link ─────────────────────────────────
          GestureDetector(
            onTap: onContinueShopping,
            child: const Text(
              'Continue shopping',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.gold,
              ),
            ),
          ),

          const Spacer(flex: 2),
        ],
      ),
    );
  }
}
