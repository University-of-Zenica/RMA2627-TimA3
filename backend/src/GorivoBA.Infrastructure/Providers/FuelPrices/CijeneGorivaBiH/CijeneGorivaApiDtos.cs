using System.Text.Json.Serialization;

namespace GorivoBA.Infrastructure.Providers.FuelPrices.CijeneGorivaBiH;

public sealed class CijeneGorivaCoverageDto
{
    [JsonPropertyName("region")]
    public string? Region { get; set; }

    [JsonPropertyName("regionEn")]
    public string? RegionEn { get; set; }

    [JsonPropertyName("note")]
    public string? Note { get; set; }

    [JsonPropertyName("historySince")]
    public string? HistorySince { get; set; }

    [JsonPropertyName("updateFrequency")]
    public string? UpdateFrequency { get; set; }
}

public class CijeneGorivaEnvelopeDto
{
    [JsonPropertyName("source")]
    public string? Source { get; set; }

    [JsonPropertyName("sourceUrl")]
    public string? SourceUrl { get; set; }

    [JsonPropertyName("license")]
    public string? License { get; set; }

    [JsonPropertyName("licenseUrl")]
    public string? LicenseUrl { get; set; }

    [JsonPropertyName("attribution")]
    public string? Attribution { get; set; }

    [JsonPropertyName("currency")]
    public string? Currency { get; set; }

    [JsonPropertyName("unit")]
    public string? Unit { get; set; }

    [JsonPropertyName("vatIncluded")]
    public bool VatIncluded { get; set; }

    [JsonPropertyName("coverage")]
    public CijeneGorivaCoverageDto? Coverage { get; set; }

    [JsonPropertyName("dataUpdatedAt")]
    public DateTimeOffset? DataUpdatedAt { get; set; }

    [JsonPropertyName("generatedAt")]
    public DateTimeOffset? GeneratedAt { get; set; }

    [JsonPropertyName("docs")]
    public string? Docs { get; set; }
}

public sealed class CijeneGorivaNationalCheapestDto
{
    [JsonPropertyName("price")]
    public decimal Price { get; set; }

    [JsonPropertyName("stationName")]
    public string? StationName { get; set; }

    [JsonPropertyName("cityName")]
    public string? CityName { get; set; }

    [JsonPropertyName("citySlug")]
    public string? CitySlug { get; set; }

    [JsonPropertyName("tiedStations")]
    public int TiedStations { get; set; }

    [JsonPropertyName("url")]
    public string? Url { get; set; }
}

public sealed class CijeneGorivaNationalFuelDto
{
    [JsonPropertyName("fuelType")]
    public string? FuelType { get; set; }

    [JsonPropertyName("label")]
    public string? Label { get; set; }

    [JsonPropertyName("min")]
    public decimal? Min { get; set; }

    [JsonPropertyName("avg")]
    public decimal? Avg { get; set; }

    [JsonPropertyName("max")]
    public decimal? Max { get; set; }

    [JsonPropertyName("stationCount")]
    public int StationCount { get; set; }

    [JsonPropertyName("cheapest")]
    public CijeneGorivaNationalCheapestDto? Cheapest { get; set; }

    [JsonPropertyName("url")]
    public string? Url { get; set; }
}

public sealed class CijeneGorivaNationalPricesDto : CijeneGorivaEnvelopeDto
{
    [JsonPropertyName("stationCount")]
    public int StationCount { get; set; }

    [JsonPropertyName("cityCount")]
    public int CityCount { get; set; }

    [JsonPropertyName("fuels")]
    public List<CijeneGorivaNationalFuelDto> Fuels { get; set; } = [];
}

public sealed class CijeneGorivaCityIndexItemDto
{
    [JsonPropertyName("slug")]
    public string? Slug { get; set; }

    [JsonPropertyName("name")]
    public string? Name { get; set; }

    [JsonPropertyName("url")]
    public string? Url { get; set; }

    [JsonPropertyName("apiUrl")]
    public string? ApiUrl { get; set; }

    [JsonPropertyName("cheapest")]
    public Dictionary<string, decimal?> Cheapest { get; set; } = new(StringComparer.Ordinal);
}

public sealed class CijeneGorivaCityIndexDto : CijeneGorivaEnvelopeDto
{
    [JsonPropertyName("count")]
    public int Count { get; set; }

    [JsonPropertyName("cities")]
    public List<CijeneGorivaCityIndexItemDto> Cities { get; set; } = [];
}

public sealed class CijeneGorivaCityCheapestDto
{
    [JsonPropertyName("price")]
    public decimal Price { get; set; }

    [JsonPropertyName("stationName")]
    public string? StationName { get; set; }

    [JsonPropertyName("url")]
    public string? Url { get; set; }
}

public sealed class CijeneGorivaCityFuelDto
{
    [JsonPropertyName("fuelType")]
    public string? FuelType { get; set; }

    [JsonPropertyName("label")]
    public string? Label { get; set; }

    [JsonPropertyName("min")]
    public decimal? Min { get; set; }

    [JsonPropertyName("avg")]
    public decimal? Avg { get; set; }

    [JsonPropertyName("max")]
    public decimal? Max { get; set; }

    [JsonPropertyName("stationCount")]
    public int StationCount { get; set; }

    [JsonPropertyName("cheapest")]
    public CijeneGorivaCityCheapestDto? Cheapest { get; set; }
}

public sealed class CijeneGorivaCityLinksDto
{
    [JsonPropertyName("page")]
    public string? Page { get; set; }

    [JsonPropertyName("cities")]
    public string? Cities { get; set; }
}

public sealed class CijeneGorivaCityDetailDto : CijeneGorivaEnvelopeDto
{
    [JsonPropertyName("slug")]
    public string? Slug { get; set; }

    [JsonPropertyName("name")]
    public string? Name { get; set; }

    [JsonPropertyName("url")]
    public string? Url { get; set; }

    [JsonPropertyName("stationCount")]
    public int StationCount { get; set; }

    [JsonPropertyName("fuels")]
    public List<CijeneGorivaCityFuelDto> Fuels { get; set; } = [];

    [JsonPropertyName("detail")]
    public string? Detail { get; set; }

    [JsonPropertyName("links")]
    public CijeneGorivaCityLinksDto? Links { get; set; }
}

public sealed class CijeneGorivaStatusCountsDto
{
    [JsonPropertyName("cities")]
    public int Cities { get; set; }

    [JsonPropertyName("stations")]
    public int Stations { get; set; }

    [JsonPropertyName("fuels")]
    public int Fuels { get; set; }
}

public sealed class CijeneGorivaStatusDto
{
    [JsonPropertyName("status")]
    public string? Status { get; set; }

    [JsonPropertyName("service")]
    public string? Service { get; set; }

    [JsonPropertyName("version")]
    public string? Version { get; set; }

    [JsonPropertyName("buildAt")]
    public DateTimeOffset? BuildAt { get; set; }

    [JsonPropertyName("dataUpdatedAt")]
    public DateTimeOffset? DataUpdatedAt { get; set; }

    [JsonPropertyName("updateFrequency")]
    public string? UpdateFrequency { get; set; }

    [JsonPropertyName("counts")]
    public CijeneGorivaStatusCountsDto? Counts { get; set; }

    [JsonPropertyName("endpoints")]
    public List<string> Endpoints { get; set; } = [];
}
