import 'package:json_annotation/json_annotation.dart';

import '../../domain/fuel_station.dart';
import '../../domain/fuel_type.dart';

part 'fuel_station_model.g.dart';

@JsonSerializable()
class FuelStationModel {
  const FuelStationModel({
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
  final Map<String, double> prices;
  final DateTime updatedAt;

  factory FuelStationModel.fromJson(Map<String, dynamic> json) =>
      _$FuelStationModelFromJson(json);

  Map<String, dynamic> toJson() => _$FuelStationModelToJson(this);

  FuelStation toDomain() {
    return FuelStation(
      id: id,
      name: name,
      brand: brand,
      city: city,
      distanceKm: distanceKm,
      updatedAt: updatedAt,
      prices: {
        for (final entry in prices.entries)
          if (_fuelTypeFromKey(entry.key) != null)
            _fuelTypeFromKey(entry.key)!: entry.value,
      },
    );
  }
}

FuelType? _fuelTypeFromKey(String key) => switch (key) {
  'bmb95' => FuelType.bmb95,
  'bmb98' => FuelType.bmb98,
  'diesel' => FuelType.diesel,
  'dieselPlus' => FuelType.dieselPlus,
  'autoplin' => FuelType.autoplin,
  'cng' => FuelType.cng,
  _ => null,
};
