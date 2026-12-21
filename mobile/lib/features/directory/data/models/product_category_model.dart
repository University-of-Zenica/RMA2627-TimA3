import '../../domain/product_category.dart';

/// JSON oblik backend `ProductCategoryDto` (camelCase).
class ProductCategoryModel {
  const ProductCategoryModel({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  factory ProductCategoryModel.fromJson(Map<String, dynamic> json) {
    return ProductCategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  ProductCategory toDomain() {
    return ProductCategory(
      id: id,
      name: name,
    );
  }
}
