/// Ostala pumpa sastavljena iz `FuelPriceDto` + `StationListItemDto`.
/// `detourKm` i `estimatedFuelCost` nisu polja tih DTO-ova; računaju se
/// istom formulom kao `RecommendationsController`.
class RecommendedOption {
  const RecommendedOption({
    required this.stationId,
    required this.stationName,
    required this.fuelPrice,
    required this.detourKm,
    required this.estimatedFuelCost,
    required this.latitude,
    required this.longitude,
  });

  final String stationId;
  final String stationName;
  final double fuelPrice;
  final double detourKm;
  final double estimatedFuelCost;
  final double latitude;
  final double longitude;
}
