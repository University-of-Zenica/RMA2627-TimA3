import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/map_station.dart';
import 'map_controller.dart';
import 'map_ui_state.dart';
import 'widgets/map_fuel_chips.dart';
import 'widgets/map_price_marker.dart';
import 'widgets/map_route_banner.dart';
import 'widgets/map_search_bar.dart';
import 'widgets/map_station_card.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(mapControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: asyncState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Greška pri učitavanju mape: $error',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ref.invalidate(mapControllerProvider),
                  child: const Text('Pokušaj ponovo'),
                ),
              ],
            ),
          ),
        ),
        skipLoadingOnReload: true,
        data: (state) => _MapBody(state: state),
      ),
    );
  }
}

class _MapBody extends ConsumerStatefulWidget {
  const _MapBody({required this.state});

  final MapUiState state;

  @override
  ConsumerState<_MapBody> createState() => _MapBodyState();
}

class _MapBodyState extends ConsumerState<_MapBody>
    with SingleTickerProviderStateMixin {
  final _mapController = MapController();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  bool _keepSearchEmptyWhileFocused = false;
  bool _suppressCityPrefill = false;
  Timer? _debounce;
  late final AnimationController _cameraAnim;
  LatLng? _animFrom;
  LatLng? _animTo;
  double _zoomFrom = 13.2;
  double _zoomTo = 13.2;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onSearchFocusChanged);
    _cameraAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    )..addListener(_tickCamera);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mapControllerProvider.notifier).refreshUserLocation();
    });
  }

  @override
  void didUpdateWidget(covariant _MapBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.state;
    final current = widget.state;

    final cityMoved =
        previous.city.name != current.city.name ||
        previous.city.latitude != current.city.latitude ||
        previous.city.longitude != current.city.longitude;
    if (cityMoved) {
      _moveTo(LatLng(current.city.latitude, current.city.longitude), 13.2);
      if (previous.city.name != current.city.name &&
          (!_searchFocus.hasFocus ||
              _searchController.text.trim() == previous.city.name)) {
        _searchController.clear();
      }
    } else if (previous.selectedStationId != current.selectedStationId) {
      final station = current.selectedStation;
      if (station != null) {
        _moveTo(LatLng(station.latitude, station.longitude), 14);
      }
    }

    if (previous.route != current.route &&
        current.route != null &&
        current.route!.points.length >= 2) {
      final points = [
        for (final point in current.route!.points)
          if (point.latitude.isFinite &&
              point.longitude.isFinite &&
              point.latitude.abs() <= 90 &&
              point.longitude.abs() <= 180)
            point,
      ];
      if (points.length >= 2) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          try {
            _mapController.fitCamera(
              CameraFit.coordinates(
                coordinates: points,
                padding: const EdgeInsets.fromLTRB(48, 180, 48, 240),
                maxZoom: 16,
              ),
            );
          } catch (_) {
            _mapController.move(points.last, 14);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _cameraAnim.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _moveTo(LatLng point, double zoom) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _animateTo(point, zoom);
    });
  }

  void _animateTo(LatLng point, double zoom) {
    try {
      final camera = _mapController.camera;
      _animFrom = camera.center;
      _zoomFrom = camera.zoom;
    } catch (_) {
      _mapController.move(point, zoom);
      return;
    }
    _animTo = point;
    _zoomTo = zoom;
    _cameraAnim
      ..stop()
      ..forward(from: 0);
  }

  void _tickCamera() {
    final from = _animFrom;
    final to = _animTo;
    if (from == null || to == null) return;
    final t = Curves.easeInOut.transform(_cameraAnim.value);
    _mapController.move(
      LatLng(
        from.latitude + (to.latitude - from.latitude) * t,
        from.longitude + (to.longitude - from.longitude) * t,
      ),
      _zoomFrom + (_zoomTo - _zoomFrom) * t,
    );
  }

  List<({MapStation station, LatLng point})> _spreadMarkers(
    List<MapStation> stations,
  ) {
    final groups = <String, List<MapStation>>{};
    for (final station in stations) {
      final key =
          '${station.latitude.toStringAsFixed(5)},${station.longitude.toStringAsFixed(5)}';
      groups.putIfAbsent(key, () => []).add(station);
    }

    final markers = <({MapStation station, LatLng point})>[];
    for (final group in groups.values) {
      if (group.length == 1) {
        final station = group.first;
        markers.add((
          station: station,
          point: LatLng(station.latitude, station.longitude),
        ));
        continue;
      }
      for (var i = 0; i < group.length; i++) {
        final station = group[i];
        final angle = (i / group.length) * 6.283185307179586;
        markers.add((
          station: station,
          point: LatLng(
            station.latitude + 0.004 * math.cos(angle),
            station.longitude + 0.004 * math.sin(angle),
          ),
        ));
      }
    }
    return markers;
  }

  void _onSearchFocusChanged() {
    if (!mounted) return;
    if (_searchFocus.hasFocus) {
      if (_searchController.text.isEmpty &&
          !_keepSearchEmptyWhileFocused &&
          !_suppressCityPrefill) {
        final city = widget.state.city.name;
        _searchController.value = TextEditingValue(
          text: city,
          selection: TextSelection.collapsed(offset: city.length),
        );
      }
    } else {
      _keepSearchEmptyWhileFocused = false;
      final text = _searchController.text.trim();
      if (text.isEmpty || text == widget.state.city.name) {
        _searchController.clear();
      }
    }
    setState(() {});
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(mapControllerProvider.notifier).search(value);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _keepSearchEmptyWhileFocused = true;
    _searchController.clear();
    ref.read(mapControllerProvider.notifier).search('');
    _searchFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final controller = ref.read(mapControllerProvider.notifier);
    final selected = state.selectedStation;
    final cheapestId = state.cheapestStation?.id;
    final center = LatLng(state.city.latitude, state.city.longitude);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 13.2,
            minZoom: 6,
            maxZoom: 18,
            backgroundColor: const Color(0xFFE8EEEA),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'ba.gorivoba.app',
              maxNativeZoom: 19,
            ),
            if (state.route != null && state.route!.points.length >= 2)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [
                      for (final point in state.route!.points)
                        if (point.latitude.isFinite &&
                            point.longitude.isFinite &&
                            point.latitude.abs() <= 90 &&
                            point.longitude.abs() <= 180)
                          point,
                    ],
                    color: AppColors.primary,
                    strokeWidth: 5,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                if (state.userLatitude != null && state.userLongitude != null)
                  Marker(
                    point: LatLng(state.userLatitude!, state.userLongitude!),
                    width: 22,
                    height: 22,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A73E8),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                for (final marker in _spreadMarkers(state.stations))
                  Marker(
                    point: marker.point,
                    width: marker.station.priceFor(state.category) == null
                        ? 40
                        : 64,
                    height: 34,
                    child: MapPriceMarker(
                      price: marker.station.priceFor(state.category),
                      highlighted:
                          marker.station.id == state.selectedStationId ||
                          (state.selectedStationId == null &&
                              marker.station.id == cheapestId),
                      onTap: () => controller.selectStation(marker.station.id),
                    ),
                  ),
              ],
            ),
            SimpleAttributionLayer.singleLink(text: 'OpenStreetMap'),
          ],
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Column(
                  children: [
                    MapSearchBar(
                      city: state.city.name,
                      stationCount: state.stations.length,
                      controller: _searchController,
                      focusNode: _searchFocus,
                      searching: state.searching,
                      results: state.searchResults,
                      onChanged: _onSearchChanged,
                      onClear: _clearSearch,
                      onPlaceSelected: (hit) {
                        _suppressCityPrefill = true;
                        _keepSearchEmptyWhileFocused = false;
                        _searchController.clear();
                        _searchFocus.unfocus();
                        controller.selectPlace(hit).whenComplete(() {
                          if (!mounted) return;
                          _suppressCityPrefill = false;
                          if (!_searchFocus.hasFocus) {
                            _searchController.clear();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: MapFuelChips(
                        selected: state.category,
                        onSelected: controller.selectCategory,
                      ),
                    ),
                    if (state.warning != null) ...[
                      const SizedBox(height: 10),
                      Material(
                        color: const Color(0xFFFFF6E8),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                size: 18,
                                color: Color(0xFF8A6B12),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  state.warning!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF8A6B12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (state.route != null) ...[
                      const SizedBox(height: 10),
                      MapRouteBanner(
                        route: state.route!,
                        onClear: controller.clearRoute,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (selected != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: MapStationCard(
                  station: selected,
                  category: state.category,
                  routing: state.routing,
                  onNavigate: () => controller.navigateSelected(),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
