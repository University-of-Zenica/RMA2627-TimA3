import '../../../../core/network/api_client.dart';
import '../../domain/cart.dart';
import '../../domain/directory_repository.dart';
import '../../domain/product.dart';
import '../../domain/product_category.dart';
import '../models/cart_model.dart';
import '../models/product_category_model.dart';
import '../models/product_model.dart';

/// HTTP adapter za katalog i korpu:
/// `GET /api/products/categories`, `GET /api/products`,
/// `GET /api/cart`, `POST /api/cart/items`.
class DirectoryApiRepository implements DirectoryRepository {
  DirectoryApiRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<List<ProductCategory>> fetchCategories() async {
    final response = await _apiClient.dio.get<List<dynamic>>(
      '/api/products/categories',
    );

    return [
      for (final item in _asJsonList(response.data, '/api/products/categories'))
        ProductCategoryModel.fromJson(item).toDomain(),
    ];
  }

  @override
  Future<List<Product>> fetchProducts({
    String? categoryId,
    String? stationId,
  }) async {
    final response = await _apiClient.dio.get<List<dynamic>>(
      '/api/products',
      queryParameters: {
        'categoryId': ?categoryId,
        'stationId': ?stationId,
      },
    );

    return [
      for (final item in _asJsonList(response.data, '/api/products'))
        ProductModel.fromJson(item).toDomain(),
    ];
  }

  @override
  Future<Cart> fetchCart() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>('/api/cart');
    return CartModel.fromJson(_asJsonMap(response.data, '/api/cart')).toDomain();
  }

  @override
  Future<Cart> addCartItem({
    required String productId,
    int quantity = 1,
  }) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '/api/cart/items',
      data: {
        'productId': productId,
        'quantity': quantity,
      },
    );

    return CartModel.fromJson(
      _asJsonMap(response.data, '/api/cart/items'),
    ).toDomain();
  }

  List<Map<String, dynamic>> _asJsonList(Object? data, String path) {
    if (data is! List) {
      throw StateError('Prazan ili neispravan odgovor za GET $path');
    }

    return [
      for (final item in data) _asJsonMap(item, path),
    ];
  }

  Map<String, dynamic> _asJsonMap(Object? data, String path) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw StateError('Prazan ili neispravan odgovor za $path');
  }
}
