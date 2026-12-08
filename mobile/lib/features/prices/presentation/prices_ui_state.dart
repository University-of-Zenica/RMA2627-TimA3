import '../domain/fuel_station.dart';
import '../domain/fuel_type.dart';

enum PriceSort { cheapest, expensive, nearest, name }

extension PriceSortX on PriceSort {
  String get label => switch (this) {
    PriceSort.cheapest => 'najjeftinije',
    PriceSort.expensive => 'najskuplje',
    PriceSort.nearest => 'najbliže',
    PriceSort.name => 'naziv',
  };
}

class PricesFilter {
  const PricesFilter({this.maxDistanceKm, this.brand});

  final double? maxDistanceKm;
  final String? brand;

  bool get isActive => maxDistanceKm != null || brand != null;

  PricesFilter copyWith({
    double? maxDistanceKm,
    String? brand,
    bool clearDistance = false,
    bool clearBrand = false,
  }) {
    return PricesFilter(
      maxDistanceKm: clearDistance ? null : (maxDistanceKm ?? this.maxDistanceKm),
      brand: clearBrand ? null : (brand ?? this.brand),
    );
  }
}

class PricesUiState {
  const PricesUiState({
    required this.city,
    required this.cities,
    required this.stations,
    required this.category,
    required this.sort,
    required this.filter,
  });

  final String city;
  final List<String> cities;
  final List<FuelStation> stations;
  final FuelCategory category;
  final PriceSort sort;
  final PricesFilter filter;

  DateTime? get updatedAt =>
      stations.isEmpty ? null : stations.first.updatedAt;

  List<String> get brands {
    final values = stations.map((s) => s.brand).toSet().toList()..sort();
    return values;
  }

  List<FuelStation> get visibleStations {
    final filtered = stations.where((station) {
      if (filter.maxDistanceKm != null &&
          station.distanceKm > filter.maxDistanceKm!) {
        return false;
      }
      if (filter.brand != null && station.brand != filter.brand) {
        return false;
      }
      return station.priceOf(category.primaryFuel) != null;
    }).toList();

    filtered.sort((a, b) {
      return switch (sort) {
        PriceSort.cheapest => a.primaryPrice(category).compareTo(
          b.primaryPrice(category),
        ),
        PriceSort.expensive => b.primaryPrice(category).compareTo(
          a.primaryPrice(category),
        ),
        PriceSort.nearest => a.distanceKm.compareTo(b.distanceKm),
        PriceSort.name => a.name.compareTo(b.name),
      };
    });
    return filtered;
  }

  String? get cheapestStationId {
    final visible = visibleStations;
    if (visible.isEmpty) return null;
    var cheapest = visible.first;
    for (final station in visible.skip(1)) {
      final priceCmp = station.primaryPrice(category).compareTo(
        cheapest.primaryPrice(category),
      );
      if (priceCmp < 0 ||
          (priceCmp == 0 && station.distanceKm < cheapest.distanceKm)) {
        cheapest = station;
      }
    }
    return cheapest.id;
  }

  PricesUiState copyWith({
    String? city,
    List<String>? cities,
    List<FuelStation>? stations,
    FuelCategory? category,
    PriceSort? sort,
    PricesFilter? filter,
  }) {
    return PricesUiState(
      city: city ?? this.city,
      cities: cities ?? this.cities,
      stations: stations ?? this.stations,
      category: category ?? this.category,
      sort: sort ?? this.sort,
      filter: filter ?? this.filter,
    );
  }
}
