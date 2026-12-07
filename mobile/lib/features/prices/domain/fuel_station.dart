import 'fuel_type.dart';

class FuelStation {
  const FuelStation({
    required this.id,
    required this.name,
    required this.brand,
    required this.city,
    required this.distanceKm,
    required this.prices,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String brand;
  final String city;
  final double distanceKm;
  final Map<FuelType, double> prices;
  final DateTime updatedAt;

  double? priceOf(FuelType type) => prices[type];

  double primaryPrice(FuelCategory category) =>
      prices[category.primaryFuel] ?? double.infinity;
}
