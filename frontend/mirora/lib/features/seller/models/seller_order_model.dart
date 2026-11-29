import 'package:flutter/foundation.dart';

enum OrderStatus { pending, shipped, delivered, cancelled }

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

@immutable
class SellerOrderItem {
  const SellerOrderItem({
    required this.name,
    required this.size,
    required this.quantity,
    required this.price,
    required this.imageUrl,
  });

  final String name;
  final String size;
  final int quantity;
  final double price;
  final String imageUrl;

  String get formattedPrice =>
      'Rs. ${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
}

@immutable
class SellerOrder {
  const SellerOrder({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerAddress,
    required this.customerPhone,
    required this.orderDate,
    required this.orderTime,
    required this.status,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.total,
    this.paymentMethod = 'Paid via Card (Visa ******4231)',
  });

  final String id;
  final String orderNumber;
  final String customerName;
  final String customerAddress;
  final String customerPhone;
  final String orderDate;
  final String orderTime;
  final OrderStatus status;
  final List<SellerOrderItem> items;
  final double subtotal;
  final double shipping;
  final double total;
  final String paymentMethod;

  int get itemsCount => items.fold(0, (sum, it) => sum + it.quantity);

  String get formattedTotal =>
      'Rs. ${total.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  String get formattedSubtotal =>
      'Rs. ${subtotal.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  String get formattedShipping =>
      'Rs. ${shipping.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  SellerOrder copyWith({
    String? id,
    String? orderNumber,
    String? customerName,
    String? customerAddress,
    String? customerPhone,
    String? orderDate,
    String? orderTime,
    OrderStatus? status,
    List<SellerOrderItem>? items,
    double? subtotal,
    double? shipping,
    double? total,
    String? paymentMethod,
  }) {
    return SellerOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      customerAddress: customerAddress ?? this.customerAddress,
      customerPhone: customerPhone ?? this.customerPhone,
      orderDate: orderDate ?? this.orderDate,
      orderTime: orderTime ?? this.orderTime,
      status: status ?? this.status,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      shipping: shipping ?? this.shipping,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

/// Initial seed orders matching the Figma screenshot:
final List<SellerOrder> initialSellerOrders = [
  const SellerOrder(
    id: 'ord_588',
    orderNumber: '#588',
    customerName: 'Dewmini Silva',
    customerAddress: 'No. 45 Flower Road, Colombo03, Sri Lanka',
    customerPhone: '+94 77 123 4567',
    orderDate: 'Oct 21, 2026',
    orderTime: '6.14 PM',
    status: OrderStatus.pending,
    subtotal: 11400,
    shipping: 350,
    total: 11750,
    items: [
      SellerOrderItem(
        name: 'Floral Dress',
        size: 'M',
        quantity: 1,
        price: 7200,
        imageUrl: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=400&q=80',
      ),
      SellerOrderItem(
        name: 'Sun Midi',
        size: 'M',
        quantity: 1,
        price: 4200,
        imageUrl: 'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=400&q=80',
      ),
    ],
  ),
  const SellerOrder(
    id: 'ord_585',
    orderNumber: '#585',
    customerName: 'WK Sanduni',
    customerAddress: 'No. 12 Lake Drive, Kandy, Sri Lanka',
    customerPhone: '+94 71 987 6543',
    orderDate: 'Oct 18, 2026',
    orderTime: '2.30 PM',
    status: OrderStatus.shipped,
    subtotal: 7250,
    shipping: 350,
    total: 7600,
    items: [
      SellerOrderItem(
        name: 'Floral Dress',
        size: 'S',
        quantity: 1,
        price: 7200,
        imageUrl: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=400&q=80',
      ),
    ],
  ),
  const SellerOrder(
    id: 'ord_584',
    orderNumber: '#584',
    customerName: 'Amila Perera',
    customerAddress: 'No. 88 Galle Road, Mount Lavinia, Sri Lanka',
    customerPhone: '+94 77 555 4321',
    orderDate: 'Oct 10, 2026',
    orderTime: '11.15 AM',
    status: OrderStatus.delivered,
    subtotal: 11650,
    shipping: 350,
    total: 12000,
    items: [
      SellerOrderItem(
        name: 'Denim Jacket',
        size: 'L',
        quantity: 1,
        price: 9500,
        imageUrl: 'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=400&q=80',
      ),
      SellerOrderItem(
        name: 'Line Shirt',
        size: 'L',
        quantity: 1,
        price: 2500,
        imageUrl: 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=400&q=80',
      ),
    ],
  ),
];
