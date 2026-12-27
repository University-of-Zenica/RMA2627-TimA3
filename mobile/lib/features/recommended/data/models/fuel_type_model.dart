import 'package:json_annotation/json_annotation.dart';

import '../../domain/fuel_type.dart';

part 'fuel_type_model.g.dart';

@JsonSerializable()
class FuelTypeDtoModel {
  const FuelTypeDtoModel({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
  });

  final String id;
  final String code;
  final String name;
  final int category;

  factory FuelTypeDtoModel.fromJson(Map<String, dynamic> json) =>
      _$FuelTypeDtoModelFromJson(json);

  Map<String, dynamic> toJson() => _$FuelTypeDtoModelToJson(this);

  FuelType toDomain() => FuelType(
        id: id,
        code: code,
        name: name,
        category: category,
      );
}
