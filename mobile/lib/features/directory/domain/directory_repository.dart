import 'cart.dart';
import 'product.dart';
import 'product_category.dart';

/// Izvor kataloga i korpe (HTTP adapter prema backendu).
abstract class DirectoryRepository {
  /// `GET /api/products/categories`
  Future<List<ProductCategory>> fetchCategories();

  /// `GET /api/products?categoryId=&stationId=`
  Future<List<Product>> fetchProducts({
    String? categoryId,
    String? stationId,
  });

  /// `GET /api/cart`
  Future<Cart> fetchCart();

  /// `POST /api/cart/items`
  Future<Cart> addCartItem({
    required String productId,
    int quantity = 1,
  });
}
