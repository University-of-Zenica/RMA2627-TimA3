import '../../domain/currency_code.dart';
import '../../domain/fuel_category_type.dart';
import '../../domain/fuel_price.dart';

/// JSON oblik backend `FuelPriceDto` (camelCase, enumi kao brojevi).
class FuelPriceModel {
  const FuelPriceModel({
    required this.id,
    required this.stationId,
    required this.stationName,
    required this.cityId,
    required this.cityName,
    required this.fuelTypeId,
    required this.fuelTypeName,
    required this.category,
    required this.amount,
    required this.currency,
    required this.observedAt,
    required this.source,
  });

  final String id;
  final String stationId;
  final String stationName;
  final String cityId;
  final String cityName;
  final String fuelTypeId;
  final String fuelTypeName;
  final FuelCategoryType category;
  final double amount;
  final CurrencyCode currency;
  final DateTime observedAt;
  final String source;

  factory FuelPriceModel.fromJson(Map<String, dynamic> json) {
    return FuelPriceModel(
      id: json['id'] as String,
      stationId: json['stationId'] as String,
      stationName: json['stationName'] as String,
      cityId: json['cityId'] as String,
      cityName: json['cityName'] as String,
      fuelTypeId: json['fuelTypeId'] as String,
      fuelTypeName: json['fuelTypeName'] as String,
      category: _fuelCategoryFromJson(json['category']),
      amount: (json['amount'] as num).toDouble(),
      currency: _currencyFromJson(json['currency']),
      observedAt: DateTime.parse(json['observedAt'] as String),
      source: json['source'] as String,
    );
  }

  FuelPrice toDomain() {
    return FuelPrice(
      id: id,
      stationId: stationId,
      stationName: stationName,
      cityId: cityId,
      cityName: cityName,
      fuelTypeId: fuelTypeId,
      fuelTypeName: fuelTypeName,
      category: category,
      amount: amount,
      currency: currency,
      observedAt: observedAt,
      source: source,
    );
  }
}

/// `FuelCategoryType`: Petrol=1, Diesel=2, Lpg=3, Cng=4, Electric=5, AdBlue=6.
FuelCategoryType _fuelCategoryFromJson(Object? value) {
  final code = value is num ? value.toInt() : int.parse(value as String);
  return switch (code) {
    1 => FuelCategoryType.petrol,
    2 => FuelCategoryType.diesel,
    3 => FuelCategoryType.lpg,
    4 => FuelCategoryType.cng,
    5 => FuelCategoryType.electric,
    6 => FuelCategoryType.adBlue,
    _ => throw FormatException('Nepoznat FuelCategoryType: $value'),
  };
}

/// `CurrencyCode`: Bam=1, Eur=2.
CurrencyCode _currencyFromJson(Object? value) {
  final code = value is num ? value.toInt() : int.parse(value as String);
  return switch (code) {
    1 => CurrencyCode.bam,
    2 => CurrencyCode.eur,
    _ => throw FormatException('Nepoznat CurrencyCode: $value'),
  };
}
