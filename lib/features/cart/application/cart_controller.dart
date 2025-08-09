import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../catalog/domain/product.dart';
import '../domain/cart.dart';

class CartController extends StateNotifier<Cart> {
  CartController() : super(const Cart());

  void addItemFromProduct(Product p, {int qty = 1}) {
    final idx = state.items.indexWhere((i) => i.sku == p.id);
    if (idx == -1) {
      final ni = CartItem(
        sku: p.id,
        name: p.name,
        imageUrl: p.imageUrl,
        price: p.price,
        qty: qty,
      );
      state = Cart(items: [...state.items, ni]);
    } else {
      final items = [...state.items];
      items[idx] = items[idx].copyWith(qty: items[idx].qty + qty);
      state = Cart(items: items);
    }
  }

  void updateQty(String sku, int qty) {
    final items = state.items
        .map((i) => i.sku == sku ? i.copyWith(qty: qty) : i)
        .where((i) => i.qty > 0)
        .toList();
    state = Cart(items: items);
  }

  void remove(String sku) {
    state = Cart(items: state.items.where((i) => i.sku != sku).toList());
  }

  void clear() => state = const Cart();
}

final cartControllerProvider = StateNotifierProvider<CartController, Cart>(
  (_) => CartController(),
);
