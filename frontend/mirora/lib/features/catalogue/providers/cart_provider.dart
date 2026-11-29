import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/api_client.dart';
import '../../../services/cart_service.dart';
import '../../catalogue/models/product_model.dart';
import '../models/cart_item_model.dart';

class CartState {
  final List<CartItem> items;
  final double deliveryFee;
  final double discountRate; // e.g. 0.15 (15%)
  final double apiTotal;
  final bool isLoading;
  final String? errorMessage;

  const CartState({
    this.items = const [],
    this.deliveryFee = 350.0,
    this.discountRate = 0.0,
    this.apiTotal = 0.0,
    this.isLoading = false,
    this.errorMessage,
  });

  double get subtotal => apiTotal > 0
      ? apiTotal
      : items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get discountAmount => subtotal * discountRate;

  double get totalAmount =>
      items.isEmpty ? 0.0 : (subtotal - discountAmount + deliveryFee);

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  String get formattedSubtotal => 'Rs. ${subtotal.toInt()}';
  String get formattedDelivery => 'Rs. ${deliveryFee.toInt()}';
  String get formattedDiscount => '-Rs. ${discountAmount.toInt()}';
  String get formattedTotal => 'Rs. ${totalAmount.toInt()}';

  CartState copyWith({
    List<CartItem>? items,
    double? deliveryFee,
    double? discountRate,
    double? apiTotal,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CartState(
      items: items ?? this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      discountRate: discountRate ?? this.discountRate,
      apiTotal: apiTotal ?? this.apiTotal,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier(this._cartService) : super(const CartState()) {
    loadCart();
  }

  final CartService _cartService;

  /// Loads the cart from the backend.
  Future<void> loadCart() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final res = await _cartService.getCart();
      final itemsJson = (res['items'] as List?) ?? [];
      final items = itemsJson
          .map((i) => CartItem.fromJson(i as Map<String, dynamic>))
          .toList();
      final total = (res['total'] as num?)?.toDouble() ?? 0.0;

      state = state.copyWith(
        items: items,
        apiTotal: total,
        isLoading: false,
        errorMessage: null,
      );
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        state = state.copyWith(
          items: const [],
          apiTotal: 0.0,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false, errorMessage: e.message);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  /// Adds a product with a size to the cart.
  /// Backend increments quantity if the item and size already exist.
  Future<void> addItem(
    Product product, {
    String size = 'M',
    int colorValue = 0xFF1C1208,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _cartService.addToCart(
        productId: product.id,
        quantity: 1,
        size: size,
      );
      await loadCart();
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      rethrow;
    }
  }

  /// Updates quantity of an item. Removes if quantity <= 0.
  Future<void> updateQuantity(String itemId, int newQuantity) async {
    if (newQuantity <= 0) {
      await removeItem(itemId);
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _cartService.updateQuantity(itemId: itemId, quantity: newQuantity);
      await loadCart();
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      rethrow;
    }
  }

  /// Removes an item from the cart.
  Future<void> removeItem(String itemId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _cartService.deleteItem(itemId);
      await loadCart();
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      rethrow;
    }
  }

  /// Clears the backend cart and local state.
  Future<void> clearCart() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _cartService.clearCart();
      state = state.copyWith(items: const [], apiTotal: 0.0, isLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
      rethrow;
    }
  }

  /// Clears local state after checkout commits (backend already clears the DB rows).
  void clearLocal() {
    state = state.copyWith(items: const [], apiTotal: 0.0);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  final service = ref.watch(cartServiceProvider);
  return CartNotifier(service);
});
