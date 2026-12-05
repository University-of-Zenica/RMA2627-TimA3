using GorivoBA.Domain.Enums;

namespace GorivoBA.Application.DTOs;

public sealed record PriceQuery(
    Guid? CityId,
    Guid? FuelTypeId,
    FuelCategoryType? Category,
    string Sort = "price");

public sealed record FuelPriceDto(
    Guid Id,
    Guid StationId,
    string StationName,
    Guid CityId,
    string CityName,
    Guid FuelTypeId,
    string FuelTypeName,
    FuelCategoryType Category,
    decimal Amount,
    CurrencyCode Currency,
    DateTimeOffset ObservedAt,
    string Source);

public sealed record FuelTypeDto(
    Guid Id,
    string Code,
    string Name,
    FuelCategoryType Category);
