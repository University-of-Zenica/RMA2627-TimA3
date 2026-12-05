using GorivoBA.Application.Interfaces.Providers;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace GorivoBA.Infrastructure.Providers.FuelPrices.CijeneGorivaBiH;

/// <summary>
/// Budući adapter za cijenegoriva.ba. Dok dozvola/API ključ ne stigne, vraća prazan skup.
/// </summary>
public sealed class CijeneGorivaProvider(
    IConfiguration configuration,
    ILogger<CijeneGorivaProvider> logger) : IFuelPriceProvider
{
    public string SourceName => "cijenegoriva.ba";

    public Task<IReadOnlyList<FuelPriceSnapshot>> GetLatestAsync(CancellationToken cancellationToken = default)
    {
        var apiKey = configuration["CijeneGoriva:ApiKey"];
        if (string.IsNullOrWhiteSpace(apiKey))
        {
            logger.LogInformation("CijeneGoriva provider nije konfigurisan (CijeneGoriva:ApiKey). Koristiti seed/fallback.");
        }

        IReadOnlyList<FuelPriceSnapshot> empty = [];
        return Task.FromResult(empty);
    }
}
