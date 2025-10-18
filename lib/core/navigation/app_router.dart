import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/service_locator.dart';
import '../../presentation/blocs/try_on/try_on_cubit.dart';
import '../../presentation/screens/cart/cart_screen.dart';
import '../../presentation/screens/checkout/checkout_screen.dart';
import '../../presentation/screens/favorites/favorites_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/product/product_detail_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/shop/shop_screen.dart';
import '../../presentation/screens/try_on/try_on_screen.dart';

/// Centralized configuration of application routes using GoRouter.
class AppRouter {
  AppRouter();

  late final GoRouter router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        name: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/shop',
        name: AppRoutes.shop,
        builder: (context, state) => const ShopScreen(),
      ),
      GoRoute(
        path: '/cart',
        name: AppRoutes.cart,
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        name: AppRoutes.checkout,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/favorites',
        name: AppRoutes.favorites,
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/product/:id',
        name: AppRoutes.productDetail,
        builder: (context, state) {
          final productId = state.pathParameters['id']!;
          return ProductDetailScreen(productId: productId);
        },
      ),
      GoRoute(
        path: '/try-on',
        name: AppRoutes.tryOn,
        builder: (context, state) {
          final productId = state.uri.queryParameters['productId'];
          return BlocProvider(
            create: (_) => sl<TryOnCubit>()..initialize(productId: productId),
            child: TryOnScreen(productId: productId),
          );
        },
      ),
    ],
  );
}

/// String constants in one place to avoid typos.
class AppRoutes {
  const AppRoutes._();

  static const home = 'home';
  static const shop = 'shop';
  static const cart = 'cart';
  static const checkout = 'checkout';
  static const profile = 'profile';
  static const favorites = 'favorites';
  static const productDetail = 'product-detail';
  static const tryOn = 'try-on';
}
