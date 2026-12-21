import 'cart_item.dart';

/// Odgovara backend `CartDto`.
class Cart {
  const Cart({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
  });

  final String id;
  final String userId;
  final List<CartItem> items;
  final double total;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
}
