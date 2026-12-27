import 'package:latlong2/latlong.dart';

class RoutePreview {
  const RoutePreview({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
    this.estimatedFuelCost,
    this.destinationLabel,
  });

  final List<LatLng> points;
  final double distanceKm;
  final int durationMinutes;
  final double? estimatedFuelCost;
  final String? destinationLabel;
}
