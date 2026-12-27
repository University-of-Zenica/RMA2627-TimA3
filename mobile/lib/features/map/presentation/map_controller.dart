import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/location/device_location.dart';
import '../../../core/navigation/map_launcher.dart';
import '../../../core/network/dio_client.dart';
import '../../prices/domain/fuel_type.dart';
import '../data/map_api_repository.dart';
import '../domain/map_city.dart';
import '../domain/map_repository.dart';
import '../domain/map_station.dart';
import '../domain/place_hit.dart';
import '../domain/route_preview.dart';
import 'map_ui_state.dart';

final mapRepositoryProvider = Provider<MapRepository>((ref) {
  return MapApiRepository(ref.watch(dioProvider));
});

final mapControllerProvider =
    AsyncNotifierProvider<MapFeatureController, MapUiState>(
      MapFeatureController.new,
    );

class MapFeatureController extends AsyncNotifier<MapUiState> {
  @override
  Future<MapUiState> build() => _load(cityName: 'Zenica');

  Future<void> selectCity(String cityName) async {
    final current = state.asData?.value;
    if (current == null) {
      state = const AsyncLoading();
    } else {
      _update((value) => value.copyWith(searching: true, clearWarning: true));
    }
    state = await AsyncValue.guard(
      () => _load(
        cityName: cityName,
        category: current?.category ?? FuelCategory.petrol,
      ),
    );
  }

  void selectCategory(FuelCategory category) {
    _update((value) => value.copyWith(category: category, clearRoute: true));
  }

  void selectStation(String stationId) {
    _update((value) => value.copyWith(selectedStationId: stationId));
  }

  Future<void> search(String query) async {
    final current = state.asData?.value;
    if (current == null) return;
    if (query.trim().isEmpty) {
      _update(
        (value) => value.copyWith(searchResults: const [], searching: false),
      );
      return;
    }

    _update((value) => value.copyWith(searching: true));
    try {
      final results = await ref
          .read(mapRepositoryProvider)
          .search(query, city: current.city);
      _update(
        (value) => value.copyWith(searchResults: results, searching: false),
      );
    } catch (error) {
      _update(
        (value) => value.copyWith(
          searching: false,
          warning: error.toString(),
          searchResults: const [],
        ),
      );
    }
  }

  Future<void> selectPlace(PlaceHit hit) async {
    final current = state.asData?.value;
    if (current == null) return;

    _update(
      (value) => value.copyWith(searchResults: const [], searching: false),
    );

    if (hit.kind == PlaceHitKind.station && hit.stationId != null) {
      if (hit.cityName != null && hit.cityName != current.city.name) {
        await selectCity(hit.cityName!);
      }
      _update((value) => value.copyWith(selectedStationId: hit.stationId));
      return;
    }

    if (hit.kind == PlaceHitKind.city) {
      final matchedCity = _matchCity(current.cities, hit);
      if (matchedCity != null) {
        await selectCity(matchedCity.name);
        return;
      }
      if (hit.latitude != null &&
          hit.longitude != null &&
          !(hit.latitude == 0 && hit.longitude == 0)) {
        await goToLocation(
          latitude: hit.latitude!,
          longitude: hit.longitude!,
          label: hit.label,
        );
        return;
      }
    }

    var resolved = hit;
    if (resolved.latitude == null ||
        resolved.longitude == null ||
        (resolved.latitude == 0 && resolved.longitude == 0)) {
      try {
        resolved = await ref
            .read(mapRepositoryProvider)
            .geocode(_geocodeQuery(hit));
      } catch (error) {
        _update((value) => value.copyWith(warning: error.toString()));
        return;
      }
    }

    final latitude = resolved.latitude;
    final longitude = resolved.longitude;
    if (latitude == null || longitude == null) {
      _update(
        (value) => value.copyWith(warning: 'Lokacija nije pronađena na mapi.'),
      );
      return;
    }

    await goToLocation(
      latitude: latitude,
      longitude: longitude,
      label: hit.label,
    );
  }

  Future<void> goToLocation({
    required double latitude,
    required double longitude,
    required String label,
  }) async {
    final current = state.asData?.value;
    if (current == null) {
      state = const AsyncLoading();
    } else {
      _update((value) => value.copyWith(searching: true, clearWarning: true));
    }
    state = await AsyncValue.guard(() async {
      final result = await ref
          .read(mapRepositoryProvider)
          .loadNearby(latitude: latitude, longitude: longitude, label: label);
      final category = current?.category ?? FuelCategory.petrol;
      final stations = _withUserDistances(
        result.stations,
        current?.userLatitude,
        current?.userLongitude,
      );
      return MapUiState(
        cities: result.cities,
        city: result.city,
        stations: stations,
        category: category,
        selectedStationId: _cheapestId(stations, category),
        warning: stations.isEmpty
            ? 'Nema pumpi u blizini odabrane lokacije.'
            : result.warning,
        userLatitude: current?.userLatitude,
        userLongitude: current?.userLongitude,
      );
    });
  }

  Future<void> refreshUserLocation({bool silent = true}) async {
    try {
      final point = await DeviceLocation.current();
      final current = state.asData?.value;
      if (current == null) return;
      _update(
        (value) => value.copyWith(
          userLatitude: point.latitude,
          userLongitude: point.longitude,
          stations: _withUserDistances(
            value.stations,
            point.latitude,
            point.longitude,
          ),
        ),
      );
    } catch (error) {
      if (!silent) {
        _update((value) => value.copyWith(warning: error.toString()));
      }
    }
  }

  Future<bool> navigateSelected() async {
    final current = state.asData?.value;
    final station = current?.selectedStation;
    if (current == null || station == null) return false;

    LatLng origin;
    String? locationWarning;
    try {
      origin = await DeviceLocation.current();
      _update(
        (value) => value.copyWith(
          userLatitude: origin.latitude,
          userLongitude: origin.longitude,
        ),
      );
    } catch (error) {
      locationWarning = error.toString();
      origin = LatLng(
        current.userLatitude ?? current.city.latitude,
        current.userLongitude ?? current.city.longitude,
      );
    }

    final ok = await calculateRouteTo(
      originLatitude: origin.latitude,
      originLongitude: origin.longitude,
      latitude: station.latitude,
      longitude: station.longitude,
      label: station.name,
      fuelPrice: station.priceFor(current.category),
    );
    if (locationWarning != null) {
      _update((value) => value.copyWith(warning: locationWarning));
    }
    if (ok) return true;

    await MapLauncher.openDrivingDirections(
      originLatitude: origin.latitude,
      originLongitude: origin.longitude,
      destinationLatitude: station.latitude,
      destinationLongitude: station.longitude,
    );
    return false;
  }

  Future<bool> calculateRouteTo({
    required double latitude,
    required double longitude,
    required String label,
    double? originLatitude,
    double? originLongitude,
    double? fuelPrice,
  }) async {
    final current = state.asData?.value;
    if (current == null) return false;

    final fromLat =
        originLatitude ?? current.userLatitude ?? current.city.latitude;
    final fromLng =
        originLongitude ?? current.userLongitude ?? current.city.longitude;

    _update((value) => value.copyWith(routing: true, clearWarning: true));
    try {
      var route = await ref
          .read(mapRepositoryProvider)
          .calculateRoute(
            originLatitude: fromLat,
            originLongitude: fromLng,
            destinationLatitude: latitude,
            destinationLongitude: longitude,
            destinationLabel: label,
            fuelPricePerLiter:
                fuelPrice ??
                current.selectedStation?.priceFor(current.category),
          );
      final validPoints = [
        for (final point in route.points)
          if (point.latitude.isFinite &&
              point.longitude.isFinite &&
              point.latitude.abs() <= 90 &&
              point.longitude.abs() <= 180)
            point,
      ];
      if (validPoints.length < 2) {
        route = RoutePreview(
          points: [
            LatLng(fromLat, fromLng),
            LatLng(latitude, longitude),
          ],
          distanceKm: route.distanceKm,
          durationMinutes: route.durationMinutes,
          estimatedFuelCost: route.estimatedFuelCost,
          destinationLabel: label,
        );
      } else if (validPoints.length != route.points.length) {
        route = RoutePreview(
          points: validPoints,
          distanceKm: route.distanceKm,
          durationMinutes: route.durationMinutes,
          estimatedFuelCost: route.estimatedFuelCost,
          destinationLabel: label,
        );
      }
      _update((value) => value.copyWith(route: route, routing: false));
      return true;
    } catch (error) {
      _update(
        (value) => value.copyWith(routing: false, warning: error.toString()),
      );
      return false;
    }
  }

  void clearRoute() {
    _update(
      (value) => value.copyWith(clearRoute: true, clearDestination: true),
    );
  }

  Future<MapUiState> _load({
    required String cityName,
    FuelCategory category = FuelCategory.petrol,
  }) async {
    var result = await ref
        .read(mapRepositoryProvider)
        .loadCity(cityName: cityName);
    if (result.city.latitude == 0 && result.city.longitude == 0) {
      try {
        final geo = await ref
            .read(mapRepositoryProvider)
            .geocode(result.city.name);
        if (geo.latitude != null && geo.longitude != null) {
          result = MapLoadResult(
            cities: result.cities,
            city: MapCity(
              id: result.city.id,
              name: result.city.name,
              latitude: geo.latitude!,
              longitude: geo.longitude!,
            ),
            stations: result.stations,
            warning: result.warning,
          );
        }
      } catch (_) {}
    }
    final previous = state.asData?.value;
    final stations = _withUserDistances(
      result.stations,
      previous?.userLatitude,
      previous?.userLongitude,
    );
    final cheapest = _cheapestId(stations, category);
    return MapUiState(
      cities: result.cities,
      city: result.city,
      stations: stations,
      category: category,
      selectedStationId: cheapest,
      warning: result.warning,
      userLatitude: previous?.userLatitude,
      userLongitude: previous?.userLongitude,
    );
  }

  MapCity? _matchCity(List<MapCity> cities, PlaceHit hit) {
    final names = <String>{
      if (hit.cityName != null) hit.cityName!.toLowerCase(),
      hit.label.toLowerCase(),
    };
    for (final city in cities) {
      if (names.contains(city.name.toLowerCase())) {
        return city;
      }
    }
    return null;
  }

  String _geocodeQuery(PlaceHit hit) {
    final parts = <String>[
      hit.label,
      if (hit.subtitle != null && hit.subtitle!.trim().isNotEmpty) hit.subtitle!,
    ];
    return parts.join(', ');
  }

  List<MapStation> _withUserDistances(
    List<MapStation> stations,
    double? latitude,
    double? longitude,
  ) {
    if (latitude == null || longitude == null) return stations;
    const distance = Distance();
    return [
      for (final station in stations)
        station.copyWith(
          distanceKm: double.parse(
            (distance.as(
                      LengthUnit.Kilometer,
                      LatLng(latitude, longitude),
                      LatLng(station.latitude, station.longitude),
                    ))
                .toStringAsFixed(1),
          ),
        ),
    ];
  }

  String? _cheapestId(List<MapStation> stations, FuelCategory category) {
    String? id;
    double? best;
    for (final station in stations) {
      final price = station.priceFor(category);
      if (price == null) continue;
      if (best == null || price < best) {
        best = price;
        id = station.id;
      }
    }
    return id;
  }

  void _update(MapUiState Function(MapUiState value) transform) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(transform(current));
  }
}
