import 'package:flutter/foundation.dart';

enum AddressTag { home, work, other }

extension AddressTagLabel on AddressTag {
  String get label {
    switch (this) {
      case AddressTag.home:
        return 'Home';
      case AddressTag.work:
        return 'Work';
      case AddressTag.other:
        return 'Other';
    }
  }
}

@immutable
class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.streetAddress,
    required this.city,
    required this.postalCode,
    this.tag = AddressTag.home,
    this.isDefault = true,
  });

  final String id;
  final String fullName;
  final String phone;
  final String streetAddress;
  final String city;
  final String postalCode;
  final AddressTag tag;
  final bool isDefault;

  DeliveryAddress copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? streetAddress,
    String? city,
    String? postalCode,
    AddressTag? tag,
    bool? isDefault,
  }) {
    return DeliveryAddress(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      streetAddress: streetAddress ?? this.streetAddress,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      tag: tag ?? this.tag,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
