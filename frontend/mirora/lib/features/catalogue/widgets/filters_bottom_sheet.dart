import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/mirora_button.dart';
import '../providers/catalogue_provider.dart';

class FiltersBottomSheet extends ConsumerStatefulWidget {
  const FiltersBottomSheet({super.key});

  @override
  ConsumerState<FiltersBottomSheet> createState() => _FiltersBottomSheetState();
}

class _FiltersBottomSheetState extends ConsumerState<FiltersBottomSheet> {
  String _selectedCategory = 'Shirts';
  String _selectedSize = 'M';
  int _selectedColorIndex = 0;
  RangeValues _priceRange = const RangeValues(1000, 15000);
  String _selectedStyle = 'Casual';
  String _selectedFabric = 'Linen';
  String _selectedSort = 'Newest';

  static const List<String> _categories = [
    'Shirts',
    'Dresses',
    'Trousers',
    'Tops',
  ];
  static const List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL', '2XL', '3XL'];
  static const List<Color> _colors = [
    Color(0xFF1C1208), // Black
    Color(0xFF1E3A8A), // Navy
    Color(0xFF2E7D32), // Green
    Color(0xFFE8DCC8), // Cream
    Colors.white, // White
  ];
  static const List<String> _styles = [
    'Casual',
    'Formal',
    'Party Wear',
    'Office Wear',
  ];
  static const List<String> _fabrics = ['Cotton', 'Linen', 'Denim'];
  static const List<String> _sortOptions = [
    'Newest',
    'Price: low',
    'Price: high',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: AppColors.beige,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filters',
                  style: AppTextStyles.headlineMedium.copyWith(fontSize: 20),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textDark),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(color: AppColors.divider),
            const SizedBox(height: 12),

            // Category
            _FilterSection(
              title: 'Category',
              icon: Icons.checkroom_outlined,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((c) {
                  final isSelected = _selectedCategory == c;
                  return _FilterChip(
                    label: c,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedCategory = c),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Size
            _FilterSection(
              title: 'Size',
              icon: Icons.straighten_outlined,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _sizes.map((s) {
                  final isSelected = _selectedSize == s;
                  return _FilterChip(
                    label: s,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedSize = s),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Color
            _FilterSection(
              title: 'Color',
              icon: Icons.palette_outlined,
              child: Row(
                children: List.generate(_colors.length, (index) {
                  final color = _colors[index];
                  final isSelected = _selectedColorIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColorIndex = index),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.gold
                              : AppColors.divider,
                          width: isSelected ? 2.5 : 1,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),

            // Price Range
            _FilterSection(
              title: 'Price Range',
              icon: Icons.attach_money_rounded,
              child: Column(
                children: [
                  RangeSlider(
                    values: _priceRange,
                    min: 1000,
                    max: 20000,
                    divisions: 19,
                    activeColor: AppColors.gold,
                    inactiveColor: AppColors.chipUnselected,
                    onChanged: (vals) => setState(() => _priceRange = vals),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rs. ${_priceRange.start.toInt()}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMedium,
                        ),
                      ),
                      Text(
                        'Rs. ${_priceRange.end.toInt()}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Style
            _FilterSection(
              title: 'Style',
              icon: Icons.star_outline_rounded,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _styles.map((s) {
                  final isSelected = _selectedStyle == s;
                  return _FilterChip(
                    label: s,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedStyle = s),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Fabric
            _FilterSection(
              title: 'Fabric',
              icon: Icons.texture_rounded,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _fabrics.map((f) {
                  final isSelected = _selectedFabric == f;
                  return _FilterChip(
                    label: f,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedFabric = f),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Sort by
            _FilterSection(
              title: 'Sort by',
              icon: Icons.sort_rounded,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _sortOptions.map((so) {
                  final isSelected = _selectedSort == so;
                  return _FilterChip(
                    label: so,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedSort = so),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: MiroraButton.outlined(
                    label: 'Reset',
                    onPressed: () {
                      setState(() {
                        _selectedCategory = 'Shirts';
                        _selectedSize = 'M';
                        _selectedColorIndex = 0;
                        _priceRange = const RangeValues(1000, 15000);
                        _selectedStyle = 'Casual';
                        _selectedFabric = 'Linen';
                        _selectedSort = 'Newest';
                      });
                      ref.read(selectedCategoryProvider.notifier).state = 'All';
                      ref.read(selectedStyleProvider.notifier).state = null;
                      ref.read(selectedFabricProvider.notifier).state = null;
                      ref.read(minPriceFilterProvider.notifier).state = null;
                      ref.read(maxPriceFilterProvider.notifier).state = null;
                    },
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: MiroraButton(
                    label: 'Apply',
                    onPressed: () {
                      ref.read(selectedCategoryProvider.notifier).state =
                          _selectedCategory;
                      ref.read(selectedStyleProvider.notifier).state =
                          _selectedStyle;
                      ref.read(selectedFabricProvider.notifier).state =
                          _selectedFabric;
                      ref.read(minPriceFilterProvider.notifier).state =
                          _priceRange.start;
                      ref.read(maxPriceFilterProvider.notifier).state =
                          _priceRange.end;
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.textMedium),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.goldButton : AppColors.cardLight,
          borderRadius: BorderRadius.circular(AppDimensions.chipRadius),
          border: isSelected
              ? null
              : Border.all(color: AppColors.divider, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
