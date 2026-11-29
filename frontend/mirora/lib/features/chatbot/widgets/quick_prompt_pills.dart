import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Quick prompt suggestion pills below the chat card.
/// Matches Figma: "Evening look", "Add accessories", "Casual version"
class QuickPromptPills extends StatelessWidget {
  const QuickPromptPills({super.key, required this.onSelected});

  final ValueChanged<String> onSelected;

  static const List<String> _prompts = [
    'Evening look',
    'Add accessories',
    'Casual version',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _prompts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final prompt = _prompts[index];
          return GestureDetector(
            onTap: () => onSelected(prompt),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF3ECE0),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF9E8D77),
                  width: 1.1,
                ),
              ),
              child: Center(
                child: Text(
                  prompt,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
