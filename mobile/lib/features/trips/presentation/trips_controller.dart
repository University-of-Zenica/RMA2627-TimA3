import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../data/trip_api_repository.dart';
import '../domain/route_optimization.dart';
import '../domain/trip_place.dart';
import '../domain/trip_plan.dart';
import '../domain/trip_repository.dart';
import 'trips_ui_state.dart';

final tripRepositoryProvider = Provider<TripRepository>((ref) {
  return TripApiRepository(ref.watch(dioProvider));
});

final tripsControllerProvider =
    AsyncNotifierProvider<TripsController, TripsUiState>(TripsController.new);

class TripsController extends AsyncNotifier<TripsUiState> {
  static const _defaultOrigin = TripPlace(
    label: 'Sarajevo',
    latitude: 43.8563,
    longitude: 18.4131,
  );

  static const _defaultDestination = TripPlace(
    label: 'Dubrovnik',
    latitude: 42.6507,
    longitude: 18.0944,
  );

  static const _defaultVehicle = VehicleInfo(
    id: ApiConstants.demoVehicleId,
    label: ApiConstants.demoVehicleLabel,
    consumptionLitersPer100Km: ApiConstants.demoConsumptionLitersPer100Km,
  );

  @override
  Future<TripsUiState> build() => _bootstrap();

  Future<void> selectDayCount(int days) async {
    final current = state.asData?.value;
    if (current == null || current.dayCount == days) return;
    await _replan(
      current.copyWith(dayCount: days, selectedDay: 1),
    );
  }

  Future<void> selectOptimization(RouteOptimization optimization) async {
    final current = state.asData?.value;
    if (current == null || current.optimization == optimization) return;
    await _replan(current.copyWith(optimization: optimization));
  }

  Future<void> setOrigin(TripPlace place) async {
    final current = state.asData?.value;
    if (current == null) return;
    await _replan(current.copyWith(origin: place, selectedDay: 1));
  }

  Future<void> setDestination(TripPlace place) async {
    final current = state.asData?.value;
    if (current == null) return;
    await _replan(current.copyWith(destination: place, selectedDay: 1));
  }

  Future<void> setVehicleConsumption(double litersPer100Km) async {
    final current = state.asData?.value;
    if (current == null) return;
    final vehicle = current.vehicle.copyWith(
      consumptionLitersPer100Km: litersPer100Km,
    );
    await _replan(current.copyWith(vehicle: vehicle));
  }

  void selectDay(int dayNumber) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(selectedDay: dayNumber));
  }

  Future<List<TripPlace>> searchPlaces(String query) {
    return ref.read(tripRepositoryProvider).searchPlaces(query);
  }

  Future<TripsUiState> _bootstrap() async {
    final repository = ref.read(tripRepositoryProvider);
    final cities = await repository.fetchCities();

    final origin = cities
            .where((c) => c.name.toLowerCase() == 'sarajevo')
            .map(
              (c) => TripPlace(
                label: c.name,
                latitude: c.latitude,
                longitude: c.longitude,
              ),
            )
            .firstOrNull ??
        _defaultOrigin;

    final draft = TripsUiState(
      origin: origin,
      destination: _defaultDestination,
      vehicle: _defaultVehicle,
      dayCount: 3,
      optimization: RouteOptimization.cheapest,
      cities: cities,
      selectedDay: 1,
    );

    final plan = await repository.planTrip(
      origin: draft.origin,
      destination: draft.destination,
      dayCount: draft.dayCount,
      vehicle: draft.vehicle,
      optimization: draft.optimization,
    );

    return draft.copyWith(plan: plan);
  }

  Future<void> _replan(TripsUiState next) async {
    state = AsyncData(next.copyWith(isRefreshing: true));
    try {
      final plan = await ref.read(tripRepositoryProvider).planTrip(
            origin: next.origin,
            destination: next.destination,
            dayCount: next.dayCount,
            vehicle: next.vehicle,
            optimization: next.optimization,
          );
      state = AsyncData(
        next.copyWith(plan: plan, isRefreshing: false, selectedDay: 1),
      );
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }
}
