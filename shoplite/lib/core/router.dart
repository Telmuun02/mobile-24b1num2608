import 'package:flutter/foundation.dart' show Listenable;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cloud_auth_provider.dart';
import '../screens/account_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/checkout_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/home_shell.dart';
import '../screens/login_screen.dart';
import '../screens/orders_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/profile_screen.dart';

const protectedPaths = {'/checkout', '/orders'};

GoRouter createRouter({String initialLocation = '/', AuthProvider? auth, CloudAuthProvider? cloud}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: Listenable.merge([auth, cloud]),
    redirect: (context, state) {
      final path = state.uri.path;
      if (!protectedPaths.contains(path)) return null;
      final shopLite = (auth ?? context.read<AuthProvider>()).isLoggedIn;
      final firebase = (cloud ?? context.read<CloudAuthProvider?>())?.isSignedIn ?? false;
      if (shopLite || firebase) return null;
      return Uri(path: '/login', queryParameters: {'from': path}).toString();
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/catalog', builder: (context, state) => const CatalogScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
          ]),
        ],
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) => ProductDetailScreen(
          productId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        ),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrdersScreen(),
      ),
      GoRoute(
        path: '/account',
        builder: (context, state) => const AccountScreen(),
      ),
    ],
  );
}
