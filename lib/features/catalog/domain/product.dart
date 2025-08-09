class Product {
  final String id;
  final String name;
  final String imageUrl;
  final double price;
  final String? description;

  Product({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    this.description,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'].toString(),
        name: j['name'] ?? '',
        imageUrl: j['imageUrl'] ?? '',
        price: (j['price'] ?? 0).toDouble(),
        description: j['description'] as String?,
      );
}
