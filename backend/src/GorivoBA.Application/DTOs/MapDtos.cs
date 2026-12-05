namespace GorivoBA.Application.DTOs;

public sealed record MapQuery(
    Guid? CityId,
    double? Latitude,
    double? Longitude,
    double? RadiusKm);

public sealed record MapStationDto(
    Guid Id,
    string Name,
    string BrandName,
    Guid CityId,
    string CityName,
    double Latitude,
    double Longitude,
    string Address);

public sealed record PlaceSuggestionDto(
    string PlaceId,
    string Name,
    string Address,
    double Latitude,
    double Longitude);
