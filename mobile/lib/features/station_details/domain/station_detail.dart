import 'fuel_price.dart';

/// Odgovara backend `StationDetailDto`.
class StationDetail {
  const StationDetail({
    required this.id,
    required this.name,
    required this.brandName,
    required this.description,
    required this.cityId,
    required this.cityName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.openingHours,
    this.phone,
    required this.prices,
  });

  final String id;
  final String name;
  final String brandName;
  final String description;
  final String cityId;
  final String cityName;
  final String address;
  final double latitude;
  final double longitude;
  final String openingHours;
  final String? phone;
  final List<FuelPrice> prices;
}
