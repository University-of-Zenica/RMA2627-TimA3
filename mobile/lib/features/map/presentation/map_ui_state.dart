import '../../prices/domain/fuel_type.dart';
import '../domain/map_city.dart';
import '../domain/map_station.dart';
import '../domain/place_hit.dart';
import '../domain/route_preview.dart';

class MapUiState {
  const MapUiState({
    required this.cities,
    required this.city,
    required this.stations,
    required this.category,
    this.selectedStationId,
    this.destination,
    this.route,
    this.warning,
    this.searching = false,
    this.routing = false,
    this.searchResults = const [],
    this.userLatitude,
    this.userLongitude,
  });

  final List<MapCity> cities;
  final MapCity city;
  final List<MapStation> stations;
  final FuelCategory category;
  final String? selectedStationId;
  final PlaceHit? destination;
  final RoutePreview? route;
  final String? warning;
  final bool searching;
  final bool routing;
  final List<PlaceHit> searchResults;
  final double? userLatitude;
  final double? userLongitude;

  MapStation? get selectedStation {
    if (stations.isEmpty) return null;
    for (final station in stations) {
      if (station.id == selectedStationId) return station;
    }
    return cheapestStation ?? stations.first;
  }

  MapStation? get cheapestStation {
    MapStation? cheapest;
    double? best;
    for (final station in stations) {
      final price = station.priceFor(category);
      if (price == null) continue;
      if (best == null || price < best) {
        best = price;
        cheapest = station;
      }
    }
    return cheapest;
  }

  MapUiState copyWith({
    List<MapCity>? cities,
    MapCity? city,
    List<MapStation>? stations,
    FuelCategory? category,
    String? selectedStationId,
    PlaceHit? destination,
    RoutePreview? route,
    String? warning,
    bool? searching,
    bool? routing,
    List<PlaceHit>? searchResults,
    double? userLatitude,
    double? userLongitude,
    bool clearDestination = false,
    bool clearRoute = false,
    bool clearWarning = false,
  }) {
    return MapUiState(
      cities: cities ?? this.cities,
      city: city ?? this.city,
      stations: stations ?? this.stations,
      category: category ?? this.category,
      selectedStationId: selectedStationId ?? this.selectedStationId,
      destination: clearDestination ? null : destination ?? this.destination,
      route: clearRoute ? null : route ?? this.route,
      warning: clearWarning ? null : warning ?? this.warning,
      searching: searching ?? this.searching,
      routing: routing ?? this.routing,
      searchResults: searchResults ?? this.searchResults,
      userLatitude: userLatitude ?? this.userLatitude,
      userLongitude: userLongitude ?? this.userLongitude,
    );
  }
}
