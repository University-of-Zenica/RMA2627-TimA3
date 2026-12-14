/// Backend bazni URL (lokalni ASP.NET Core).
abstract final class ApiConstants {
  static const String baseUrl = 'http://localhost:5225';

  /// Seed demo vozilo iz DbSeeder-a (nema Vehicles API).
  static const String demoVehicleId = '44444444-4444-4444-4444-444444444444';
  static const String demoVehicleLabel = 'Moje vozilo';
  static const double demoConsumptionLitersPer100Km = 6.4;
}
