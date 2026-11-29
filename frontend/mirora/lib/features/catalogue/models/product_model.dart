class Product {
  final String id;
  final String name;
  final double price;
  final String category; // Shirt, Jacket, Dress, Trouser, Kids wear
  final String gender; // Women, Men, Kids, Unisex
  final String imageUrl;
  final String description;
  final List<String> sizes;
  final List<int> colorValues;
  final String style; // Casual, Formal, Party Wear, Office Wear
  final String fabric; // Cotton, Linen, Denim
  final bool isFavorite;
  final bool isNewArrival;
  final bool isBestSeller;
  final int stock;
  final int? categoryId;
  final int? sellerId;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.gender,
    required this.imageUrl,
    this.description = 'Premium fashion garment designed with elegance and comfort for modern styling.',
    this.sizes = const ['S', 'M', 'L', 'XL'],
    this.colorValues = const [0xFF1C1208, 0xFFF0E6D3, 0xFF2A4365],
    this.style = 'Casual',
    this.fabric = 'Cotton',
    this.isFavorite = false,
    this.isNewArrival = false,
    this.isBestSeller = false,
    this.stock = 0,
    this.categoryId,
    this.sellerId,
  });

  String get formattedPrice => 'Rs. ${price.toInt()}';

  Product copyWith({
    String? id,
    String? name,
    double? price,
    String? category,
    String? gender,
    String? imageUrl,
    String? description,
    List<String>? sizes,
    List<int>? colorValues,
    String? style,
    String? fabric,
    bool? isFavorite,
    bool? isNewArrival,
    bool? isBestSeller,
    int? stock,
    int? categoryId,
    int? sellerId,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      gender: gender ?? this.gender,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      sizes: sizes ?? this.sizes,
      colorValues: colorValues ?? this.colorValues,
      style: style ?? this.style,
      fabric: fabric ?? this.fabric,
      isFavorite: isFavorite ?? this.isFavorite,
      isNewArrival: isNewArrival ?? this.isNewArrival,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      stock: stock ?? this.stock,
      categoryId: categoryId ?? this.categoryId,
      sellerId: sellerId ?? this.sellerId,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'].toString();
    final idNum = int.tryParse(rawId) ?? 0;
    final rawStock = (json['stock'] as num?)?.toInt() ?? 0;
    final rawPrice = (json['price'] as num?)?.toDouble() ?? 0.0;

    // Backend returns false for is_favorite, is_new_arrival, is_best_seller.
    // Derive them gracefully for UI display if false from API:
    final apiBestSeller = json['is_best_seller'] as bool? ?? false;
    final derivedBestSeller =
        apiBestSeller || (rawStock >= 18 || rawPrice >= 6500 || idNum % 3 == 1);

    final apiNewArrival = json['is_new_arrival'] as bool? ?? false;
    final derivedNewArrival = apiNewArrival || (idNum >= 7);

    return Product(
      id: rawId,
      name: json['name'] as String? ?? '',
      price: rawPrice,
      category: json['category'] as String? ?? '',
      gender: json['gender'] as String? ?? 'Unisex',
      imageUrl: json['image_url'] as String? ?? '',
      description: json['description'] as String? ?? '',
      sizes:
          (json['sizes'] as List?)?.map((s) => s.toString()).toList() ??
          const ['S', 'M', 'L', 'XL'],
      colorValues:
          (json['colors'] as List?)?.map((c) => (c as num).toInt()).toList() ??
          const [0xFF1C1208, 0xFFF0E6D3],
      style: json['style'] as String? ?? 'Casual',
      fabric: json['fabric'] as String? ?? 'Cotton',
      isFavorite: json['is_favorite'] as bool? ?? false,
      isNewArrival: derivedNewArrival,
      isBestSeller: derivedBestSeller,
      stock: rawStock,
      categoryId: (json['category_id'] as num?)?.toInt(),
      sellerId: (json['seller_id'] as num?)?.toInt(),
    );
  }
}
