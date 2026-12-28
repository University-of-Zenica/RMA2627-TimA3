import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/location/device_location.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_error.dart';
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

String recommendedErrorMessage(Object error) {
  if (error is DeviceLocationException) return error.message;
  return apiErrorMessage(
    error,
    fallback: 'Greška pri učitavanju preporuke. Pokušajte ponovo.',
  );
}

class RecommendedController extends AsyncNotifier<RecommendedUiState> {
  static const _defaultLiters = 40.0;

  int _requestId = 0;

  @override
  Future<RecommendedUiState> build() => _bootstrap();

  Future<void> retry() async {
    final current = state.asData?.value;
    if (current == null) {
      ref.invalidateSelf();
      return;
    }
    await _reload(current);
  }

  Future<void> setVehicleConsumption(double litersPer100Km) async {
    final current = state.asData?.value;
    if (current == null) return;
    await _reload(
      current.copyWith(consumptionLitersPer100Km: litersPer100Km),
    );
  }

  Future<void> selectFuelType(FuelType fuelType) async {
    final current = state.asData?.value;
    if (current == null || current.selectedFuelType?.id == fuelType.id) {
      return;
    }
    await _reload(current.copyWith(selectedFuelType: fuelType));
  }

  Future<void> setLitersToRefuel(double liters) async {
    final current = state.asData?.value;
    if (current == null || current.litersToRefuel == liters) return;
    await _reload(current.copyWith(litersToRefuel: liters));
  }

  Future<RecommendedUiState> _bootstrap() async {
    final repository = ref.read(recommendedRepositoryProvider);
    final results = await Future.wait<Object>([
      DeviceLocation.current(),
      repository.fetchFuelTypes(),
    ]);
    final location = results[0] as LatLng;
    final fuelTypes = results[1] as List<FuelType>;

    final draft = RecommendedUiState(
      fuelTypes: fuelTypes,
      selectedFuelType: _defaultFuelType(fuelTypes),
      litersToRefuel: _defaultLiters,
      consumptionLitersPer100Km: ApiConstants.demoConsumptionLitersPer100Km,
      currentLatitude: location.latitude,
      currentLongitude: location.longitude,
    );

    return _load(draft);
  }

  /// `RecommendFuelStopDto` ne vraća `fuelTypeId` vozila, pa se početni
  /// odabir radi po kodu iz seed-a (fallback: prvi tip sa servera).
  FuelType? _defaultFuelType(List<FuelType> fuelTypes) {
    if (fuelTypes.isEmpty) return null;
    return fuelTypes.firstWhere(
      (type) => type.code == 'BMB95',
      orElse: () => fuelTypes.first,
    );
  }

  Future<void> _reload(RecommendedUiState next) async {
    final requestId = ++_requestId;
    state = AsyncData(
      next.copyWith(isRefreshing: true, clearErrorMessage: true),
    );
    try {
      final loaded = await _load(next);
      if (requestId != _requestId) return;
      state = AsyncData(loaded);
    } catch (error) {
      if (requestId != _requestId) return;
      state = AsyncData(
        next.copyWith(
          isRefreshing: false,
          errorMessage: recommendedErrorMessage(error),
          otherOptions: const [],
          clearBest: true,
          clearExtraTripCost: true,
          clearSavingsVsAverage: true,
        ),
      );
    }
  }

  Future<RecommendedUiState> _load(RecommendedUiState draft) async {
    final fuelType = draft.selectedFuelType;
    if (fuelType == null) {
      return draft.copyWith(isRefreshing: false, clearErrorMessage: true);
    }

    final repository = ref.read(recommendedRepositoryProvider);
    final results = await Future.wait<Object?>([
      repository.recommendFuelStop(
        vehicleId: ApiConstants.demoVehicleId,
        fuelTypeId: fuelType.id,
        currentLatitude: draft.currentLatitude,
        currentLongitude: draft.currentLongitude,
        litersToRefuel: draft.litersToRefuel,
        consumptionLitersPer100Km: draft.consumptionLitersPer100Km,
      ),
      repository.fetchPrices(fuelTypeId: fuelType.id),
      repository.fetchStations(),
    ]);

    final best = results[0] as RecommendFuelStop?;
    final prices = results[1] as List<FuelPrice>;
    final stations = results[2] as List<Station>;

    if (best == null) {
      return draft.copyWith(
        otherOptions: const [],
        isRefreshing: false,
        clearBest: true,
        clearExtraTripCost: true,
        clearSavingsVsAverage: true,
        clearErrorMessage: true,
      );
    }

    final options = _buildOptions(
      prices: prices,
      stations: stations,
      currentLatitude: draft.currentLatitude,
      currentLongitude: draft.currentLongitude,
      litersToRefuel: draft.litersToRefuel,
      consumptionLitersPer100Km: draft.consumptionLitersPer100Km,
    )..sort((a, b) => a.estimatedFuelCost.compareTo(b.estimatedFuelCost));

    final savingsVsAverage = _savingsVsAverage(best: best, options: options);

    return draft.copyWith(
      best: best,
      otherOptions: [
        for (final option in options)
          if (option.stationId != best.stationId) option,
      ],
      extraTripCost: _round2(
        best.estimatedFuelCost - draft.litersToRefuel * best.fuelPrice,
      ),
      savingsVsAverage: savingsVsAverage,
      clearSavingsVsAverage: savingsVsAverage == null,
      isRefreshing: false,
      clearErrorMessage: true,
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
      final extraFuel = (detourKm / 100.0) * consumptionLitersPer100Km;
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

  double? _savingsVsAverage({
    required RecommendFuelStop best,
    required List<RecommendedOption> options,
  }) {
    if (options.length < 2) return null;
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
