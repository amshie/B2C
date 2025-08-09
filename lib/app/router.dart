import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/catalog/presentation/catalog_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/catalog/presentation/product_details_screen.dart';
import '../features/cart/presentation/cart_screen.dart';
import '../features/checkout/presentation/checkout_address_screen.dart';
import '../features/checkout/presentation/checkout_payment_screen.dart';
import '../features/checkout/presentation/checkout_summary_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => const CatalogScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: '/product/:id',
        builder: (_, s) => ProductDetailsScreen(productId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
      GoRoute(path: '/checkout/address', builder: (_, __) => const CheckoutAddressScreen()),
      GoRoute(path: '/checkout/payment', builder: (_, __) => const CheckoutPaymentScreen()),
      GoRoute(path: '/checkout/summary', builder: (_, __) => const CheckoutSummaryScreen()),
    ],
  );
});
