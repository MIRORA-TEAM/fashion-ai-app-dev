import '../../catalogue/models/product_model.dart';

class CartItem {
  final String id;
  final Product product;
  final String size;
  final int colorValue;
  final int quantity;
  final double? lineTotal;

  const CartItem({
    required this.id,
    required this.product,
    this.size = 'M',
    this.colorValue = 0xFF1C1208,
    this.quantity = 1,
    this.lineTotal,
  });

  double get totalPrice => lineTotal ?? (product.price * quantity);
  String get formattedTotalPrice => 'Rs. ${totalPrice.toInt()}';

  CartItem copyWith({
    String? id,
    Product? product,
    String? size,
    int? colorValue,
    int? quantity,
    double? lineTotal,
  }) {
    return CartItem(
      id: id ?? this.id,
      product: product ?? this.product,
      size: size ?? this.size,
      colorValue: colorValue ?? this.colorValue,
      quantity: quantity ?? this.quantity,
      lineTotal: lineTotal ?? this.lineTotal,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final productMap = json['product'] as Map<String, dynamic>? ?? {};
    final product = Product.fromJson(productMap);
    return CartItem(
      id: json['id'].toString(),
      product: product,
      size: json['size'] as String? ?? 'M',
      colorValue: product.colorValues.isNotEmpty
          ? product.colorValues.first
          : 0xFF1C1208,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      lineTotal: (json['line_total'] as num?)?.toDouble(),
    );
  }
}
