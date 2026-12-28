import '../domain/fuel_type.dart';
import '../domain/recommend_fuel_stop.dart';
import '../domain/recommended_option.dart';

class RecommendedUiState {
  const RecommendedUiState({
    required this.fuelTypes,
    required this.selectedFuelType,
    required this.litersToRefuel,
    required this.consumptionLitersPer100Km,
    required this.currentLatitude,
    required this.currentLongitude,
    this.best,
    this.otherOptions = const [],
    this.extraTripCost,
    this.savingsVsAverage,
    this.isRefreshing = false,
    this.errorMessage,
  });

  final List<FuelType> fuelTypes;

  /// `null` samo kada backend ne vrati nijednu vrstu goriva.
  final FuelType? selectedFuelType;
  final double litersToRefuel;
  final double consumptionLitersPer100Km;
  final double currentLatitude;
  final double currentLongitude;
  final RecommendFuelStop? best;
  final List<RecommendedOption> otherOptions;

  /// Nije backend polje. Izvedeno iz `estimatedFuelCost` i `fuelPrice`.
  final double? extraTripCost;

  /// Nije backend polje. Izvedeno iz prosjeka `FuelPriceDto.amount`.
  final double? savingsVsAverage;
  final bool isRefreshing;

  /// Greška ponovnog učitavanja nakon promjene filtera.
  final String? errorMessage;

  RecommendedUiState copyWith({
    List<FuelType>? fuelTypes,
    FuelType? selectedFuelType,
    double? litersToRefuel,
    double? consumptionLitersPer100Km,
    double? currentLatitude,
    double? currentLongitude,
    RecommendFuelStop? best,
    List<RecommendedOption>? otherOptions,
    double? extraTripCost,
    double? savingsVsAverage,
    bool? isRefreshing,
    String? errorMessage,
    bool clearBest = false,
    bool clearExtraTripCost = false,
    bool clearSavingsVsAverage = false,
    bool clearErrorMessage = false,
  }) {
    return RecommendedUiState(
      fuelTypes: fuelTypes ?? this.fuelTypes,
      selectedFuelType: selectedFuelType ?? this.selectedFuelType,
      litersToRefuel: litersToRefuel ?? this.litersToRefuel,
      consumptionLitersPer100Km:
          consumptionLitersPer100Km ?? this.consumptionLitersPer100Km,
      currentLatitude: currentLatitude ?? this.currentLatitude,
      currentLongitude: currentLongitude ?? this.currentLongitude,
      best: clearBest ? null : (best ?? this.best),
      otherOptions: otherOptions ?? this.otherOptions,
      extraTripCost:
          clearExtraTripCost ? null : (extraTripCost ?? this.extraTripCost),
      savingsVsAverage: clearSavingsVsAverage
          ? null
          : (savingsVsAverage ?? this.savingsVsAverage),
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
