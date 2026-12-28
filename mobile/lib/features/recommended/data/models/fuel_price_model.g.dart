// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fuel_price_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FuelPriceDtoModel _$FuelPriceDtoModelFromJson(Map<String, dynamic> json) =>
    FuelPriceDtoModel(
      id: json['id'] as String,
      stationId: json['stationId'] as String,
      stationName: json['stationName'] as String,
      cityId: json['cityId'] as String,
      cityName: json['cityName'] as String,
      fuelTypeId: json['fuelTypeId'] as String,
      fuelTypeName: json['fuelTypeName'] as String,
      category: (json['category'] as num).toInt(),
      amount: (json['amount'] as num).toDouble(),
      currency: (json['currency'] as num).toInt(),
      observedAt: DateTime.parse(json['observedAt'] as String),
      source: json['source'] as String,
    );

Map<String, dynamic> _$FuelPriceDtoModelToJson(FuelPriceDtoModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'stationId': instance.stationId,
      'stationName': instance.stationName,
      'cityId': instance.cityId,
      'cityName': instance.cityName,
      'fuelTypeId': instance.fuelTypeId,
      'fuelTypeName': instance.fuelTypeName,
      'category': instance.category,
      'amount': instance.amount,
      'currency': instance.currency,
      'observedAt': instance.observedAt.toIso8601String(),
      'source': instance.source,
    };
