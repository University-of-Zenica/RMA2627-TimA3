import '../../domain/cart.dart';
import 'cart_item_model.dart';

/// JSON oblik backend `CartDto` (camelCase).
class CartModel {
  const CartModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
  });

  final String id;
  final String userId;
  final List<CartItemModel> items;
  final double total;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>;
    return CartModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      items: [
        for (final item in itemsJson)
          CartItemModel.fromJson(item as Map<String, dynamic>),
      ],
      total: (json['total'] as num).toDouble(),
    );
  }

  Cart toDomain() {
    return Cart(
      id: id,
      userId: userId,
      items: [for (final item in items) item.toDomain()],
      total: total,
    );
  }
}
