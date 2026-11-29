import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/cart/models/order_model.dart';
import 'api_client.dart';

/// Service for customer order checkout and history via FastAPI backend.
class OrderService {
  OrderService([ApiClient? apiClient]) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Places a new order from the current cart via POST /orders.
  Future<CustomerOrder> placeOrder({required String address}) async {
    final res = await _apiClient.post(
      '/orders',
      body: {
        'address': address,
      },
    );
    return CustomerOrder.fromJson(res as Map<String, dynamic>);
  }

  /// Fetches current user's order history via GET /orders.
  Future<List<CustomerOrder>> getOrders() async {
    final res = await _apiClient.get('/orders');
    if (res is List) {
      return res
          .map((item) => CustomerOrder.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// Fetches a specific order by ID via GET /orders/{order_id}.
  Future<CustomerOrder> getOrderById(String orderId) async {
    final cleanId = orderId.startsWith('ord_')
        ? orderId.replaceAll(RegExp(r'[^0-9]'), '')
        : (orderId.startsWith('ord') ? orderId.substring(3) : orderId);
    final intId = int.tryParse(cleanId) ?? int.parse(orderId);
    final res = await _apiClient.get('/orders/$intId');
    return CustomerOrder.fromJson(res as Map<String, dynamic>);
  }
}

final orderServiceProvider = Provider<OrderService>((ref) {
  final client = ref.watch(apiClientProvider);
  return OrderService(client);
});
