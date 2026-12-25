import '../models/product.dart';
import '../models/product_page.dart';
import 'api_client.dart';

class ProductRepository {
  ProductRepository(this._api);

  final ApiClient _api;

  Future<ProductPage> fetchProducts({int limit = 20, int skip = 0, String? category}) async {
    final path = category == null ? '/products' : '/products/category/$category';
    final json = await _api.get(path, query: {'limit': limit, 'skip': skip});
    return ProductPage.fromJson(json as Map<String, dynamic>);
  }

  Future<ProductPage> search(String query, {int limit = 20, int skip = 0}) async {
    final json = await _api.get(
      '/products/search',
      query: {'q': query, 'limit': limit, 'skip': skip},
    );
    return ProductPage.fromJson(json as Map<String, dynamic>);
  }

  Future<List<String>> fetchCategories() async {
    final json = await _api.get('/products/category-list');
    return (json as List).cast<String>();
  }

  Future<Product> fetchProduct(int id) async {
    final json = await _api.get('/products/$id');
    return Product.fromJson(json as Map<String, dynamic>);
  }
}
