// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_suggestion_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlaceSuggestionModel _$PlaceSuggestionModelFromJson(
  Map<String, dynamic> json,
) => PlaceSuggestionModel(
  placeId: json['placeId'] as String,
  name: json['name'] as String,
  address: json['address'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
);

Map<String, dynamic> _$PlaceSuggestionModelToJson(
  PlaceSuggestionModel instance,
) => <String, dynamic>{
  'placeId': instance.placeId,
  'name': instance.name,
  'address': instance.address,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};

MapCityModel _$MapCityModelFromJson(Map<String, dynamic> json) => MapCityModel(
  id: json['id'] as String,
  name: json['name'] as String,
  region: json['region'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
);

Map<String, dynamic> _$MapCityModelToJson(MapCityModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'region': instance.region,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };
