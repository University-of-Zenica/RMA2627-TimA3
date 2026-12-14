import 'trip_place.dart';

class VehicleInfo {
  const VehicleInfo({
    required this.id,
    required this.label,
    required this.consumptionLitersPer100Km,
  });

  final String? id;
  final String label;
  final double consumptionLitersPer100Km;

  String get displayLabel =>
      '$label · ${consumptionLitersPer100Km.toStringAsFixed(1)} l/100 km';

  VehicleInfo copyWith({
    String? id,
    String? label,
    double? consumptionLitersPer100Km,
  }) {
    return VehicleInfo(
      id: id ?? this.id,
      label: label ?? this.label,
      consumptionLitersPer100Km:
          consumptionLitersPer100Km ?? this.consumptionLitersPer100Km,
    );
  }
}

class DayFuelStop {
  const DayFuelStop({
    required this.stationId,
    required this.stationName,
    required this.cityName,
    required this.latitude,
    required this.longitude,
    required this.fuelPrice,
    required this.estimatedFuelCost,
  });

  final String stationId;
  final String stationName;
  final String cityName;
  final double latitude;
  final double longitude;
  final double fuelPrice;
  final double estimatedFuelCost;
}

class TripDaySegment {
  const TripDaySegment({
    required this.dayNumber,
    required this.from,
    required this.to,
    required this.distanceKm,
    required this.durationMinutes,
    this.fuelStop,
  });

  final int dayNumber;
  final TripPlace from;
  final TripPlace to;
  final double distanceKm;
  final int durationMinutes;
  final DayFuelStop? fuelStop;

  String get title => 'Dan $dayNumber: ${from.label} → ${to.label}';
}

class TripPlan {
  const TripPlan({
    required this.dayCount,
    required this.totalDistanceKm,
    required this.totalDurationMinutes,
    required this.estimatedFuelCostKm,
    required this.segments,
  });

  final int dayCount;
  final double totalDistanceKm;
  final int totalDurationMinutes;
  final double estimatedFuelCostKm;
  final List<TripDaySegment> segments;
}
