import 'package:json_annotation/json_annotation.dart';

part 'trip_models.g.dart';

@JsonSerializable()
class CreateTripRequestModel {
  const CreateTripRequestModel({
    required this.name,
    required this.originLabel,
    required this.destinationLabel,
    required this.originLatitude,
    required this.originLongitude,
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.startDate,
    required this.dayCount,
  });

  final String name;
  final String originLabel;
  final String destinationLabel;
  final double originLatitude;
  final double originLongitude;
  final double destinationLatitude;
  final double destinationLongitude;
  final String startDate;
  final int dayCount;

  factory CreateTripRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateTripRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateTripRequestModelToJson(this);
}

@JsonSerializable()
class TripStopDtoModel {
  const TripStopDtoModel({
    required this.id,
    this.stationId,
    this.stationName,
    required this.sequence,
    required this.kind,
    this.note,
  });

  final String id;
  final String? stationId;
  final String? stationName;
  final int sequence;
  final String kind;
  final String? note;

  factory TripStopDtoModel.fromJson(Map<String, dynamic> json) =>
      _$TripStopDtoModelFromJson(json);

  Map<String, dynamic> toJson() => _$TripStopDtoModelToJson(this);
}

@JsonSerializable()
class TripStageDtoModel {
  const TripStageDtoModel({
    required this.id,
    required this.dayNumber,
    required this.fromLabel,
    required this.toLabel,
    required this.distanceKm,
    required this.durationMinutes,
    required this.stops,
  });

  final String id;
  final int dayNumber;
  final String fromLabel;
  final String toLabel;
  final double distanceKm;
  final int durationMinutes;
  final List<TripStopDtoModel> stops;

  factory TripStageDtoModel.fromJson(Map<String, dynamic> json) =>
      _$TripStageDtoModelFromJson(json);

  Map<String, dynamic> toJson() => _$TripStageDtoModelToJson(this);
}

@JsonSerializable()
class TripDtoModel {
  const TripDtoModel({
    required this.id,
    required this.name,
    required this.originLabel,
    required this.destinationLabel,
    required this.startDate,
    required this.dayCount,
    required this.stages,
  });

  final String id;
  final String name;
  final String originLabel;
  final String destinationLabel;
  final String startDate;
  final int dayCount;
  final List<TripStageDtoModel> stages;

  factory TripDtoModel.fromJson(Map<String, dynamic> json) =>
      _$TripDtoModelFromJson(json);

  Map<String, dynamic> toJson() => _$TripDtoModelToJson(this);
}
