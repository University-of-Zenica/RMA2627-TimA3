import '../domain/fuel_price_repository.dart';
import '../domain/fuel_station.dart';
import 'mock_fuel_catalog.dart';
import 'models/fuel_station_model.dart';

class MockFuelPriceRepository implements FuelPriceRepository {
  @override
  Future<List<String>> fetchCities() async => MockFuelCatalog.cities;

  @override
  Future<List<FuelStation>> fetchStations({required String city}) async {
    return MockFuelCatalog.stationsFor(city)
        .map(FuelStationModel.fromJson)
        .map((model) => model.toDomain())
        .toList(growable: false);
  }
}
