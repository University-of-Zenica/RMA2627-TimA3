import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../../../core/network/api_constants.dart';
import '../../../core/network/api_error.dart';
import '../../prices/domain/fuel_type.dart';
import '../domain/map_city.dart';
import '../domain/map_repository.dart';
import '../domain/map_station.dart';
import '../domain/place_hit.dart';
import '../domain/route_preview.dart';
import 'map_fallback_catalog.dart';
import 'polyline_decoder.dart';

class MapApiRepository implements MapRepository {
  MapApiRepository(this._dio);

  static const nearbyRadiusMeters = 20000;
  static const nearbyRadiusKm = 20.0;

  final Dio _dio;

  @override
  Future<MapLoadResult> loadCity({String? cityName}) async {
    try {
      final cities = await _fetchCities();
      final city = await _resolveCity(cities, cityName ?? 'Zenica');
      final stations = await _loadStationsForArea(city);
      return MapLoadResult(cities: cities, city: city, stations: stations);
    } on DioException {
      return _fallback(
        cityName ?? 'Zenica',
        warning: 'Backend nije dostupan. Prikazane su lokalne cijene.',
      );
    } catch (_) {
      return _fallback(
        cityName ?? 'Zenica',
        warning: 'Nije moguće učitati pumpe sa servera. Prikazane su lokalne cijene.',
      );
    }
  }

  @override
  Future<MapLoadResult> loadNearby({
    required double latitude,
    required double longitude,
    required String label,
  }) async {
    try {
      final cities = await _fetchCities();
      final area = MapCity(
        id: 'nearby',
        name: label,
        latitude: latitude,
        longitude: longitude,
      );
      final stations = await _loadStationsForArea(area);
      return MapLoadResult(cities: cities, city: area, stations: stations);
    } on DioException {
      return MapLoadResult(
        cities: MapFallbackCatalog.cities,
        city: MapCity(
          id: 'nearby',
          name: label,
          latitude: latitude,
          longitude: longitude,
        ),
        stations: const [],
        warning: 'Backend nije dostupan. Mapa je pomjerena na odabranu lokaciju.',
      );
    }
  }

  @override
  Future<List<PlaceHit>> search(String query, {required MapCity city}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final hits = <PlaceHit>[];
    final lower = trimmed.toLowerCase();

    try {
      final cities = await _fetchCities();
      hits.addAll(
        cities
            .where((item) => item.name.toLowerCase().contains(lower))
            .map(
              (item) => PlaceHit(
                label: item.name,
                kind: PlaceHitKind.city,
                subtitle: 'Grad',
                latitude: item.latitude,
                longitude: item.longitude,
                cityName: item.name,
              ),
            ),
      );
    } catch (_) {
      hits.addAll(
        MapFallbackCatalog.cities
            .where((item) => item.name.toLowerCase().contains(lower))
            .map(
              (item) => PlaceHit(
                label: item.name,
                kind: PlaceHitKind.city,
                subtitle: 'Grad',
                latitude: item.latitude,
                longitude: item.longitude,
                cityName: item.name,
              ),
            ),
      );
    }

    try {
      final stations = await _loadStationsForArea(city);
      hits.addAll(
        stations
            .where(
              (station) =>
                  station.name.toLowerCase().contains(lower) ||
                  station.brand.toLowerCase().contains(lower) ||
                  station.address.toLowerCase().contains(lower),
            )
            .map(
              (station) => PlaceHit(
                label: station.name,
                kind: PlaceHitKind.station,
                subtitle: station.address.isEmpty
                    ? station.city
                    : station.address,
                latitude: station.latitude,
                longitude: station.longitude,
                stationId: station.id,
                cityName: station.city,
              ),
            ),
      );
    } catch (_) {}

    try {
      final response = await _dio.get<List<dynamic>>(
        '/api/locations/autocomplete',
        queryParameters: {'input': trimmed},
      );
      for (final item in response.data ?? const []) {
        if (item is! Map<String, dynamic>) continue;
        hits.add(
          PlaceHit(
            label:
                (item['mainText'] as String?) ??
                (item['description'] as String? ?? trimmed),
            kind: PlaceHitKind.address,
            subtitle:
                item['secondaryText'] as String? ??
                item['description'] as String?,
            placeId: item['placeId'] as String?,
          ),
        );
      }
    } on DioException catch (error) {
      if (!isGoogleMapsUnavailable(error)) {
        try {
          final fallback = await _dio.get<List<dynamic>>(
            '/api/map/places',
            queryParameters: {'query': trimmed},
          );
          for (final item in fallback.data ?? const []) {
            if (item is! Map<String, dynamic>) continue;
            hits.add(
              PlaceHit(
                label: item['name'] as String? ?? trimmed,
                kind: PlaceHitKind.address,
                subtitle: item['address'] as String?,
                latitude: (item['latitude'] as num?)?.toDouble(),
                longitude: (item['longitude'] as num?)?.toDouble(),
                placeId: item['placeId'] as String?,
              ),
            );
          }
        } catch (_) {}
      }
    }

    final seen = <String>{};
    return [
      for (final hit in hits)
        if (seen.add(
          '${hit.kind.name}:${hit.label}:${hit.stationId ?? hit.placeId ?? ''}',
        ))
          hit,
    ];
  }

  @override
  Future<PlaceHit> geocode(String address) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/locations/geocode',
        queryParameters: {'address': address},
      );
      final data = response.data ?? const <String, dynamic>{};
      return PlaceHit(
        label: data['formattedAddress'] as String? ?? address,
        kind: PlaceHitKind.address,
        latitude: (data['latitude'] as num?)?.toDouble(),
        longitude: (data['longitude'] as num?)?.toDouble(),
        placeId: data['placeId'] as String?,
      );
    } on DioException catch (error) {
      if (isGoogleMapsUnavailable(error)) {
        throw MapException(
          'Geokodiranje trenutno nije dostupno. Odaberite grad ili pumpu iz liste.',
        );
      }
      throw MapException(
        apiErrorMessage(error, fallback: 'Adresa nije pronađena.'),
      );
    }
  }

  @override
  Future<RoutePreview> calculateRoute({
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
    required String destinationLabel,
    double? fuelPricePerLiter,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/routes/calculate',
        data: {
          'origin': {'latitude': originLatitude, 'longitude': originLongitude},
          'destination': {
            'latitude': destinationLatitude,
            'longitude': destinationLongitude,
          },
          'fuelConsumptionLPer100Km':
              ApiConstants.demoConsumptionLitersPer100Km,
          'fuelPricePerLiter': ?fuelPricePerLiter,
        },
      );
      final data = response.data ?? const <String, dynamic>{};
      final encoded = data['encodedPolyline'] as String? ?? '';
      final points = decodePolyline(encoded);
      return RoutePreview(
        points: points,
        distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0,
        durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 0,
        estimatedFuelCost: (data['estimatedFuelCost'] as num?)?.toDouble(),
        destinationLabel: destinationLabel,
      );
    } on DioException catch (error) {
      if (isGoogleMapsUnavailable(error)) {
        throw const MapException(
          'Izračun rute trenutno nije dostupan. Otvaram vanjsku navigaciju.',
        );
      }
      throw MapException(
        apiErrorMessage(error, fallback: 'Ruta nije izračunata.'),
      );
    }
  }

  Future<List<MapCity>> _fetchCities() async {
    final response = await _dio.get<List<dynamic>>('/api/map/cities');
    final cities = <MapCity>[];
    for (final item in response.data ?? const []) {
      if (item is! Map<String, dynamic>) continue;
      final name = item['name'] as String? ?? '';
      var latitude = (item['latitude'] as num?)?.toDouble() ?? 0;
      var longitude = (item['longitude'] as num?)?.toDouble() ?? 0;
      if (latitude == 0 && longitude == 0) {
        final fallback = MapFallbackCatalog.cities.where(
          (city) => city.name.toLowerCase() == name.toLowerCase(),
        );
        if (fallback.isNotEmpty) {
          latitude = fallback.first.latitude;
          longitude = fallback.first.longitude;
        }
      }
      cities.add(
        MapCity(
          id: item['id'].toString(),
          name: name,
          latitude: latitude,
          longitude: longitude,
        ),
      );
    }
    if (cities.isEmpty) return MapFallbackCatalog.cities;
    return cities;
  }

  Future<List<MapStation>> _loadStationsForArea(MapCity area) async {
    List<MapStation> places = const [];
    var placesFailed = false;
    try {
      places = await _fetchGasStations(area);
    } on DioException {
      placesFailed = true;
    }

    final cards = await _loadPriceCards(area);
    if (places.isNotEmpty) {
      return _mergePlacesWithPrices(places, cards, area);
    }

    if (!placesFailed) {
      return const [];
    }

    return _fallbackDbStations(area, cards);
  }

  Future<List<MapStation>> _fetchGasStations(MapCity area) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/locations/gas-stations',
      queryParameters: {
        'lat': area.latitude,
        'lng': area.longitude,
        'radiusMeters': nearbyRadiusMeters,
      },
    );

    final stations = <MapStation>[];
    for (final item in response.data ?? const []) {
      if (item is! Map<String, dynamic>) continue;
      final lat = (item['latitude'] as num?)?.toDouble();
      final lng = (item['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;
      final name = (item['name'] as String?)?.trim();
      if (name == null || name.isEmpty) continue;
      stations.add(
        MapStation(
          id: (item['placeId'] as String?) ?? '$lat,$lng,$name',
          name: name,
          brand: _brandFromName(name),
          city: area.name,
          latitude: lat,
          longitude: lng,
          openingHours: '',
          address: item['address'] as String? ?? '',
          distanceKm:
              (item['distanceKm'] as num?)?.toDouble() ??
              _distanceKm(area.latitude, area.longitude, lat, lng),
          prices: const {},
        ),
      );
    }
    stations.sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
    return stations;
  }

  List<MapStation> _mergePlacesWithPrices(
    List<MapStation> places,
    List<Map<String, dynamic>> cards,
    MapCity area,
  ) {
    final usableCards = [
      for (final card in cards)
        if (_cardBelongsToArea(card, area)) card,
    ];

    return [
      for (final station in places)
        station.copyWith(prices: _matchPrices(station, usableCards, area)),
    ];
  }

  Map<FuelType, double> _matchPrices(
    MapStation station,
    List<Map<String, dynamic>> cards,
    MapCity area,
  ) {
    Map<String, dynamic>? best;
    var bestScore = 0;

    for (final card in cards) {
      final score = _matchScore(station, card, area);
      if (score > bestScore) {
        bestScore = score;
        best = card;
      }
    }

    if (best == null || bestScore < 40) return const {};
    return _parsePrices(best['prices']);
  }

  int _matchScore(
    MapStation station,
    Map<String, dynamic> card,
    MapCity area,
  ) {
    final cardName = (card['name'] as String? ?? '').trim();
    final cardBrand = (card['brand'] as String? ?? '').trim();
    final cardCity = (card['city'] as String? ?? '').trim();
    final cardLat = (card['latitude'] as num?)?.toDouble();
    final cardLng = (card['longitude'] as num?)?.toDouble();

    final sameCity =
        cardCity.isNotEmpty &&
        (cardCity.toLowerCase() == area.name.toLowerCase() ||
            station.address.toLowerCase().contains(cardCity.toLowerCase()) ||
            area.name.toLowerCase().contains(cardCity.toLowerCase()));

    var score = 0;
    if (_normalize(station.name) == _normalize(cardName) &&
        _normalize(cardName).isNotEmpty) {
      score += 80;
    }

    final stationBrand = _canonicalBrand('${station.name} ${station.brand}');
    final cardCanonical = _canonicalBrand('$cardName $cardBrand');
    if (stationBrand.isNotEmpty && stationBrand == cardCanonical) {
      score += 50;
    } else if (stationBrand.isEmpty &&
        (_tokenOverlap(station.name, cardName) ||
            _tokenOverlap(station.brand, cardBrand))) {
      score += 25;
    }

    if (cardLat != null &&
        cardLng != null &&
        !_isDummyCoordinate(cardLat, cardLng, area)) {
      final distance = _distanceKm(
        station.latitude,
        station.longitude,
        cardLat,
        cardLng,
      );
      if (distance <= 0.25) {
        score += 70;
      } else if (distance <= 0.6) {
        score += 35;
      }
    }

    if (sameCity) {
      score += 15;
    } else if (score < 70) {
      return 0;
    }

    return score;
  }

  bool _cardBelongsToArea(Map<String, dynamic> card, MapCity area) {
    final cardCity = (card['city'] as String? ?? '').trim().toLowerCase();
    final areaName = area.name.trim().toLowerCase();
    if (cardCity.isNotEmpty &&
        (cardCity == areaName ||
            areaName.contains(cardCity) ||
            cardCity.contains(areaName))) {
      return true;
    }

    final lat = (card['latitude'] as num?)?.toDouble();
    final lng = (card['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null || _isDummyCoordinate(lat, lng, area)) {
      return false;
    }
    return _distanceKm(area.latitude, area.longitude, lat, lng) <=
        nearbyRadiusKm + 2;
  }

  bool _isDummyCoordinate(double lat, double lng, MapCity area) {
    if (lat == 0 && lng == 0) return true;
    return _distanceKm(lat, lng, area.latitude, area.longitude) < 0.05;
  }

  Future<List<MapStation>> _fallbackDbStations(
    MapCity area,
    List<Map<String, dynamic>> cards,
  ) async {
    final stationRows = await _loadStationRows(area);
    final cardsById = {for (final card in cards) card['id'].toString(): card};
    final nearby = <MapStation>[];

    for (final row in stationRows) {
      final lat = (row['latitude'] as num?)?.toDouble();
      final lng = (row['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;
      if (lat == 0 && lng == 0) continue;
      final distance = _distanceKm(area.latitude, area.longitude, lat, lng);
      if (distance > nearbyRadiusKm) continue;
      final id = row['id'].toString();
      final card = cardsById[id];
      if (cards.isNotEmpty && card == null) continue;
      nearby.add(
        MapStation(
          id: id,
          name: row['name'] as String? ?? card?['name'] as String? ?? 'Pumpa',
          brand:
              row['brandName'] as String? ??
              row['brand'] as String? ??
              card?['brand'] as String? ??
              '',
          city: row['cityName'] as String? ?? card?['city'] as String? ?? area.name,
          latitude: lat,
          longitude: lng,
          openingHours: row['openingHours'] as String? ?? '',
          address: row['address'] as String? ?? '',
          distanceKm: (card?['distanceKm'] as num?)?.toDouble() ?? distance,
          prices: _parsePrices(card?['prices']),
        ),
      );
    }

    nearby.sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
    return nearby;
  }

  Future<List<Map<String, dynamic>>> _loadStationRows(MapCity city) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/api/stations',
        queryParameters: {
          if (city.id.length > 20 && city.id != 'all' && city.id != 'nearby')
            'cityId': city.id,
        },
      );
      return [
        for (final item in response.data ?? const [])
          if (item is Map<String, dynamic>) item,
      ];
    } on DioException {
      final response = await _dio.get<List<dynamic>>(
        '/api/map/stations',
        queryParameters: {
          if (city.id.length > 20 && city.id != 'all' && city.id != 'nearby')
            'cityId': city.id,
        },
      );
      return [
        for (final item in response.data ?? const [])
          if (item is Map<String, dynamic>) item,
      ];
    }
  }

  Future<List<Map<String, dynamic>>> _loadPriceCards(MapCity city) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/api/prices/cards',
        queryParameters: {
          if (city.id.length > 20) 'cityId': city.id,
          'lat': city.latitude,
          'lng': city.longitude,
        },
      );
      return [
        for (final item in response.data ?? const [])
          if (item is Map<String, dynamic>) item,
      ];
    } on DioException {
      return const [];
    }
  }

  Map<FuelType, double> _parsePrices(Object? raw) {
    if (raw is! Map) return const {};
    final prices = <FuelType, double>{};
    raw.forEach((key, value) {
      final type = _fuelTypeFromKey(key.toString());
      if (type != null && value is num) {
        prices[type] = value.toDouble();
      }
    });
    return prices;
  }

  FuelType? _fuelTypeFromKey(String key) => switch (key) {
    'bmb95' => FuelType.bmb95,
    'bmb98' => FuelType.bmb98,
    'diesel' => FuelType.diesel,
    'dieselPlus' => FuelType.dieselPlus,
    'autoplin' => FuelType.autoplin,
    'cng' => FuelType.cng,
    _ => null,
  };

  Future<MapCity> _resolveCity(List<MapCity> cities, String name) async {
    for (final city in cities) {
      if (city.name.toLowerCase() == name.toLowerCase()) {
        if (city.latitude == 0 && city.longitude == 0) {
          return _geocodeCity(city);
        }
        return city;
      }
    }

    try {
      return await _geocodeCity(
        MapCity(id: 'geo', name: name, latitude: 0, longitude: 0),
      );
    } catch (_) {
      return cities.isEmpty ? MapFallbackCatalog.cityByName(name) : cities.first;
    }
  }

  Future<MapCity> _geocodeCity(MapCity city) async {
    final geo = await geocode(city.name);
    if (geo.latitude == null || geo.longitude == null) return city;
    return MapCity(
      id: city.id,
      name: city.name,
      latitude: geo.latitude!,
      longitude: geo.longitude!,
    );
  }

  MapLoadResult _fallback(String cityName, {required String warning}) {
    final city = MapFallbackCatalog.cityByName(cityName);
    return MapLoadResult(
      cities: MapFallbackCatalog.cities,
      city: city,
      stations: MapFallbackCatalog.stationsFor(city.name),
      warning: warning,
    );
  }

  String _brandFromName(String name) {
    final canonical = _canonicalBrand(name);
    return canonical.isEmpty ? name : canonical;
  }

  String _canonicalBrand(String value) {
    final normalized = _normalize(value);
    const brands = [
      'energopetrol',
      'hifa',
      'bingo',
      'brkic',
      'brkić',
      'tioil',
      'almy',
      'ina',
      'omv',
      'mol',
      'shell',
      'lukoil',
      'nestrol',
      'gazprom',
      'korner',
      'held',
      'zeleni',
      'petrol',
    ];
    for (final brand in brands) {
      if (normalized.contains(_normalize(brand))) return _normalize(brand);
    }
    return '';
  }

  bool _tokenOverlap(String left, String right) {
    final a = _normalize(left);
    final b = _normalize(right);
    if (a.isEmpty || b.isEmpty) return false;
    const generic = {
      'petrol',
      'benzinska',
      'pumpa',
      'station',
      'oil',
      'company',
      'doo',
      'zenica',
      'sarajevo',
      'mostar',
      'tuzla',
    };
    final leftTokens = a
        .split(' ')
        .where((token) => token.length >= 4 && !generic.contains(token))
        .toSet();
    final rightTokens = b
        .split(' ')
        .where((token) => token.length >= 4 && !generic.contains(token))
        .toSet();
    return leftTokens.intersection(rightTokens).isNotEmpty;
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('d.o.o.', ' ')
        .replaceAll('d.d.', ' ')
        .replaceAll(RegExp(r'[^a-z0-9čćžšđ]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const radius = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return double.parse(
      (radius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))).toStringAsFixed(
        1,
      ),
    );
  }

  double _toRad(double deg) => deg * math.pi / 180.0;
}

class MapException implements Exception {
  const MapException(this.message);

  final String message;

  @override
  String toString() => message;
}
