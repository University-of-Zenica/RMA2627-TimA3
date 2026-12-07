import 'fuel_station.dart';

/// Izvor cijena. Mock sada, kasnije HTTP adapter prema backendu.
abstract class FuelPriceRepository {
  Future<List<FuelStation>> fetchStations({required String city});

  Future<List<String>> fetchCities();
}
