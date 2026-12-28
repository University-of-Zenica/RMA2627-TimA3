import 'package:json_annotation/json_annotation.dart';

import '../../domain/station.dart';

part 'station_list_item_model.g.dart';

@JsonSerializable()
class StationListItemDtoModel {
  const StationListItemDtoModel({
    required this.id,
    required this.name,
    required this.brandName,
    required this.cityId,
    required this.cityName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.openingHours,
  });

  final String id;
  final String name;
  final String brandName;
  final String cityId;
  final String cityName;
  final String address;
  final double latitude;
  final double longitude;
  final String openingHours;

  factory StationListItemDtoModel.fromJson(Map<String, dynamic> json) =>
      _$StationListItemDtoModelFromJson(json);

  Map<String, dynamic> toJson() => _$StationListItemDtoModelToJson(this);

  Station toDomain() => Station(
        id: id,
        name: name,
        brandName: brandName,
        cityId: cityId,
        cityName: cityName,
        address: address,
        latitude: latitude,
        longitude: longitude,
        openingHours: openingHours,
      );
}
