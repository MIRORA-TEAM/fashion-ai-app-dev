import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/address_model.dart';

class AddressNotifier extends StateNotifier<List<DeliveryAddress>> {
  AddressNotifier()
      : super(const [
          DeliveryAddress(
            id: 'addr_1',
            fullName: 'Your Name',
            phone: '071 234 5678',
            streetAddress: 'No. 45/2, Luxury Fashion Avenue',
            city: 'Colombo 07',
            postalCode: '00700',
            tag: AddressTag.home,
            isDefault: true,
          ),
        ]);

  void addAddress(DeliveryAddress newAddress) {
    if (newAddress.isDefault) {
      state = [
        newAddress,
        ...state.map((a) => a.copyWith(isDefault: false)),
      ];
    } else {
      state = [...state, newAddress];
    }
  }

  DeliveryAddress? get defaultAddress {
    if (state.isEmpty) return null;
    return state.firstWhere((a) => a.isDefault, orElse: () => state.first);
  }
}

final addressProvider =
    StateNotifierProvider<AddressNotifier, List<DeliveryAddress>>(
  (ref) => AddressNotifier(),
);

final defaultAddressProvider = Provider<DeliveryAddress?>((ref) {
  final addresses = ref.watch(addressProvider);
  if (addresses.isEmpty) return null;
  return addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);
});
