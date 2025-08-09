class CartItem {
  final String sku;
  final String name;
  final String imageUrl;
  final double price;
  final int qty;

  CartItem({
    required this.sku,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.qty,
  });

  CartItem copyWith({int? qty}) => CartItem(
        sku: sku,
        name: name,
        imageUrl: imageUrl,
        price: price,
        qty: qty ?? this.qty,
      );

  double get lineTotal => price * qty;
}

class Cart {
  final List<CartItem> items;
  const Cart({this.items = const []});

  double get subtotal => items.fold(0, (s, i) => s + i.lineTotal);
  int get totalQty => items.fold(0, (s, i) => s + i.qty);
}
