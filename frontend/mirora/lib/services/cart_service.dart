import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// Service for managing customer cart via FastAPI backend.
class CartService {
  CartService([ApiClient? apiClient]) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Fetches the user's cart from GET /cart.
  Future<Map<String, dynamic>> getCart() async {
    final res = await _apiClient.get('/cart');
    return res as Map<String, dynamic>;
  }

  /// Adds an item to the cart via POST /cart.
  /// If the same product and size already exist, the backend increases the quantity.
  Future<Map<String, dynamic>> addToCart({
    required String productId,
    required int quantity,
    required String size,
  }) async {
    final cleanId = productId.startsWith('p') ? productId.substring(1) : productId;
    final intId = int.tryParse(cleanId) ?? int.parse(productId);
    final res = await _apiClient.post(
      '/cart',
      body: {
        'product_id': intId,
        'quantity': quantity,
        'size': size,
      },
    );
    return res as Map<String, dynamic>;
  }

  /// Updates the quantity of a cart line via PUT /cart/{item_id}.
  Future<Map<String, dynamic>> updateQuantity({
    required String itemId,
    required int quantity,
  }) async {
    final cleanId = itemId.startsWith('c_')
        ? itemId.replaceAll(RegExp(r'[^0-9]'), '')
        : (itemId.startsWith('c') ? itemId.substring(1) : itemId);
    final intId = int.tryParse(cleanId) ?? int.parse(itemId);
    final res = await _apiClient.put(
      '/cart/$intId',
      body: {
        'quantity': quantity,
      },
    );
    return res as Map<String, dynamic>;
  }

  /// Deletes a specific cart line via DELETE /cart/{item_id}.
  Future<void> deleteItem(String itemId) async {
    final cleanId = itemId.startsWith('c_')
        ? itemId.replaceAll(RegExp(r'[^0-9]'), '')
        : (itemId.startsWith('c') ? itemId.substring(1) : itemId);
    final intId = int.tryParse(cleanId) ?? int.parse(itemId);
    await _apiClient.delete('/cart/$intId');
  }

  /// Clears the entire cart via DELETE /cart.
  Future<void> clearCart() async {
    await _apiClient.delete('/cart');
  }
}

final cartServiceProvider = Provider<CartService>((ref) {
  final client = ref.watch(apiClientProvider);
  return CartService(client);
});
