import 'package:json_annotation/json_annotation.dart';

import '../../domain/trip_place.dart';

part 'place_suggestion_model.g.dart';

@JsonSerializable()
class PlaceSuggestionModel {
  const PlaceSuggestionModel({
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  factory PlaceSuggestionModel.fromJson(Map<String, dynamic> json) =>
      _$PlaceSuggestionModelFromJson(json);

  Map<String, dynamic> toJson() => _$PlaceSuggestionModelToJson(this);

  TripPlace toDomain() => TripPlace(
        label: name,
        latitude: latitude,
        longitude: longitude,
        placeId: placeId,
      );
}

@JsonSerializable()
class MapCityModel {
  const MapCityModel({
    required this.id,
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String region;
  final double latitude;
  final double longitude;

  factory MapCityModel.fromJson(Map<String, dynamic> json) =>
      _$MapCityModelFromJson(json);

  Map<String, dynamic> toJson() => _$MapCityModelToJson(this);

  MapCity toDomain() => MapCity(
        id: id,
        name: name,
        region: region,
        latitude: latitude,
        longitude: longitude,
      );
}
