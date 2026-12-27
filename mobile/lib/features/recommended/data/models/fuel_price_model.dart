import 'package:json_annotation/json_annotation.dart';

import '../../domain/fuel_price.dart';

part 'fuel_price_model.g.dart';

@JsonSerializable()
class FuelPriceDtoModel {
  const FuelPriceDtoModel({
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
  final int category;
  final double amount;
  final int currency;
  final DateTime observedAt;
  final String source;

  factory FuelPriceDtoModel.fromJson(Map<String, dynamic> json) =>
      _$FuelPriceDtoModelFromJson(json);

  Map<String, dynamic> toJson() => _$FuelPriceDtoModelToJson(this);

  FuelPrice toDomain() => FuelPrice(
        id: id,
        stationId: stationId,
        stationName: stationName,
        cityId: cityId,
        cityName: cityName,
        fuelTypeId: fuelTypeId,
        fuelTypeName: fuelTypeName,
        category: category,
        amount: amount,
        currency: currency,
        observedAt: observedAt,
        source: source,
      );
}
