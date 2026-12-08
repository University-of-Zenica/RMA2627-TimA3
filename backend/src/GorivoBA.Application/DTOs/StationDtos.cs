namespace GorivoBA.Application.DTOs;

public sealed record StationListItemDto(
    Guid Id,
    string Name,
    string BrandName,
    Guid CityId,
    string CityName,
    string Address,
    double Latitude,
    double Longitude,
    string OpeningHours);

public sealed record StationDetailDto(
    Guid Id,
    string Name,
    string BrandName,
    string Description,
    Guid CityId,
    string CityName,
    string Address,
    double Latitude,
    double Longitude,
    string OpeningHours,
    string? Phone,
    IReadOnlyList<FuelPriceDto> Prices);
