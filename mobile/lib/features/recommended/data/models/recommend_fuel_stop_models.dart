import 'package:json_annotation/json_annotation.dart';

import '../../domain/recommend_fuel_stop.dart';

part 'recommend_fuel_stop_models.g.dart';

@JsonSerializable()
class RecommendFuelStopRequestModel {
  const RecommendFuelStopRequestModel({
    this.vehicleId,
    this.fuelTypeId,
    required this.currentLatitude,
    required this.currentLongitude,
    this.litersToRefuel,
    this.consumptionLitersPer100Km,
  });

  final String? vehicleId;
  final String? fuelTypeId;
  final double currentLatitude;
  final double currentLongitude;
  final double? litersToRefuel;
  final double? consumptionLitersPer100Km;

  factory RecommendFuelStopRequestModel.fromJson(Map<String, dynamic> json) =>
      _$RecommendFuelStopRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$RecommendFuelStopRequestModelToJson(this);
}

@JsonSerializable()
class RecommendFuelStopDtoModel {
  const RecommendFuelStopDtoModel({
    required this.stationId,
    required this.stationName,
    required this.cityName,
    required this.latitude,
    required this.longitude,
    required this.fuelPrice,
    required this.currency,
    required this.detourKm,
    required this.estimatedFuelCost,
    required this.explanation,
  });

  final String stationId;
  final String stationName;
  final String cityName;
  final double latitude;
  final double longitude;
  final double fuelPrice;
  final int currency;
  final double detourKm;
  final double estimatedFuelCost;
  final String explanation;

  factory RecommendFuelStopDtoModel.fromJson(Map<String, dynamic> json) =>
      _$RecommendFuelStopDtoModelFromJson(json);

  Map<String, dynamic> toJson() => _$RecommendFuelStopDtoModelToJson(this);

  RecommendFuelStop toDomain() => RecommendFuelStop(
        stationId: stationId,
        stationName: stationName,
        cityName: cityName,
        latitude: latitude,
        longitude: longitude,
        fuelPrice: fuelPrice,
        currency: currency,
        detourKm: detourKm,
        estimatedFuelCost: estimatedFuelCost,
        explanation: explanation,
      );
}
