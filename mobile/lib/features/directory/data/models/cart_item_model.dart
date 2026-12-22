import '../../domain/cart_item.dart';
import '../../domain/currency_code.dart';
import 'currency_code_json.dart';

/// JSON oblik backend `CartItemDto` (camelCase, enumi kao brojevi).
class CartItemModel {
  const CartItemModel({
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

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] as String,
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      currency: currencyCodeFromJson(json['currency']),
    );
  }

  CartItem toDomain() {
    return CartItem(
      id: id,
      productId: productId,
      productName: productName,
      quantity: quantity,
      unitPrice: unitPrice,
      currency: currency,
    );
  }
}
