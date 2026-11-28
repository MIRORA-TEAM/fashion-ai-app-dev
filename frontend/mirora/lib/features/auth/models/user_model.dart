/// MIRORA User Model
class User {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role; // 'customer' | 'seller'
  final String? avatarUrl;
  final List<String> stylePreferences; // e.g. ['Casual', 'Formal']
  final String preferredLanguage; // 'English' | 'Sinhala'
  final int ordersCount;
  final int favoritesCount;
  final int savedCartsCount;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.role = 'customer',
    this.avatarUrl,
    this.stylePreferences = const ['Casual'],
    this.preferredLanguage = 'English',
    this.ordersCount = 0,
    this.favoritesCount = 0,
    this.savedCartsCount = 0,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? avatarUrl,
    List<String>? stylePreferences,
    String? preferredLanguage,
    int? ordersCount,
    int? favoritesCount,
    int? savedCartsCount,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      stylePreferences: stylePreferences ?? this.stylePreferences,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      ordersCount: ordersCount ?? this.ordersCount,
      favoritesCount: favoritesCount ?? this.favoritesCount,
      savedCartsCount: savedCartsCount ?? this.savedCartsCount,
    );
  }

  bool get isSeller => role.toLowerCase() == 'seller';
  bool get isCustomer => role.toLowerCase() == 'customer';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'customer',
      avatarUrl: json['avatar_url'] as String?,
      stylePreferences: List<String>.from(json['style_preferences'] ?? ['Casual']),
      preferredLanguage: json['preferred_language'] as String? ?? 'English',
      ordersCount: json['orders_count'] as int? ?? 0,
      favoritesCount: json['favorites_count'] as int? ?? 0,
      savedCartsCount: json['saved_carts_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'avatar_url': avatarUrl,
        'style_preferences': stylePreferences,
        'preferred_language': preferredLanguage,
        'orders_count': ordersCount,
        'favorites_count': favoritesCount,
        'saved_carts_count': savedCartsCount,
      };
}
