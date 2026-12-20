import '../../../../core/network/api_client.dart';
import '../../domain/station_detail.dart';
import '../../domain/station_details_repository.dart';
import '../models/station_detail_model.dart';

/// HTTP adapter za `GET /api/stations/{id}`.
class StationDetailsApiRepository implements StationDetailsRepository {
  StationDetailsApiRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<StationDetail> fetchById(String id) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/api/stations/$id',
    );

    final data = response.data;
    if (data == null) {
      throw StateError('Prazan odgovor za GET /api/stations/$id');
    }

    return StationDetailModel.fromJson(data).toDomain();
  }
}
