import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../domain/route_optimization.dart';
import '../domain/trip_place.dart';
import '../domain/trip_plan.dart';
import '../domain/trip_repository.dart';
import 'models/place_suggestion_model.dart';
import 'models/recommend_fuel_stop_models.dart';
import 'models/route_estimate_model.dart';

class TripApiRepository implements TripRepository {
  TripApiRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<MapCity>> fetchCities() async {
    final response = await _dio.get<List<dynamic>>('/api/map/cities');
    final data = response.data ?? const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(MapCityModel.fromJson)
        .map((c) => c.toDomain())
        .toList();
  }

  @override
  Future<List<TripPlace>> searchPlaces(String query) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/map/places',
      queryParameters: {'query': query},
    );
    final data = response.data ?? const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(PlaceSuggestionModel.fromJson)
        .map((p) => p.toDomain())
        .toList();
  }

  @override
  Future<TripPlan> planTrip({
    required TripPlace origin,
    required TripPlace destination,
    required int dayCount,
    required VehicleInfo vehicle,
    required RouteOptimization optimization,
  }) async {
    final days = math.max(1, dayCount);
    final cities = await fetchCities();

    final estimateResponse = await _dio.post<Map<String, dynamic>>(
      '/api/trips/estimate',
      queryParameters: {
        'originLatitude': origin.latitude,
        'originLongitude': origin.longitude,
        'destinationLatitude': destination.latitude,
        'destinationLongitude': destination.longitude,
      },
    );

    final estimate = RouteEstimateModel.fromJson(estimateResponse.data!);
    final adjusted = _adjustEstimate(estimate, optimization);
    final perDayKm = adjusted.distanceKm / days;
    final perDayMin = (adjusted.durationMinutes / days).round();

    final segments = <TripDaySegment>[];
    double priceSum = 0;
    var priceCount = 0;

    for (var day = 1; day <= days; day++) {
      final fromT = (day - 1) / days;
      final toT = day / days;
      final fromPoint = _interpolate(origin, destination, fromT);
      final toPoint = _interpolate(origin, destination, toT);

      final fromLabel = day == 1
          ? origin.label
          : _nearestLabel(fromPoint, cities, fallback: 'Etapa $day');
      final toLabel = day == days
          ? destination.label
          : _nearestLabel(toPoint, cities, fallback: 'Etapa ${day + 1}');

      final mid = _interpolate(origin, destination, (fromT + toT) / 2);
      final liters = math.max(10.0, perDayKm * vehicle.consumptionLitersPer100Km / 100);

      DayFuelStop? fuelStop;
      try {
        final recommendResponse = await _dio.post<Map<String, dynamic>>(
          '/api/recommendations/fuel-stop',
          data: RecommendFuelStopRequestModel(
            vehicleId: vehicle.id,
            currentLatitude: mid.latitude,
            currentLongitude: mid.longitude,
            litersToRefuel: liters,
          ).toJson(),
        );
        fuelStop =
            RecommendFuelStopDtoModel.fromJson(recommendResponse.data!).toDomain();
        priceSum += fuelStop.fuelPrice;
        priceCount++;
      } on DioException {
        fuelStop = null;
      }

      segments.add(
        TripDaySegment(
          dayNumber: day,
          from: TripPlace(
            label: fromLabel,
            latitude: fromPoint.latitude,
            longitude: fromPoint.longitude,
          ),
          to: TripPlace(
            label: toLabel,
            latitude: toPoint.latitude,
            longitude: toPoint.longitude,
          ),
          distanceKm: double.parse(perDayKm.toStringAsFixed(1)),
          durationMinutes: perDayMin,
          fuelStop: fuelStop,
        ),
      );
    }

    final avgPrice = priceCount == 0 ? 2.55 : priceSum / priceCount;
    final litersTotal =
        adjusted.distanceKm * vehicle.consumptionLitersPer100Km / 100;
    final fuelCost = _fuelCostFactor(optimization) * litersTotal * avgPrice;

    return TripPlan(
      dayCount: days,
      totalDistanceKm: double.parse(adjusted.distanceKm.toStringAsFixed(1)),
      totalDurationMinutes: adjusted.durationMinutes,
      estimatedFuelCostKm: double.parse(fuelCost.toStringAsFixed(0)),
      segments: segments,
    );
  }

  RouteEstimateModel _adjustEstimate(
    RouteEstimateModel estimate,
    RouteOptimization optimization,
  ) {
    return switch (optimization) {
      RouteOptimization.fastest => RouteEstimateModel(
          distanceKm: estimate.distanceKm * 1.02,
          durationMinutes: (estimate.durationMinutes * 0.92).round(),
          provider: estimate.provider,
          notes: estimate.notes,
        ),
      RouteOptimization.cheapest => RouteEstimateModel(
          distanceKm: estimate.distanceKm * 1.08,
          durationMinutes: (estimate.durationMinutes * 1.12).round(),
          provider: estimate.provider,
          notes: estimate.notes,
        ),
      RouteOptimization.balanced => estimate,
    };
  }

  double _fuelCostFactor(RouteOptimization optimization) => switch (optimization) {
        RouteOptimization.fastest => 1.08,
        RouteOptimization.cheapest => 0.94,
        RouteOptimization.balanced => 1.0,
      };

  TripPlace _interpolate(TripPlace a, TripPlace b, double t) {
    return TripPlace(
      label: '',
      latitude: a.latitude + (b.latitude - a.latitude) * t,
      longitude: a.longitude + (b.longitude - a.longitude) * t,
    );
  }

  String _nearestLabel(
    TripPlace point,
    List<MapCity> cities, {
    required String fallback,
  }) {
    if (cities.isEmpty) return fallback;

    MapCity? best;
    var bestDistance = double.infinity;
    for (final city in cities) {
      final d = _distanceKm(
        point.latitude,
        point.longitude,
        city.latitude,
        city.longitude,
      );
      if (d < bestDistance) {
        bestDistance = d;
        best = city;
      }
    }

    if (best == null || bestDistance > 80) return fallback;
    return best.name;
  }

  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  double _toRad(double deg) => deg * math.pi / 180.0;
}
