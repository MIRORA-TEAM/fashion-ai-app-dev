import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../catalogue/providers/catalogue_provider.dart';

class CategoryPills extends ConsumerWidget {
  const CategoryPills({super.key});

  static const List<(String, IconData)> _categories = [
    ('All', Icons.grid_view_rounded),
    ('Shirt', Icons.checkroom_outlined),
    ('Jacket', Icons.layers_outlined),
    ('Dress', Icons.woman_outlined),
    ('Trouser', Icons.straighten_outlined),
    ('Kids wear', Icons.child_care_outlined),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = selectedCategory == cat.$1;

          return GestureDetector(
            onTap: () {
              ref.read(selectedCategoryProvider.notifier).state = cat.$1;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.goldButton : AppColors.cardLight,
                borderRadius: BorderRadius.circular(AppDimensions.chipRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    cat.$2,
                    size: 15,
                    color: isSelected ? Colors.white : AppColors.textDark,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cat.$1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
