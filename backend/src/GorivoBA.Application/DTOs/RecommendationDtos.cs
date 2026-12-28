using GorivoBA.Domain.Enums;

namespace GorivoBA.Application.DTOs;

public sealed record RecommendFuelStopRequest(
    Guid? VehicleId,
    Guid? FuelTypeId,
    double CurrentLatitude,
    double CurrentLongitude,
    decimal? LitersToRefuel,
    decimal? ConsumptionLitersPer100Km = null);

public sealed record RecommendFuelStopDto(
    Guid StationId,
    string StationName,
    string CityName,
    double Latitude,
    double Longitude,
    decimal FuelPrice,
    CurrencyCode Currency,
    double DetourKm,
    decimal EstimatedFuelCost,
    string Explanation);
