import 'dart:async';
import '../../../common/services/api_client.dart';
import '../domain/product.dart';

class CatalogRepository {
  CatalogRepository(this._api);
  final ApiClient _api;

  Future<List<Product>> fetchProducts({int page = 1}) async {
    final res = await _api.client.get('/products', queryParameters: {'page': page});
    final data = (res.data as List).cast<Map<String, dynamic>>();
    return data.map(Product.fromJson).toList();
  }

  Future<Product> fetchProductById(String id) async {
    final res = await _api.client.get('/products/$id');
    return Product.fromJson(res.data as Map<String, dynamic>);
  }
}
