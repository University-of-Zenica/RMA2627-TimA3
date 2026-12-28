import 'package:dio/dio.dart';

import '../domain/fuel_price.dart';
import '../domain/fuel_type.dart';
import '../domain/recommend_fuel_stop.dart';
import '../domain/recommended_repository.dart';
import '../domain/station.dart';
import 'models/fuel_price_model.dart';
import 'models/fuel_type_model.dart';
import 'models/recommend_fuel_stop_models.dart';
import 'models/station_list_item_model.dart';

class RecommendedApiRepository implements RecommendedRepository {
  RecommendedApiRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<FuelType>> fetchFuelTypes() async {
    final response = await _dio.get<List<dynamic>>('/api/prices/fuel-types');
    return _asJsonList(response.data)
        .map(FuelTypeDtoModel.fromJson)
        .map((model) => model.toDomain())
        .toList();
  }

  @override
  Future<RecommendFuelStop?> recommendFuelStop({
    String? vehicleId,
    String? fuelTypeId,
    required double currentLatitude,
    required double currentLongitude,
    double? litersToRefuel,
    double? consumptionLitersPer100Km,
  }) async {
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.post<Map<String, dynamic>>(
        '/api/recommendations/fuel-stop',
        data: RecommendFuelStopRequestModel(
          vehicleId: vehicleId,
          fuelTypeId: fuelTypeId,
          currentLatitude: currentLatitude,
          currentLongitude: currentLongitude,
          litersToRefuel: litersToRefuel,
          consumptionLitersPer100Km: consumptionLitersPer100Km,
        ).toJson(),
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }

    final data = response.data;
    if (data == null) {
      throw StateError('Prazan odgovor za POST /api/recommendations/fuel-stop');
    }
    return RecommendFuelStopDtoModel.fromJson(data).toDomain();
  }

  @override
  Future<List<FuelPrice>> fetchPrices({String? fuelTypeId}) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/prices',
      queryParameters: {
        'fuelTypeId': ?fuelTypeId,
      },
    );
    return _asJsonList(response.data)
        .map(FuelPriceDtoModel.fromJson)
        .map((model) => model.toDomain())
        .toList();
  }

  @override
  Future<List<Station>> fetchStations() async {
    final response = await _dio.get<List<dynamic>>('/api/stations');
    return _asJsonList(response.data)
        .map(StationListItemDtoModel.fromJson)
        .map((model) => model.toDomain())
        .toList();
  }

  List<Map<String, dynamic>> _asJsonList(List<dynamic>? data) {
    return [
      for (final item in data ?? const [])
        if (item is Map<String, dynamic>) item,
    ];
  }
}
