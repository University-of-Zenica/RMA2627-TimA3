class TripPlace {
  const TripPlace({
    required this.label,
    required this.latitude,
    required this.longitude,
    this.placeId,
  });

  final String label;
  final double latitude;
  final double longitude;
  final String? placeId;

  TripPlace copyWith({
    String? label,
    double? latitude,
    double? longitude,
    String? placeId,
  }) {
    return TripPlace(
      label: label ?? this.label,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      placeId: placeId ?? this.placeId,
    );
  }
}

class MapCity {
  const MapCity({
    required this.id,
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String region;
  final double latitude;
  final double longitude;
}
