import '../domain/station_detail.dart';

/// UI stanja za detalje pumpe.
sealed class StationDetailsState {
  const StationDetailsState();
}

class StationDetailsLoading extends StationDetailsState {
  const StationDetailsLoading();
}

class StationDetailsError extends StationDetailsState {
  const StationDetailsError(this.message);

  final String message;
}

class StationDetailsSuccess extends StationDetailsState {
  const StationDetailsSuccess({
    required this.station,
    this.isFavorite = false,
  });

  final StationDetail station;
  final bool isFavorite;

  StationDetailsSuccess copyWith({
    StationDetail? station,
    bool? isFavorite,
  }) {
    return StationDetailsSuccess(
      station: station ?? this.station,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
