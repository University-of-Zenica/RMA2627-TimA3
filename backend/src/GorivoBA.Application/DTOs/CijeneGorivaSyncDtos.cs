namespace GorivoBA.Application.DTOs;

public sealed record CijeneGorivaSyncResultDto(
    bool Success,
    DateTimeOffset? DataUpdatedAt,
    int CitiesProcessed,
    int CitiesAdded,
    int CitiesUpdated,
    int BrandsProcessed,
    int BrandsAdded,
    int BrandsUpdated,
    int StationsProcessed,
    int StationsAdded,
    int StationsUpdated,
    int PricesProcessed,
    int PricesAdded,
    int PricesUpdated,
    IReadOnlyList<string> Errors,
    string? Note);
