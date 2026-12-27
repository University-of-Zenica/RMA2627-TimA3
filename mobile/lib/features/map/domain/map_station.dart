import '../../prices/domain/fuel_type.dart';

class MapStation {
  const MapStation({
    required this.id,
    required this.name,
    required this.brand,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.prices,
    this.distanceKm,
    this.openingHours = '',
    this.address = '',
  });

  final String id;
  final String name;
  final String brand;
  final String city;
  final double latitude;
  final double longitude;
  final Map<FuelType, double> prices;
  final double? distanceKm;
  final String openingHours;
  final String address;

  double? priceOf(FuelType type) => prices[type];

  double? priceFor(FuelCategory category) => prices[category.primaryFuel];

  MapStation copyWith({
    double? distanceKm,
    Map<FuelType, double>? prices,
    String? openingHours,
  }) {
    return MapStation(
      id: id,
      name: name,
      brand: brand,
      city: city,
      latitude: latitude,
      longitude: longitude,
      prices: prices ?? this.prices,
      distanceKm: distanceKm ?? this.distanceKm,
      openingHours: openingHours ?? this.openingHours,
      address: address,
    );
  }
}
