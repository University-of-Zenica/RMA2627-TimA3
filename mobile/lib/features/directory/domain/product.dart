import 'currency_code.dart';

/// Odgovara backend `ProductDto`.
class Product {
  const Product({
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
}
