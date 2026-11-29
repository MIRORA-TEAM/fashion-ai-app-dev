import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/providers/auth_provider.dart';
import '../features/onboarding/screens/splash_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/catalogue/screens/explore_screen.dart';
import '../features/catalogue/screens/product_details_screen.dart';
import '../features/try_on/screens/try_on_screen.dart';
import '../features/try_on/screens/try_on_result_screen.dart';
import '../features/chatbot/screens/chat_screen.dart';
import '../features/cart/screens/cart_screen.dart';
import '../features/cart/screens/checkout_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/catalogue/screens/matching_outfits_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/try_on/screens/saved_try_ons_screen.dart';
import '../features/chatbot/widgets/chatbot_unavailable_view.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/profile/screens/favorites_screen.dart';
import '../features/profile/screens/add_address_screen.dart';
import '../features/seller/screens/seller_products_screen.dart';
import '../features/seller/screens/seller_dashboard_screen.dart';
import '../features/seller/screens/add_product_screen.dart';
import '../features/seller/screens/seller_orders_screen.dart';
import '../features/seller/screens/seller_order_details_screen.dart';
import '../features/seller/screens/seller_inventory_screen.dart';
import '../features/cart/screens/order_placed_screen.dart';
import '../features/cart/screens/customer_orders_screen.dart';
import '../features/cart/screens/customer_order_details_screen.dart';
import '../features/cart/screens/order_tracking_screen.dart';
import '../features/cart/models/order_model.dart';
import '../features/catalogue/screens/product_reviews_screen.dart';
import '../features/catalogue/providers/catalogue_provider.dart';
import '../features/profile/screens/settings_screen.dart';
import '../features/profile/screens/help_support_screen.dart';
import '../features/profile/screens/language_picker_screen.dart';
import '../shared/screens/offline_screen.dart';
import '../shared/widgets/bottom_nav_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _homeNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'homeNav');
final GlobalKey<NavigatorState> _exploreNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'exploreNav');
final GlobalKey<NavigatorState> _chatNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'chatNav');
final GlobalKey<NavigatorState> _cartNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'cartNav');
final GlobalKey<NavigatorState> _profileNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'profileNav');

final List<RouteBase> _routes = [
    // ── Onboarding / Welcome ────────────────────────────────────────────────
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),

    // ── Auth Routes ─────────────────────────────────────────────────────────
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),

    // ── Product Details Route (Root stack) ──────────────────────────────────
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/product/:id',
      builder: (context, state) => ProductDetailsScreen(
        productId: state.pathParameters['id'] ?? 'p1',
      ),
    ),

    // ── Virtual Try-On Routes ───────────────────────────────────────────────
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/try-on',
      builder: (context, state) => TryOnScreen(
        productId: state.uri.queryParameters['productId'],
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/try-on-result',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return TryOnResultScreen(
          userImagePath: extra?['userImagePath'] as String?,
          garmentImageUrl: extra?['garmentImageUrl'] as String?,
          garmentName: extra?['garmentName'] as String?,
          garmentPrice: extra?['garmentPrice'] as String?,
          garmentSize: extra?['garmentSize'] as String?,
        );
      },
    ),

    // ── Matching Outfits Routes ──────────────────────────────────────────────
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/matching-outfits',
      builder: (context, state) => const MatchingOutfitsScreen(
        baseProductId: 'p1',
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/recommendations',
      builder: (context, state) => const MatchingOutfitsScreen(
        baseProductId: 'p1',
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/matching-outfits/:productId',
      builder: (context, state) => MatchingOutfitsScreen(
        baseProductId: state.pathParameters['productId'] ?? 'p1',
      ),
    ),

    // ── Notifications Route ────────────────────────────────────────────────
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),

    // ── Saved Try-ons Route ─────────────────────────────────────────────────
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/saved-try-ons',
      builder: (context, state) => const SavedTryOnsScreen(),
    ),

    // ── Chatbot Unavailable Route ───────────────────────────────────────────
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/chat-unavailable',
      builder: (context, state) => const ChatbotUnavailableView(),
    ),

    // ── Add Address Route ───────────────────────────────────────────────────
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/add-address',
      builder: (context, state) => const AddAddressScreen(),
    ),

    // ── Seller Routes ───────────────────────────────────────────────────────
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/seller/dashboard',
      builder: (context, state) => const SellerDashboardScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/seller/products',
      builder: (context, state) => const SellerProductsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/seller/add-product',
      builder: (context, state) => const AddProductScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/seller/edit-product/:id',
      builder: (context, state) => AddProductScreen(
        productId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/seller/orders',
      builder: (context, state) => const SellerOrdersScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/seller/orders/:id',
      builder: (context, state) => SellerOrderDetailsScreen(
        orderId: state.pathParameters['id'] ?? 'ord_588',
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/seller/inventory',
      builder: (context, state) => const SellerInventoryScreen(),
    ),

    // ── Profile Sub-Routes ──────────────────────────────────────────────────
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/profile/edit',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/profile/favorites',
      builder: (context, state) => const FavoritesScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/cart/checkout',
      builder: (context, state) => const CheckoutScreen(),
    ),

    // ── Customer Order Routes ───────────────────────────────────────────────
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/order-placed',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return OrderPlacedScreen(
          orderNumber: extra?['orderNumber'] as String? ?? '#AV-2041',
          itemsCount: extra?['itemsCount'] as int? ?? 2,
          deliveryDays: extra?['deliveryDays'] as String? ?? '3-5 working days',
          paymentMethod: extra?['paymentMethod'] as String? ?? 'Cash on delivery',
          totalPaid: extra?['totalPaid'] as String? ?? 'Rs. 8,500',
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/orders',
      builder: (context, state) => const CustomerOrdersScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/orders/:id',
      builder: (context, state) => CustomerOrderDetailsScreen(
        orderId: state.pathParameters['id'] ?? 'ord_501',
      ),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/track-order/:id',
      builder: (context, state) {
        final orderId = state.pathParameters['id'] ?? 'ord_501';
        final order = initialCustomerOrders.firstWhere(
          (o) => o.id == orderId,
          orElse: () => initialCustomerOrders.first,
        );
        return OrderTrackingScreen(order: order);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/reviews/:id',
      builder: (context, state) {
        final productId = state.pathParameters['id'] ?? 'p1';
        final product = mockProducts.firstWhere(
          (p) => p.id == productId,
          orElse: () => mockProducts.first,
        );
        return ProductReviewsScreen(
          productId: productId,
          productName: product.name,
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings/language',
      builder: (context, state) => const LanguagePickerScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/help-support',
      builder: (context, state) => const HelpSupportScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/offline',
      builder: (context, state) => const OfflineScreen(),
    ),

    // ── Main Shell with 5 Persistent Bottom Nav Tabs ────────────────────────
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return BottomNavShell(navigationShell: navigationShell);
      },
      branches: [
        // Tab 0: Home
        StatefulShellBranch(
          navigatorKey: _homeNavigatorKey,
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),

        // Tab 1: Explore
        StatefulShellBranch(
          navigatorKey: _exploreNavigatorKey,
          routes: [
            GoRoute(
              path: '/explore',
              builder: (context, state) => ExploreScreen(
                searchQuery: state.uri.queryParameters['q'],
              ),
            ),
          ],
        ),

        // Tab 2: Chat
        StatefulShellBranch(
          navigatorKey: _chatNavigatorKey,
          routes: [
            GoRoute(
              path: '/chat',
              builder: (context, state) => const ChatScreen(),
            ),
          ],
        ),

        // Tab 3: Cart
        StatefulShellBranch(
          navigatorKey: _cartNavigatorKey,
          routes: [
            GoRoute(
              path: '/cart',
              builder: (context, state) => const CartScreen(),
            ),
          ],
        ),

        // Tab 4: Profile
        StatefulShellBranch(
          navigatorKey: _profileNavigatorKey,
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ];

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(
      authStateProvider,
      (_, _) => notifyListeners(),
    );
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final authState = _ref.read(authStateProvider);
    final status = authState.status;
    final loc = state.uri.path;

    // While session is restoring on app start, allow splash & onboarding
    if (status == AuthStatus.initial || status == AuthStatus.loading) {
      if (loc == '/splash' || loc == '/onboarding') return null;
      return null;
    }

    final isAuthenticated = authState.isAuthenticated;
    final isAuthRoute = loc == '/login' ||
        loc == '/register' ||
        loc == '/forgot-password' ||
        loc == '/splash' ||
        loc == '/onboarding';

    // If not authenticated and trying to access protected screen -> redirect to /login
    if (!isAuthenticated) {
      return isAuthRoute ? null : '/login';
    }

    // Authenticated user
    final isSeller = authState.isSeller;

    // If on an auth route, redirect to role home
    if (isAuthRoute) {
      return isSeller ? '/seller/dashboard' : '/home';
    }

    // Role-based route guard:
    // If a customer attempts to access seller routes (/seller/...)
    if (!isSeller && loc.startsWith('/seller')) {
      return '/home';
    }

    // If a seller is on customer home (/home), redirect to seller dashboard
    if (isSeller && loc == '/home') {
      return '/seller/dashboard';
    }

    return null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: _routes,
  );
});

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: _routes,
);

