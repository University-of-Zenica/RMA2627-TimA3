import 'route_optimization.dart';
import 'trip_place.dart';
import 'trip_plan.dart';

abstract class TripRepository {
  Future<List<MapCity>> fetchCities();

  Future<List<TripPlace>> searchPlaces(String query);

  Future<TripPlan> planTrip({
    required TripPlace origin,
    required TripPlace destination,
    required int dayCount,
    required VehicleInfo vehicle,
    required RouteOptimization optimization,
  });
}
