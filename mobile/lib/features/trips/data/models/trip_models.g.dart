// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateTripRequestModel _$CreateTripRequestModelFromJson(
  Map<String, dynamic> json,
) => CreateTripRequestModel(
  name: json['name'] as String,
  originLabel: json['originLabel'] as String,
  destinationLabel: json['destinationLabel'] as String,
  originLatitude: (json['originLatitude'] as num).toDouble(),
  originLongitude: (json['originLongitude'] as num).toDouble(),
  destinationLatitude: (json['destinationLatitude'] as num).toDouble(),
  destinationLongitude: (json['destinationLongitude'] as num).toDouble(),
  startDate: json['startDate'] as String,
  dayCount: (json['dayCount'] as num).toInt(),
);

Map<String, dynamic> _$CreateTripRequestModelToJson(
  CreateTripRequestModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'originLabel': instance.originLabel,
  'destinationLabel': instance.destinationLabel,
  'originLatitude': instance.originLatitude,
  'originLongitude': instance.originLongitude,
  'destinationLatitude': instance.destinationLatitude,
  'destinationLongitude': instance.destinationLongitude,
  'startDate': instance.startDate,
  'dayCount': instance.dayCount,
};

TripStopDtoModel _$TripStopDtoModelFromJson(Map<String, dynamic> json) =>
    TripStopDtoModel(
      id: json['id'] as String,
      stationId: json['stationId'] as String?,
      stationName: json['stationName'] as String?,
      sequence: (json['sequence'] as num).toInt(),
      kind: json['kind'] as String,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$TripStopDtoModelToJson(TripStopDtoModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'stationId': instance.stationId,
      'stationName': instance.stationName,
      'sequence': instance.sequence,
      'kind': instance.kind,
      'note': instance.note,
    };

TripStageDtoModel _$TripStageDtoModelFromJson(Map<String, dynamic> json) =>
    TripStageDtoModel(
      id: json['id'] as String,
      dayNumber: (json['dayNumber'] as num).toInt(),
      fromLabel: json['fromLabel'] as String,
      toLabel: json['toLabel'] as String,
      distanceKm: (json['distanceKm'] as num).toDouble(),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      stops: (json['stops'] as List<dynamic>)
          .map((e) => TripStopDtoModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TripStageDtoModelToJson(TripStageDtoModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'dayNumber': instance.dayNumber,
      'fromLabel': instance.fromLabel,
      'toLabel': instance.toLabel,
      'distanceKm': instance.distanceKm,
      'durationMinutes': instance.durationMinutes,
      'stops': instance.stops,
    };

TripDtoModel _$TripDtoModelFromJson(Map<String, dynamic> json) => TripDtoModel(
  id: json['id'] as String,
  name: json['name'] as String,
  originLabel: json['originLabel'] as String,
  destinationLabel: json['destinationLabel'] as String,
  startDate: json['startDate'] as String,
  dayCount: (json['dayCount'] as num).toInt(),
  stages: (json['stages'] as List<dynamic>)
      .map((e) => TripStageDtoModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$TripDtoModelToJson(TripDtoModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'originLabel': instance.originLabel,
      'destinationLabel': instance.destinationLabel,
      'startDate': instance.startDate,
      'dayCount': instance.dayCount,
      'stages': instance.stages,
    };
