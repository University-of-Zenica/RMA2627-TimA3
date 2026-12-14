import 'package:json_annotation/json_annotation.dart';

part 'route_estimate_model.g.dart';

@JsonSerializable()
class RouteEstimateModel {
  const RouteEstimateModel({
    required this.distanceKm,
    required this.durationMinutes,
    required this.provider,
    this.notes,
  });

  final double distanceKm;
  final int durationMinutes;
  final String provider;
  final String? notes;

  factory RouteEstimateModel.fromJson(Map<String, dynamic> json) =>
      _$RouteEstimateModelFromJson(json);

  Map<String, dynamic> toJson() => _$RouteEstimateModelToJson(this);
}
