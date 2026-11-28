import 'package:flutter/foundation.dart';

enum ProductStatus { active, lowStock, outOfStock }

extension ProductStatusExtension on ProductStatus {
  String get label {
    switch (this) {
      case ProductStatus.active:
        return 'Active';
      case ProductStatus.lowStock:
        return 'Low Stock';
      case ProductStatus.outOfStock:
        return 'Out of Stock';
    }
  }
}

@immutable
class SellerProduct {
  const SellerProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.imageUrl,
    this.category = 'Shirt',
    this.status = ProductStatus.active,
    this.fabric = 'Linen',
    this.style = 'Casual',
    this.sizes = const ['M'],
    this.colorValues = const [0xFF1C1208],
    this.sizeBreakdown = const {},
  });

  final String id;
  final String name;
  final double price;
  final int quantity;
  final String imageUrl;
  final String category;
  final ProductStatus status;
  final String fabric;
  final String style;
  final List<String> sizes;
  final List<int> colorValues;
  final Map<String, int> sizeBreakdown;

  String get formattedPrice =>
      'Rs. ${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  SellerProduct copyWith({
    String? id,
    String? name,
    double? price,
    int? quantity,
    String? imageUrl,
    String? category,
    ProductStatus? status,
    String? fabric,
    String? style,
    List<String>? sizes,
    List<int>? colorValues,
    Map<String, int>? sizeBreakdown,
  }) {
    return SellerProduct(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      status: status ?? this.status,
      fabric: fabric ?? this.fabric,
      style: style ?? this.style,
      sizes: sizes ?? this.sizes,
      colorValues: colorValues ?? this.colorValues,
      sizeBreakdown: sizeBreakdown ?? this.sizeBreakdown,
    );
  }
}

/// Initial seed products matching the exact items in the Seller Products & Inventory Figma screenshots:
final List<SellerProduct> initialSellerProducts = [
  const SellerProduct(
    id: 'sp_1',
    name: 'Line Shirt',
    price: 4200,
    quantity: 2,
    imageUrl: 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=400&q=80',
    category: 'Tops',
    status: ProductStatus.lowStock,
    fabric: 'Linen',
    style: 'Casual',
    sizes: ['S', 'L'],
    sizeBreakdown: {'S': 1, 'L': 1},
  ),
  const SellerProduct(
    id: 'sp_2',
    name: 'Floral Dress',
    price: 7200,
    quantity: 30,
    imageUrl: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=400&q=80',
    category: 'Tops',
    status: ProductStatus.active,
    fabric: 'Cotton',
    style: 'Party Wear',
    sizes: ['S', 'L', 'XL', '2XL'],
    sizeBreakdown: {'S': 9, 'L': 8, 'XL': 12, '2XL': 2},
  ),
  const SellerProduct(
    id: 'sp_3',
    name: 'Chino Trousers',
    price: 5800,
    quantity: 0,
    imageUrl: 'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=400&q=80',
    category: 'Outerwear',
    status: ProductStatus.outOfStock,
    fabric: 'Cotton',
    style: 'Office Wear',
    sizes: ['M', 'L', 'XL'],
    sizeBreakdown: {},
  ),
  const SellerProduct(
    id: 'sp_4',
    name: 'Sun Midi',
    price: 4200,
    quantity: 6,
    imageUrl: 'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=400&q=80',
    category: 'Tops',
    status: ProductStatus.lowStock,
    fabric: 'Linen',
    style: 'Casual',
    sizes: ['S', 'M'],
    sizeBreakdown: {'S': 3, 'M': 3},
  ),
  const SellerProduct(
    id: 'sp_5',
    name: 'Denim Jacket',
    price: 9500,
    quantity: 22,
    imageUrl: 'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=400&q=80',
    category: 'Outerwear',
    status: ProductStatus.active,
    fabric: 'Denim',
    style: 'Casual',
    sizes: ['XS', 'S', 'L', 'XL', '2XL'],
    sizeBreakdown: {'XS': 6, 'S': 4, 'L': 5, 'XL': 5, '2XL': 2},
  ),
  const SellerProduct(
    id: 'sp_6',
    name: 'Boot Cut Jeans',
    price: 6990,
    quantity: 14,
    imageUrl: 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=400&q=80',
    category: 'Outerwear',
    status: ProductStatus.active,
    fabric: 'Denim',
    style: 'Casual',
    sizes: ['M', 'L'],
    sizeBreakdown: {'M': 8, 'L': 6},
  ),
];
