import '../../domain/station_detail.dart';
import 'fuel_price_model.dart';

/// JSON oblik backend `StationDetailDto` (camelCase).
class StationDetailModel {
  const StationDetailModel({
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
  final List<FuelPriceModel> prices;

  factory StationDetailModel.fromJson(Map<String, dynamic> json) {
    final pricesJson = json['prices'] as List<dynamic>;
    return StationDetailModel(
      id: json['id'] as String,
      name: json['name'] as String,
      brandName: json['brandName'] as String,
      description: json['description'] as String,
      cityId: json['cityId'] as String,
      cityName: json['cityName'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      openingHours: json['openingHours'] as String,
      phone: json['phone'] as String?,
      prices: [
        for (final item in pricesJson)
          FuelPriceModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  StationDetail toDomain() {
    return StationDetail(
      id: id,
      name: name,
      brandName: brandName,
      description: description,
      cityId: cityId,
      cityName: cityName,
      address: address,
      latitude: latitude,
      longitude: longitude,
      openingHours: openingHours,
      phone: phone,
      prices: [for (final price in prices) price.toDomain()],
    );
  }
}
