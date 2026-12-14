import 'station_detail.dart';

/// Izvor detalja pumpe (kasnije HTTP adapter prema `GET /api/stations/{id}`).
abstract class StationDetailsRepository {
  Future<StationDetail> fetchById(String id);
}
