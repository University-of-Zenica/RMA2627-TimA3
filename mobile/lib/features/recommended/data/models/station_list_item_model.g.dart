// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station_list_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StationListItemDtoModel _$StationListItemDtoModelFromJson(
  Map<String, dynamic> json,
) => StationListItemDtoModel(
  id: json['id'] as String,
  name: json['name'] as String,
  brandName: json['brandName'] as String,
  cityId: json['cityId'] as String,
  cityName: json['cityName'] as String,
  address: json['address'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  openingHours: json['openingHours'] as String,
);

Map<String, dynamic> _$StationListItemDtoModelToJson(
  StationListItemDtoModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'brandName': instance.brandName,
  'cityId': instance.cityId,
  'cityName': instance.cityName,
  'address': instance.address,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'openingHours': instance.openingHours,
};
