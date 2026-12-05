namespace GorivoBA.Application.DTOs;

public sealed record CreateTripRequest(
    string Name,
    string OriginLabel,
    string DestinationLabel,
    double OriginLatitude,
    double OriginLongitude,
    double DestinationLatitude,
    double DestinationLongitude,
    DateOnly StartDate,
    int DayCount);

public sealed record TripStopDto(
    Guid Id,
    Guid? StationId,
    string? StationName,
    int Sequence,
    string Kind,
    string? Note);

public sealed record TripStageDto(
    Guid Id,
    int DayNumber,
    string FromLabel,
    string ToLabel,
    double DistanceKm,
    int DurationMinutes,
    IReadOnlyList<TripStopDto> Stops);

public sealed record TripDto(
    Guid Id,
    string Name,
    string OriginLabel,
    string DestinationLabel,
    DateOnly StartDate,
    int DayCount,
    IReadOnlyList<TripStageDto> Stages);

public sealed record RouteEstimateDto(
    double DistanceKm,
    int DurationMinutes,
    string Provider,
    string? Notes);
