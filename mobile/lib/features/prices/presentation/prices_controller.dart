import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_fuel_price_repository.dart';
import '../domain/fuel_price_repository.dart';
import '../domain/fuel_type.dart';
import 'prices_ui_state.dart';

final fuelPriceRepositoryProvider = Provider<FuelPriceRepository>((ref) {
  return MockFuelPriceRepository();
});

final pricesControllerProvider =
    AsyncNotifierProvider<PricesController, PricesUiState>(PricesController.new);

class PricesController extends AsyncNotifier<PricesUiState> {
  @override
  Future<PricesUiState> build() => _load(city: 'Zenica');

  Future<void> selectCity(String city) async {
    final current = state.asData?.value;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _load(
        city: city,
        category: current?.category ?? FuelCategory.petrol,
        sort: current?.sort ?? PriceSort.cheapest,
      ),
    );
  }

  void selectCategory(FuelCategory category) {
    _update((value) => value.copyWith(category: category));
  }

  void selectSort(PriceSort sort) {
    _update((value) => value.copyWith(sort: sort));
  }

  void applyFilter(PricesFilter filter) {
    _update((value) => value.copyWith(filter: filter));
  }

  Future<PricesUiState> _load({
    required String city,
    FuelCategory category = FuelCategory.petrol,
    PriceSort sort = PriceSort.cheapest,
  }) async {
    final repository = ref.read(fuelPriceRepositoryProvider);
    final cities = await repository.fetchCities();
    final stations = await repository.fetchStations(city: city);
    return PricesUiState(
      city: city,
      cities: cities,
      stations: stations,
      category: category,
      sort: sort,
      filter: const PricesFilter(),
    );
  }

  void _update(PricesUiState Function(PricesUiState value) transform) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(transform(current));
  }
}
