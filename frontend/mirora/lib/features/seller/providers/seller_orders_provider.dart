import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/seller_order_model.dart';

class SellerOrdersNotifier extends StateNotifier<List<SellerOrder>> {
  SellerOrdersNotifier() : super(List.from(initialSellerOrders));

  void confirmOrder(String id) {
    state = state.map((ord) {
      if (ord.id == id) {
        return ord.copyWith(status: OrderStatus.shipped);
      }
      return ord;
    }).toList();
  }

  void cancelOrder(String id) {
    state = state.map((ord) {
      if (ord.id == id) {
        return ord.copyWith(status: OrderStatus.cancelled);
      }
      return ord;
    }).toList();
  }
}

final sellerOrdersProvider =
    StateNotifierProvider<SellerOrdersNotifier, List<SellerOrder>>(
      (ref) => SellerOrdersNotifier(),
    );

final sellerOrdersFilterProvider = StateProvider<String>(
  (ref) => 'All',
); // All, Pending, Shipped, Delivered

final filteredSellerOrdersProvider = Provider<List<SellerOrder>>((ref) {
  final orders = ref.watch(sellerOrdersProvider);
  final filter = ref.watch(sellerOrdersFilterProvider);

  if (filter == 'All') return orders;
  return orders
      .where((o) => o.status.label.toLowerCase() == filter.toLowerCase())
      .toList();
});
