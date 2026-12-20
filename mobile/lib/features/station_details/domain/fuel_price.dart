import 'currency_code.dart';
import 'fuel_category_type.dart';

/// Odgovara backend `FuelPriceDto`.
class FuelPrice {
  const FuelPrice({
    required this.id,
    required this.stationId,
    required this.stationName,
    required this.cityId,
    required this.cityName,
    required this.fuelTypeId,
    required this.fuelTypeName,
    required this.category,
    required this.amount,
    required this.currency,
    required this.observedAt,
    required this.source,
  });

  final String id;
  final String stationId;
  final String stationName;
  final String cityId;
  final String cityName;
  final String fuelTypeId;
  final String fuelTypeName;
  final FuelCategoryType category;
  final double amount;
  final CurrencyCode currency;
  final DateTime observedAt;
  final String source;
}
