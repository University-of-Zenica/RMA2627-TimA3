import '../../domain/currency_code.dart';
import '../../domain/product.dart';
import 'currency_code_json.dart';

/// JSON oblik backend `ProductDto` (camelCase, enumi kao brojevi).
class ProductModel {
  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    this.stationId,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    this.imageUrl,
  });

  final String id;
  final String categoryId;
  final String categoryName;
  final String? stationId;
  final String name;
  final String description;
  final double price;
  final CurrencyCode currency;
  final String? imageUrl;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String,
      stationId: json['stationId'] as String?,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      currency: currencyCodeFromJson(json['currency']),
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Product toDomain() {
    return Product(
      id: id,
      categoryId: categoryId,
      categoryName: categoryName,
      stationId: stationId,
      name: name,
      description: description,
      price: price,
      currency: currency,
      imageUrl: imageUrl,
    );
  }
}
