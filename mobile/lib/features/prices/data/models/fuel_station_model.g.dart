// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fuel_station_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FuelStationModel _$FuelStationModelFromJson(Map<String, dynamic> json) =>
    FuelStationModel(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String,
      city: json['city'] as String,
      distanceKm: (json['distanceKm'] as num).toDouble(),
      prices: (json['prices'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$FuelStationModelToJson(FuelStationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'brand': instance.brand,
      'city': instance.city,
      'distanceKm': instance.distanceKm,
      'prices': instance.prices,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
