// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route_estimate_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RouteEstimateModel _$RouteEstimateModelFromJson(Map<String, dynamic> json) =>
    RouteEstimateModel(
      distanceKm: (json['distanceKm'] as num).toDouble(),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      provider: json['provider'] as String,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$RouteEstimateModelToJson(RouteEstimateModel instance) =>
    <String, dynamic>{
      'distanceKm': instance.distanceKm,
      'durationMinutes': instance.durationMinutes,
      'provider': instance.provider,
      'notes': instance.notes,
    };
