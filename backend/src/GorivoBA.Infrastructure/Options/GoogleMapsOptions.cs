namespace GorivoBA.Infrastructure.Options;

public sealed class GoogleMapsOptions
{
    public const string SectionName = "GoogleMaps";

    public string ApiKey { get; set; } = string.Empty;

    public int TimeoutSeconds { get; set; } = 15;

    public bool Enabled { get; set; } = true;

    public string DefaultRegionCode { get; set; } = "BA";

    public int MaxNearbyRadiusMeters { get; set; } = 50_000;

    public bool IsConfigured => Enabled && !string.IsNullOrWhiteSpace(ApiKey);
}
