import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/product_service.dart';
import '../models/product_model.dart';

final mockProducts = <Product>[
  const Product(
    id: 'p1',
    name: 'TRAILORED BLAIZER',
    price: 5600,
    category: 'Jacket',
    gender: 'Women',
    imageUrl: 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=500&q=80',
    description: 'A contemporary tailored blazer with clean lines and sharp peak lapels for both formal and casual settings.',
    sizes: ['S', 'M', 'L', 'XL'],
    style: 'Formal',
    fabric: 'Linen',
    isNewArrival: true,
    isBestSeller: true,
  ),
  const Product(
    id: 'p2',
    name: 'TRAILORED BLAIZER',
    price: 5600,
    category: 'Jacket',
    gender: 'Women',
    imageUrl: 'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=500&q=80',
    description: 'Sleek black tailored blazer with a modern silhouette, designed to elevate any outfit effortlessly.',
    sizes: ['S', 'M', 'L'],
    style: 'Office Wear',
    fabric: 'Cotton',
    isNewArrival: true,
  ),
  const Product(
    id: 'p3',
    name: 'Linen Shirt',
    price: 4500,
    category: 'Shirt',
    gender: 'Men',
    imageUrl: 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=500&q=80',
    description: 'Breathable relaxed linen button-down shirt. Keeps you cool and sharp throughout the day.',
    sizes: ['S', 'M', 'L', 'XL'],
    style: 'Casual',
    fabric: 'Linen',
    isFavorite: true,
    isBestSeller: true,
  ),
  const Product(
    id: 'p4',
    name: 'Floral Dress',
    price: 7200,
    category: 'Dress',
    gender: 'Women',
    imageUrl: 'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=500&q=80',
    description: 'Romantic floral tiered midi dress with subtle ruffles and a flattering gathered waistline.',
    sizes: ['XS', 'S', 'M'],
    style: 'Party Wear',
    fabric: 'Cotton',
    isFavorite: true,
    isNewArrival: true,
  ),
  const Product(
    id: 'p5',
    name: 'Chino Trousers',
    price: 5800,
    category: 'Trouser',
    gender: 'Men',
    imageUrl: 'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=500&q=80',
    description: 'Slim-cut comfortable chino trousers crafted with flexible cotton twill.',
    sizes: ['M', 'L', 'XL', '2XL'],
    style: 'Casual',
    fabric: 'Cotton',
    isFavorite: true,
  ),
  const Product(
    id: 'p6',
    name: 'Denim Jacket',
    price: 9500,
    category: 'Jacket',
    gender: 'Unisex',
    imageUrl: 'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=500&q=80',
    description: 'Timeless vintage wash denim jacket with antique brass buttons and chest flap pockets.',
    sizes: ['S', 'M', 'L', 'XL'],
    style: 'Casual',
    fabric: 'Denim',
    isFavorite: true,
    isBestSeller: true,
  ),
  const Product(
    id: 'p7',
    name: 'Kids Smart Blazer',
    price: 4200,
    category: 'Kids wear',
    gender: 'Kids',
    imageUrl: 'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=500&q=80',
    description: 'Charming and soft lightweight blazer tailored specifically for little fashion trendsetters.',
    sizes: ['S', 'M', 'L'],
    style: 'Casual',
    fabric: 'Cotton',
  ),
];

// ── Search & Filter State Providers ──────────────────────────────────────────

final selectedGenderProvider = StateProvider<String>((ref) => 'All');
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');
final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedStyleProvider = StateProvider<String?>((ref) => null);
final selectedFabricProvider = StateProvider<String?>((ref) => null);
final minPriceFilterProvider = StateProvider<double?>((ref) => null);
final maxPriceFilterProvider = StateProvider<double?>((ref) => null);

// ── Catalogue State ───────────────────────────────────────────────────────────

class CatalogueState {
  final List<Product> products;
  final List<Map<String, dynamic>> categories;
  final bool isLoading;
  final String? errorMessage;

  const CatalogueState({
    this.products = const [],
    this.categories = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  CatalogueState copyWith({
    List<Product>? products,
    List<Map<String, dynamic>>? categories,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CatalogueState(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class CatalogueNotifier extends StateNotifier<CatalogueState> {
  CatalogueNotifier(this._productService)
    : super(const CatalogueState(isLoading: true)) {
    loadCatalogue();
  }

  final ProductService _productService;

  Future<void> loadCatalogue() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final categoriesFuture = _productService.getCategories();
      final productsFuture = _productService.getProducts();

      final results = await Future.wait([categoriesFuture, productsFuture]);
      final categories = results[0] as List<Map<String, dynamic>>;
      final products = results[1] as List<Product>;

      state = state.copyWith(
        products: products,
        categories: categories,
        isLoading: false,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        products: mockProducts,
        isLoading: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> refresh() async {
    await loadCatalogue();
  }
}

final catalogueProvider =
    StateNotifierProvider<CatalogueNotifier, CatalogueState>((ref) {
      final service = ref.watch(productServiceProvider);
      return CatalogueNotifier(service);
    });

final productsProvider = Provider<List<Product>>((ref) {
  final catalogue = ref.watch(catalogueProvider);
  final allProducts = catalogue.products.isNotEmpty
      ? catalogue.products
      : mockProducts;

  final gender = ref.watch(selectedGenderProvider);
  final category = ref.watch(selectedCategoryProvider);
  final search = ref.watch(searchQueryProvider).trim().toLowerCase();
  final style = ref.watch(selectedStyleProvider);
  final fabric = ref.watch(selectedFabricProvider);
  final minPrice = ref.watch(minPriceFilterProvider);
  final maxPrice = ref.watch(maxPriceFilterProvider);

  return allProducts.where((p) {
    // Gender filter
    if (gender != 'All' && p.gender.toLowerCase() != gender.toLowerCase()) {
      return false;
    }

    // Category filter
    if (category != 'All') {
      final matchesName = p.category.toLowerCase() == category.toLowerCase();
      final cleanCat = category.endsWith('s')
          ? category.substring(0, category.length - 1).toLowerCase()
          : category.toLowerCase();
      final matchesClean =
          p.category.toLowerCase().contains(cleanCat) ||
          cleanCat.contains(p.category.toLowerCase());
      if (!matchesName && !matchesClean) return false;
    }

    // Search term
    if (search.isNotEmpty) {
      final nameMatches = p.name.toLowerCase().contains(search);
      final descMatches = p.description.toLowerCase().contains(search);
      final catMatches = p.category.toLowerCase().contains(search);
      if (!nameMatches && !descMatches && !catMatches) return false;
    }

    // Style filter
    if (style != null &&
        style.isNotEmpty &&
        p.style.toLowerCase() != style.toLowerCase()) {
      return false;
    }

    // Fabric filter
    if (fabric != null &&
        fabric.isNotEmpty &&
        p.fabric.toLowerCase() != fabric.toLowerCase()) {
      return false;
    }

    // Price range
    if (minPrice != null && p.price < minPrice) return false;
    if (maxPrice != null && p.price > maxPrice) return false;

    return true;
  }).toList();
});

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, List<Product>>((ref) {
      return FavoritesNotifier();
    });

class FavoritesNotifier extends StateNotifier<List<Product>> {
  FavoritesNotifier() : super(mockProducts.where((p) => p.isFavorite).toList());

  void toggleFavorite(Product product) {
    if (state.any((p) => p.id == product.id)) {
      state = state.where((p) => p.id != product.id).toList();
    } else {
      state = [...state, product.copyWith(isFavorite: true)];
    }
  }

  bool isFavorite(String id) => state.any((p) => p.id == id);
}
