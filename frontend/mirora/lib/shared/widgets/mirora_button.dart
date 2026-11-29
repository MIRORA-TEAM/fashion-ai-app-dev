import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';

/// Reusable MIRORA button widget.
///
/// Usage:
///   MiroraButton(label: 'Sign Up', onPressed: () {})
///   MiroraButton.outlined(label: 'Try it on', onPressed: () {})
class MiroraButton extends StatelessWidget {
  const MiroraButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.hasArrow = false,
    this.width = double.infinity,
  }) : isOutlined = false;

  /// Outlined / secondary button variant
  const MiroraButton.outlined({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.hasArrow = false,
    this.width = double.infinity,
  }) : isOutlined = true;

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool hasArrow;
  final double width;
  final bool isOutlined;

  @override
  Widget build(BuildContext context) {
    final content = isLoading
        ? SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: isOutlined ? AppColors.gold : Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: isOutlined
                    ? AppTextStyles.buttonText.copyWith(
                        color: AppColors.textDark,
                      )
                    : AppTextStyles.buttonText,
              ),
              if (hasArrow) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: isOutlined ? AppColors.textDark : Colors.white,
                ),
              ],
            ],
          );

    if (isOutlined) {
      return SizedBox(
        width: width,
        height: AppDimensions.buttonHeight,
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.textDark, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
            ),
          ),
          child: content,
        ),
      );
    }

    return SizedBox(
      width: width,
      height: AppDimensions.buttonHeight,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: content,
      ),
    );
  }
}
