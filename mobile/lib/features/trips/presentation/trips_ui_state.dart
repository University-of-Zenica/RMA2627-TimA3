import '../domain/route_optimization.dart';
import '../domain/trip_place.dart';
import '../domain/trip_plan.dart';

class TripsUiState {
  const TripsUiState({
    required this.origin,
    required this.destination,
    required this.vehicle,
    required this.dayCount,
    required this.optimization,
    required this.cities,
    required this.selectedDay,
    this.plan,
    this.isRefreshing = false,
  });

  final TripPlace origin;
  final TripPlace destination;
  final VehicleInfo vehicle;
  final int dayCount;
  final RouteOptimization optimization;
  final List<MapCity> cities;
  final int selectedDay;
  final TripPlan? plan;
  final bool isRefreshing;

  TripsUiState copyWith({
    TripPlace? origin,
    TripPlace? destination,
    VehicleInfo? vehicle,
    int? dayCount,
    RouteOptimization? optimization,
    List<MapCity>? cities,
    int? selectedDay,
    TripPlan? plan,
    bool? isRefreshing,
    bool clearPlan = false,
  }) {
    return TripsUiState(
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      vehicle: vehicle ?? this.vehicle,
      dayCount: dayCount ?? this.dayCount,
      optimization: optimization ?? this.optimization,
      cities: cities ?? this.cities,
      selectedDay: selectedDay ?? this.selectedDay,
      plan: clearPlan ? null : (plan ?? this.plan),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}
