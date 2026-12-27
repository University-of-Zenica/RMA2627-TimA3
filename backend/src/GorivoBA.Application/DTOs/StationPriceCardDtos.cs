namespace GorivoBA.Application.DTOs;

public sealed record StationPriceCardQuery(Guid? CityId, double? Latitude, double? Longitude);

public sealed record StationPriceCardDto(
    Guid Id,
    string Name,
    string Brand,
    string City,
    double? DistanceKm,
    IReadOnlyDictionary<string, decimal> Prices,
    DateTimeOffset UpdatedAt,
    double Latitude,
    double Longitude);
