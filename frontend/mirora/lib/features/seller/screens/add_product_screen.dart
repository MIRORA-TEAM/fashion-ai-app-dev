import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../models/seller_product_model.dart';
import '../providers/seller_products_provider.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key, this.productId});

  final String? productId;

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  String _selectedCategory = 'Shirt';
  String _selectedFabric = 'Linen';
  String _selectedStyle = 'Casual';
  String _selectedSize = 'M';
  int _selectedColorValue = 0xFF1C1208;

  final List<String> _photos = [];
  final ImagePicker _picker = ImagePicker();

  static const List<String> _categories = [
    'Shirt',
    'Dress',
    'Trouser',
    'Jacket',
    'Kids wear',
  ];

  static const List<String> _fabrics = ['Cotton', 'Linen', 'Denim'];
  static const List<String> _styles = ['Casual', 'Formal', 'Party Wear', 'Office Wear'];
  static const List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL', '2XL', '3XL'];

  static const List<int> _colors = [
    0xFF1C1208, // Black
    0xFFE0D5C1, // Beige / Cream
    0xFF1E3A5F, // Navy
    0xFFA33D2D, // Rust Red
    0xFFFFFFFF, // White
  ];

  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final products = ref.read(sellerProductsProvider);
        final existing = products.firstWhere(
          (p) => p.id == widget.productId,
          orElse: () => initialSellerProducts.first,
        );
        _nameController.text = existing.name;
        _priceController.text = existing.price.toInt().toString();
        _stockController.text = existing.quantity.toString();
        setState(() {
          _selectedCategory = existing.category;
          _selectedFabric = existing.fabric;
          _selectedStyle = existing.style;
          if (existing.sizes.isNotEmpty) _selectedSize = existing.sizes.first;
          if (existing.imageUrl.isNotEmpty) _photos.add(existing.imageUrl);
        });
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        setState(() {
          if (_photos.length < 3) {
            _photos.add(picked.path);
          }
        });
      }
    } catch (_) {
      // Fallback if gallery permission or desktop
      setState(() {
        if (_photos.length < 3) {
          _photos.add('https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=400&q=80');
        }
      });
    }
  }

  void _onSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim()) ?? 0;
    final stock = int.tryParse(_stockController.text.trim()) ?? 0;

    final image = _photos.isNotEmpty
        ? _photos.first
        : 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=400&q=80';

    final status = stock <= 0
        ? ProductStatus.outOfStock
        : (stock < 5 ? ProductStatus.lowStock : ProductStatus.active);

    if (widget.productId != null) {
      final updated = SellerProduct(
        id: widget.productId!,
        name: name,
        price: price,
        quantity: stock,
        imageUrl: image,
        category: _selectedCategory,
        status: status,
        fabric: _selectedFabric,
        style: _selectedStyle,
        sizes: [_selectedSize],
        colorValues: [_selectedColorValue],
      );
      ref.read(sellerProductsProvider.notifier).updateProduct(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product updated successfully!'),
          backgroundColor: AppColors.gold,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      final newProduct = SellerProduct(
        id: 'sp_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        price: price,
        quantity: stock,
        imageUrl: image,
        category: _selectedCategory,
        status: status,
        fabric: _selectedFabric,
        style: _selectedStyle,
        sizes: [_selectedSize],
        colorValues: [_selectedColorValue],
      );
      ref.read(sellerProductsProvider.notifier).addProduct(newProduct);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added to catalogue!'),
          backgroundColor: AppColors.gold,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.productId != null;

    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        backgroundColor: AppColors.beige,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, color: Color(0xFF1C1208), size: 30),
          onPressed: () => context.pop(),
        ),
        title: Text(
          isEditing ? 'Edit Product' : 'Add Product',
          style: GoogleFonts.dmSans(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1C1208),
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pagePaddingH,
          vertical: 12,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── 3 Photo Upload Cards ──────────────────────────────────────
              Row(
                children: List.generate(3, (index) {
                  final hasPhoto = index < _photos.length;
                  final photo = hasPhoto ? _photos[index] : null;

                  return Expanded(
                    child: GestureDetector(
                      onTap: hasPhoto ? null : _pickImage,
                      child: Container(
                        height: 96,
                        margin: EdgeInsets.only(
                          right: index < 2 ? 10 : 0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5DAC6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: hasPhoto
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  photo!.startsWith('http')
                                      ? Image.network(photo, fit: BoxFit.cover)
                                      : Image.file(File(photo), fit: BoxFit.cover),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => setState(() => _photos.removeAt(index)),
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.black54,
                                        ),
                                        child: const Icon(Icons.close, size: 14, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '+ Photo',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF7A6B56),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),

              // ── Product name ──────────────────────────────────────────────
              _InputLabel(label: 'Product name'),
              const SizedBox(height: 8),
              _BeigeTextField(
                controller: _nameController,
                hint: 'e.g. Linen Shirt',
                validator: (v) => v == null || v.trim().isEmpty ? 'Product name is required' : null,
              ),
              const SizedBox(height: 18),

              // ── Category ──────────────────────────────────────────────────
              _InputLabel(label: 'Category'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedCategory,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF7A6B56)),
                    items: _categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat,
                        child: Text(
                          cat,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1C1208),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // ── Price & Stock Row ─────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InputLabel(label: 'Price (Rs.)'),
                        const SizedBox(height: 8),
                        _BeigeTextField(
                          controller: _priceController,
                          hint: '0',
                          keyboardType: TextInputType.number,
                          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InputLabel(label: 'Stock'),
                        const SizedBox(height: 8),
                        _BeigeTextField(
                          controller: _stockController,
                          hint: '0',
                          keyboardType: TextInputType.number,
                          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Fabric ────────────────────────────────────────────────────
              _InputLabel(label: 'Fabric'),
              const SizedBox(height: 8),
              Row(
                children: _fabrics.map((fabric) {
                  final isSelected = _selectedFabric == fabric;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: _PillOption(
                      label: fabric,
                      isSelected: isSelected,
                      onTap: () => setState(() => _selectedFabric = fabric),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // ── Style ─────────────────────────────────────────────────────
              _InputLabel(label: 'Style'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _styles.map((style) {
                  final isSelected = _selectedStyle == style;
                  return _PillOption(
                    label: style,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedStyle = style),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // ── Size ──────────────────────────────────────────────────────
              _InputLabel(label: 'Size'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _sizes.map((size) {
                  final isSelected = _selectedSize == size;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedSize = size),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF8B6914) : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        size,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : const Color(0xFF1C1208),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // ── Color ─────────────────────────────────────────────────────
              _InputLabel(label: 'Color'),
              const SizedBox(height: 10),
              Row(
                children: _colors.map((colorVal) {
                  final isSelected = _selectedColorValue == colorVal;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColorValue = colorVal),
                    child: Container(
                      margin: const EdgeInsets.only(right: 14),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(colorVal),
                        border: Border.all(
                          color: isSelected ? AppColors.gold : const Color(0xFFD4C4A8),
                          width: isSelected ? 2.5 : 1,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 36),

              // ── Save Button ───────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: ElevatedButton(
                  onPressed: _onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B6914),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Save',
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputLabel extends StatelessWidget {
  const _InputLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.dmSans(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1C1208),
      ),
    );
  }
}

class _PillOption extends StatelessWidget {
  const _PillOption({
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF8B6914) : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF1C1208),
          ),
        ),
      ),
    );
  }
}

class _BeigeTextField extends StatelessWidget {
  const _BeigeTextField({
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF1C1208),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.dmSans(
          fontSize: 14,
          color: const Color(0xFFA89880),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        errorStyle: GoogleFonts.dmSans(
          fontSize: 11,
          color: const Color(0xFFFF6B6B),
        ),
      ),
    );
  }
}
