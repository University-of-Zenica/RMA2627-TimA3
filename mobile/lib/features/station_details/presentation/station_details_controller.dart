import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/station_details_api_repository.dart';
import '../domain/station_details_repository.dart';
import 'station_details_state.dart';

final stationDetailsRepositoryProvider = Provider<StationDetailsRepository>((
  ref,
) {
  return StationDetailsApiRepository();
});

final stationDetailsControllerProvider = NotifierProvider.family<
    StationDetailsController,
    StationDetailsState,
    String>(StationDetailsController.new);

class StationDetailsController extends Notifier<StationDetailsState> {
  StationDetailsController(this.stationId);

  final String stationId;

  @override
  StationDetailsState build() {
    Future.microtask(() => load(stationId));
    return const StationDetailsLoading();
  }

  Future<void> load([String? stationId]) async {
    final id = stationId ?? this.stationId;
    final previousFavorite = switch (state) {
      StationDetailsSuccess(:final isFavorite) => isFavorite,
      _ => false,
    };
    state = const StationDetailsLoading();

    try {
      final repository = ref.read(stationDetailsRepositoryProvider);
      final station = await repository.fetchById(id);
      state = StationDetailsSuccess(
        station: station,
        isFavorite: previousFavorite,
      );
    } on DioException catch (error) {
      state = StationDetailsError(_messageFromDio(error));
    } catch (error) {
      state = StationDetailsError(error.toString());
    }
  }

  void toggleFavorite() {
    final current = state;
    if (current is! StationDetailsSuccess) return;
    state = current.copyWith(isFavorite: !current.isFavorite);
  }

  String _messageFromDio(DioException error) {
    final status = error.response?.statusCode;
    if (status == 404) {
      return 'Pumpa nije pronađena.';
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Nema veze sa serverom.';
    }
    return error.message ?? 'Greška pri učitavanju detalja pumpe.';
  }
}
