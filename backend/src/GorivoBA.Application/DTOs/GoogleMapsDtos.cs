namespace GorivoBA.Application.DTOs;

public sealed record RouteWaypointDto(
    double? Latitude,
    double? Longitude,
    string? Address);

public sealed record CalculateRouteRequest(
    RouteWaypointDto Origin,
    RouteWaypointDto Destination,
    double? FuelConsumptionLPer100Km,
    decimal? FuelPricePerLiter);

public sealed record CalculateRouteResponse(
    double DistanceKm,
    int DurationMinutes,
    string EncodedPolyline,
    double? EstimatedFuelLiters,
    decimal? EstimatedFuelCost);

public sealed record ComputedRouteDto(
    double DistanceKm,
    int DurationMinutes,
    string EncodedPolyline);

public sealed record GasStationSearchQuery(
    double? Latitude,
    double? Longitude,
    int? RadiusMeters,
    string? Query);

public sealed record GasStationPlaceDto(
    string PlaceId,
    string Name,
    string Address,
    double Latitude,
    double Longitude,
    double? DistanceKm);

public sealed record PlaceAutocompleteQuery(
    string Input,
    string? SessionToken,
    string? RegionCode);

public sealed record PlaceAutocompleteDto(
    string PlaceId,
    string Description,
    string? MainText,
    string? SecondaryText);

public sealed record GeocodeResultDto(
    string FormattedAddress,
    double Latitude,
    double Longitude,
    string? PlaceId);
