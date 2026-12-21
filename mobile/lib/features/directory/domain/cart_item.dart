import 'currency_code.dart';

/// Odgovara backend `CartItemDto`.
class CartItem {
  const CartItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.currency,
  });

  final String id;
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final CurrencyCode currency;

  double get lineTotal => quantity * unitPrice;
}
