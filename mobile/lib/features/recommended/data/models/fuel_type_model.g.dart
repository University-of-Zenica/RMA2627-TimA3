// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fuel_type_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FuelTypeDtoModel _$FuelTypeDtoModelFromJson(Map<String, dynamic> json) =>
    FuelTypeDtoModel(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      category: (json['category'] as num).toInt(),
    );

Map<String, dynamic> _$FuelTypeDtoModelToJson(FuelTypeDtoModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'category': instance.category,
    };
