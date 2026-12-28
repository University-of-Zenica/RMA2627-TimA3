// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recommend_fuel_stop_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecommendFuelStopRequestModel _$RecommendFuelStopRequestModelFromJson(
  Map<String, dynamic> json,
) => RecommendFuelStopRequestModel(
  vehicleId: json['vehicleId'] as String?,
  fuelTypeId: json['fuelTypeId'] as String?,
  currentLatitude: (json['currentLatitude'] as num).toDouble(),
  currentLongitude: (json['currentLongitude'] as num).toDouble(),
  litersToRefuel: (json['litersToRefuel'] as num?)?.toDouble(),
  consumptionLitersPer100Km: (json['consumptionLitersPer100Km'] as num?)
      ?.toDouble(),
);

Map<String, dynamic> _$RecommendFuelStopRequestModelToJson(
  RecommendFuelStopRequestModel instance,
) => <String, dynamic>{
  'vehicleId': instance.vehicleId,
  'fuelTypeId': instance.fuelTypeId,
  'currentLatitude': instance.currentLatitude,
  'currentLongitude': instance.currentLongitude,
  'litersToRefuel': instance.litersToRefuel,
  'consumptionLitersPer100Km': instance.consumptionLitersPer100Km,
};

RecommendFuelStopDtoModel _$RecommendFuelStopDtoModelFromJson(
  Map<String, dynamic> json,
) => RecommendFuelStopDtoModel(
  stationId: json['stationId'] as String,
  stationName: json['stationName'] as String,
  cityName: json['cityName'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  fuelPrice: (json['fuelPrice'] as num).toDouble(),
  currency: (json['currency'] as num).toInt(),
  detourKm: (json['detourKm'] as num).toDouble(),
  estimatedFuelCost: (json['estimatedFuelCost'] as num).toDouble(),
  explanation: json['explanation'] as String,
);

Map<String, dynamic> _$RecommendFuelStopDtoModelToJson(
  RecommendFuelStopDtoModel instance,
) => <String, dynamic>{
  'stationId': instance.stationId,
  'stationName': instance.stationName,
  'cityName': instance.cityName,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'fuelPrice': instance.fuelPrice,
  'currency': instance.currency,
  'detourKm': instance.detourKm,
  'estimatedFuelCost': instance.estimatedFuelCost,
  'explanation': instance.explanation,
};
