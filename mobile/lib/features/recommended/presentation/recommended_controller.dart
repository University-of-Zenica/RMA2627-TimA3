import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../data/recommended_api_repository.dart';
import '../domain/fuel_price.dart';
import '../domain/fuel_type.dart';
import '../domain/recommend_fuel_stop.dart';
import '../domain/recommended_option.dart';
import '../domain/recommended_repository.dart';
import '../domain/station.dart';
import 'recommended_ui_state.dart';

final recommendedRepositoryProvider = Provider<RecommendedRepository>((ref) {
  return RecommendedApiRepository(ref.watch(dioProvider));
});

final recommendedControllerProvider =
    AsyncNotifierProvider<RecommendedController, RecommendedUiState>(
  RecommendedController.new,
);

class RecommendedController extends AsyncNotifier<RecommendedUiState> {
  /// Seed grad Zenica (`DbSeeder`). Aplikacija nema geolokacijski paket.
  static const _defaultLatitude = 44.2034;
  static const _defaultLongitude = 17.9078;
  static const _defaultLiters = 40.0;

  @override
  Future<RecommendedUiState> build() => _bootstrap();

  Future<void> setVehicleConsumption(double litersPer100Km) async {
    final current = state.asData?.value;
    if (current == null) return;
    await _reload(
      current.copyWith(consumptionLitersPer100Km: litersPer100Km),
    );
  }

  Future<void> selectFuelType(FuelType fuelType) async {
    final current = state.asData?.value;
    if (current == null || current.selectedFuelType.id == fuelType.id) return;
    await _reload(current.copyWith(selectedFuelType: fuelType));
  }

  Future<void> setLitersToRefuel(double liters) async {
    final current = state.asData?.value;
    if (current == null || current.litersToRefuel == liters) return;
    await _reload(current.copyWith(litersToRefuel: liters));
  }

  Future<RecommendedUiState> _bootstrap() async {
    final repository = ref.read(recommendedRepositoryProvider);
    final fuelTypes = await repository.fetchFuelTypes();
    if (fuelTypes.isEmpty) {
      throw StateError('Nema tipova goriva za preporuku.');
    }

    final selected = fuelTypes.firstWhere(
      (type) => type.code == 'BMB95' || type.name == 'BMB 95',
      orElse: () => fuelTypes.first,
    );

    final draft = RecommendedUiState(
      fuelTypes: fuelTypes,
      selectedFuelType: selected,
      litersToRefuel: _defaultLiters,
      consumptionLitersPer100Km: ApiConstants.demoConsumptionLitersPer100Km,
      currentLatitude: _defaultLatitude,
      currentLongitude: _defaultLongitude,
    );

    return _load(draft);
  }

  Future<void> _reload(RecommendedUiState next) async {
    state = AsyncData(next.copyWith(isRefreshing: true));
    try {
      state = AsyncData(await _load(next));
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  Future<RecommendedUiState> _load(RecommendedUiState draft) async {
    final repository = ref.read(recommendedRepositoryProvider);

    final results = await Future.wait([
      repository.recommendFuelStop(
        vehicleId: ApiConstants.demoVehicleId,
        fuelTypeId: draft.selectedFuelType.id,
        currentLatitude: draft.currentLatitude,
        currentLongitude: draft.currentLongitude,
        litersToRefuel: draft.litersToRefuel,
      ),
      repository.fetchPrices(fuelTypeId: draft.selectedFuelType.id),
      repository.fetchStations(),
    ]);

    final best = results[0] as RecommendFuelStop;
    final prices = results[1] as List<FuelPrice>;
    final stations = results[2] as List<Station>;

    final options = _buildOptions(
      prices: prices,
      stations: stations,
      currentLatitude: draft.currentLatitude,
      currentLongitude: draft.currentLongitude,
      litersToRefuel: draft.litersToRefuel,
      consumptionLitersPer100Km: draft.consumptionLitersPer100Km,
    )..sort((a, b) => a.estimatedFuelCost.compareTo(b.estimatedFuelCost));

    final extraTripCost = _extraTripCost(
      estimatedFuelCost: best.estimatedFuelCost,
      fuelPrice: best.fuelPrice,
      litersToRefuel: draft.litersToRefuel,
    );

    final savingsVsAverage = _savingsVsAverage(
      best: best,
      options: options,
    );

    return draft.copyWith(
      best: best,
      otherOptions: [
        for (final option in options)
          if (option.stationId != best.stationId) option,
      ],
      extraTripCost: extraTripCost,
      savingsVsAverage: savingsVsAverage,
      isRefreshing: false,
    );
  }

  List<RecommendedOption> _buildOptions({
    required List<FuelPrice> prices,
    required List<Station> stations,
    required double currentLatitude,
    required double currentLongitude,
    required double litersToRefuel,
    required double consumptionLitersPer100Km,
  }) {
    final stationsById = {for (final station in stations) station.id: station};
    final options = <RecommendedOption>[];

    for (final price in prices) {
      final station = stationsById[price.stationId];
      if (station == null) continue;

      final detourKm = _round1(
        _distanceKm(
          currentLatitude,
          currentLongitude,
          station.latitude,
          station.longitude,
        ),
      );
      final extraFuel =
          (detourKm / 100.0) * consumptionLitersPer100Km;
      final estimatedFuelCost = _round2(
        (litersToRefuel + extraFuel) * price.amount,
      );

      options.add(
        RecommendedOption(
          stationId: price.stationId,
          stationName: price.stationName,
          fuelPrice: price.amount,
          detourKm: detourKm,
          estimatedFuelCost: estimatedFuelCost,
          latitude: station.latitude,
          longitude: station.longitude,
        ),
      );
    }

    return options;
  }

  double? _extraTripCost({
    required double estimatedFuelCost,
    required double fuelPrice,
    required double litersToRefuel,
  }) {
    return _round2(estimatedFuelCost - litersToRefuel * fuelPrice);
  }

  double? _savingsVsAverage({
    required RecommendFuelStop best,
    required List<RecommendedOption> options,
  }) {
    if (options.isEmpty) return null;
    final average = options
            .map((option) => option.estimatedFuelCost)
            .reduce((a, b) => a + b) /
        options.length;
    return _round2(average - best.estimatedFuelCost);
  }

  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  double _toRad(double deg) => deg * math.pi / 180.0;

  double _round1(double value) => double.parse(value.toStringAsFixed(1));

  double _round2(double value) => double.parse(value.toStringAsFixed(2));
}
