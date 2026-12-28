/// Domain oblik backend `RecommendFuelStopDto`.
class RecommendFuelStop {
  const RecommendFuelStop({
    required this.stationId,
    required this.stationName,
    required this.cityName,
    required this.latitude,
    required this.longitude,
    required this.fuelPrice,
    required this.currency,
    required this.detourKm,
    required this.estimatedFuelCost,
    required this.explanation,
  });

  final String stationId;
  final String stationName;
  final String cityName;
  final double latitude;
  final double longitude;
  final double fuelPrice;
  final int currency;
  final double detourKm;
  final double estimatedFuelCost;
  final String explanation;
}
