enum PlaceHitKind { city, station, address }

class PlaceHit {
  const PlaceHit({
    required this.label,
    required this.kind,
    this.subtitle,
    this.latitude,
    this.longitude,
    this.placeId,
    this.stationId,
    this.cityName,
  });

  final String label;
  final PlaceHitKind kind;
  final String? subtitle;
  final double? latitude;
  final double? longitude;
  final String? placeId;
  final String? stationId;
  final String? cityName;
}
