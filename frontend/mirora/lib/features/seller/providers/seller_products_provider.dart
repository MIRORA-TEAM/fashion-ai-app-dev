import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/seller_product_model.dart';

class SellerProductsNotifier extends StateNotifier<List<SellerProduct>> {
  SellerProductsNotifier() : super(List.from(initialSellerProducts));

  void deleteProduct(String id) {
    state = state.where((p) => p.id != id).toList();
  }

  void addProduct(SellerProduct product) {
    state = [product, ...state];
  }

  void updateProduct(SellerProduct updated) {
    state = state.map((p) => p.id == updated.id ? updated : p).toList();
  }

  void incrementQuantity(String id) {
    state = state.map((p) {
      if (p.id == id) {
        final newQty = p.quantity + 1;
        final newStatus = newQty <= 0
            ? ProductStatus.outOfStock
            : (newQty < 5 ? ProductStatus.lowStock : ProductStatus.active);
        return p.copyWith(quantity: newQty, status: newStatus);
      }
      return p;
    }).toList();
  }

  void decrementQuantity(String id) {
    state = state.map((p) {
      if (p.id == id && p.quantity > 0) {
        final newQty = p.quantity - 1;
        final newStatus = newQty <= 0
            ? ProductStatus.outOfStock
            : (newQty < 5 ? ProductStatus.lowStock : ProductStatus.active);
        return p.copyWith(quantity: newQty, status: newStatus);
      }
      return p;
    }).toList();
  }
}

final sellerProductsProvider =
    StateNotifierProvider<SellerProductsNotifier, List<SellerProduct>>(
      (ref) => SellerProductsNotifier(),
    );

final sellerSearchQueryProvider = StateProvider<String>((ref) => '');
final sellerStatusFilterProvider = StateProvider<String>(
  (ref) => 'All',
); // All, Active, Low Stock, Out of Stock
final inventoryCategoryFilterProvider = StateProvider<String>(
  (ref) => 'All',
); // All, Tops, Outerwear, Accessories
final inventorySearchQueryProvider = StateProvider<String>((ref) => '');

final filteredSellerProductsProvider = Provider<List<SellerProduct>>((ref) {
  final products = ref.watch(sellerProductsProvider);
  final query = ref.watch(sellerSearchQueryProvider).trim().toLowerCase();
  final statusFilter = ref.watch(sellerStatusFilterProvider);

  return products.where((p) {
    final matchesQuery =
        query.isEmpty ||
        p.name.toLowerCase().contains(query) ||
        p.category.toLowerCase().contains(query);

    final matchesStatus =
        statusFilter == 'All' ||
        (statusFilter == 'Active' && p.status == ProductStatus.active) ||
        (statusFilter == 'Low Stock' && p.status == ProductStatus.lowStock) ||
        (statusFilter == 'Out of Stock' &&
            p.status == ProductStatus.outOfStock);

    return matchesQuery && matchesStatus;
  }).toList();
});

final filteredInventoryProductsProvider = Provider<List<SellerProduct>>((ref) {
  final products = ref.watch(sellerProductsProvider);
  final query = ref.watch(inventorySearchQueryProvider).trim().toLowerCase();
  final catFilter = ref.watch(inventoryCategoryFilterProvider);

  return products.where((p) {
    final matchesQuery =
        query.isEmpty ||
        p.name.toLowerCase().contains(query) ||
        p.category.toLowerCase().contains(query);

    final matchesCat =
        catFilter == 'All' ||
        p.category.toLowerCase() == catFilter.toLowerCase();

    return matchesQuery && matchesCat;
  }).toList();
});
