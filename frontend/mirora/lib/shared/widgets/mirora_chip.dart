import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';

/// Reusable filter/selector chip matching MIRORA's Figma design.
/// Used for: category filters, size selectors, style preferences, language
class MiroraChip extends StatelessWidget {
  const MiroraChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.leadingIcon,
    this.darkMode = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? leadingIcon;

  /// Set true for chips on the dark Explore screen
  final bool darkMode;

  @override
  Widget build(BuildContext context) {
    final selectedBg = AppColors.goldButton;
    final unselectedBg = darkMode
        ? AppColors.cardDark
        : AppColors.chipUnselected;
    final selectedTextColor = Colors.white;
    final unselectedTextColor = darkMode
        ? AppColors.textLight.withValues(alpha: 0.7)
        : AppColors.textDark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : unselectedBg,
          borderRadius: BorderRadius.circular(AppDimensions.chipRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              const Icon(Icons.check, size: 14, color: Colors.white),
              const SizedBox(width: 4),
            ] else if (leadingIcon != null) ...[
              Icon(
                leadingIcon,
                size: 14,
                color: isSelected ? selectedTextColor : unselectedTextColor,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: isSelected ? selectedTextColor : unselectedTextColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
