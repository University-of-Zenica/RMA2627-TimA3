import 'map_city.dart';
import 'map_station.dart';
import 'place_hit.dart';
import 'route_preview.dart';

class MapLoadResult {
  const MapLoadResult({
    required this.cities,
    required this.city,
    required this.stations,
    this.warning,
  });

  final List<MapCity> cities;
  final MapCity city;
  final List<MapStation> stations;
  final String? warning;
}

abstract class MapRepository {
  Future<MapLoadResult> loadCity({String? cityName});

  Future<MapLoadResult> loadNearby({
    required double latitude,
    required double longitude,
    required String label,
  });

  Future<List<PlaceHit>> search(String query, {required MapCity city});

  Future<PlaceHit> geocode(String address);

  Future<RoutePreview> calculateRoute({
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
    required String destinationLabel,
    double? fuelPricePerLiter,
  });
}
