import '../../../core/network/api_client.dart';
import '../domain/fuel_price_repository.dart';
import '../domain/fuel_station.dart';
import 'models/fuel_station_model.dart';

/// HTTP adapter za cijene pumpi:
/// `GET /api/map/cities`, `GET /api/prices/cards`.
class FuelPriceApiRepository implements FuelPriceRepository {
  FuelPriceApiRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;
  List<_CityRef>? _cities;

  @override
  Future<List<String>> fetchCities() async {
    final cities = await _loadCities();
    return [for (final city in cities) city.name];
  }

  @override
  Future<List<FuelStation>> fetchStations({required String city}) async {
    final cities = await _loadCities();
    final match = cities.where((item) => item.name == city).firstOrNull;

    final response = await _apiClient.dio.get<List<dynamic>>(
      '/api/prices/cards',
      queryParameters: {
        if (match != null) 'cityId': match.id,
        if (match != null) 'lat': match.latitude,
        if (match != null) 'lng': match.longitude,
      },
    );

    return [
      for (final item in _asJsonList(response.data, '/api/prices/cards'))
        FuelStationModel.fromJson(_withDistance(item)).toDomain(),
    ];
  }

  Future<List<_CityRef>> _loadCities() async {
    final cached = _cities;
    if (cached != null) return cached;

    final response = await _apiClient.dio.get<List<dynamic>>('/api/map/cities');
    final cities = [
      for (final item in _asJsonList(response.data, '/api/map/cities'))
        _CityRef.fromJson(item),
    ];
    _cities = cities;
    return cities;
  }

  Map<String, dynamic> _withDistance(Map<String, dynamic> json) {
    return {
      ...json,
      'distanceKm': json['distanceKm'] ?? 0,
    };
  }

  List<Map<String, dynamic>> _asJsonList(Object? data, String path) {
    if (data is! List) {
      throw StateError('Prazan ili neispravan odgovor za GET $path');
    }

    return [
      for (final item in data) _asJsonMap(item, path),
    ];
  }

  Map<String, dynamic> _asJsonMap(Object? data, String path) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw StateError('Prazan ili neispravan odgovor za $path');
  }
}

class _CityRef {
  const _CityRef({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;

  factory _CityRef.fromJson(Map<String, dynamic> json) {
    return _CityRef(
      id: json['id'] as String,
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}
