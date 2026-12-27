/// Domain oblik backend `StationListItemDto`.
class Station {
  const Station({
    required this.id,
    required this.name,
    required this.brandName,
    required this.cityId,
    required this.cityName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.openingHours,
  });

  final String id;
  final String name;
  final String brandName;
  final String cityId;
  final String cityName;
  final String address;
  final double latitude;
  final double longitude;
  final String openingHours;
}
