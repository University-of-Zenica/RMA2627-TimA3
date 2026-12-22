import 'fuel_price.dart';
import 'fuel_type.dart';
import 'recommend_fuel_stop.dart';
import 'station.dart';

abstract class RecommendedRepository {
  Future<List<FuelType>> fetchFuelTypes();

  Future<RecommendFuelStop> recommendFuelStop({
    String? vehicleId,
    String? fuelTypeId,
    required double currentLatitude,
    required double currentLongitude,
    double? litersToRefuel,
  });

  Future<List<FuelPrice>> fetchPrices({String? fuelTypeId});

  Future<List<Station>> fetchStations();
}
