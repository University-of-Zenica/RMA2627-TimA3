import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fuel_price_api_repository.dart';
import '../domain/fuel_price_repository.dart';
import '../domain/fuel_type.dart';
import 'prices_ui_state.dart';

final fuelPriceRepositoryProvider = Provider<FuelPriceRepository>((ref) {
  return FuelPriceApiRepository();
});

final pricesControllerProvider =
    AsyncNotifierProvider<PricesController, PricesUiState>(PricesController.new);

class PricesController extends AsyncNotifier<PricesUiState> {
  String _city = 'Zenica';
  FuelCategory _category = FuelCategory.petrol;
  PriceSort _sort = PriceSort.cheapest;

  @override
  Future<PricesUiState> build() => _load(city: _city);

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _load(city: _city, category: _category, sort: _sort),
    );
  }

  Future<void> selectCity(String city) async {
    final current = state.asData?.value;
    _city = city;
    _category = current?.category ?? _category;
    _sort = current?.sort ?? _sort;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _load(
        city: city,
        category: _category,
        sort: _sort,
      ),
    );
  }

  void selectCategory(FuelCategory category) {
    _category = category;
    _update((value) => value.copyWith(category: category));
  }

  void selectSort(PriceSort sort) {
    _sort = sort;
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
