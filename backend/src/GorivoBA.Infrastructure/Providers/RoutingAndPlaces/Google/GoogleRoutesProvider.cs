using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Providers;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;

/// <summary>
/// Stub za Google Routes API (EU/regija, free plan). Bez pravog ključa vraća grubu procjenu.
/// </summary>
public sealed class GoogleRoutesProvider(
    IConfiguration configuration,
    ILogger<GoogleRoutesProvider> logger) : IRoutingProvider
{
    public Task<RouteEstimateDto> EstimateAsync(
        double originLatitude,
        double originLongitude,
        double destinationLatitude,
        double destinationLongitude,
        CancellationToken cancellationToken = default)
    {
        var apiKey = configuration["Google:RoutesApiKey"];
        if (string.IsNullOrWhiteSpace(apiKey))
        {
            logger.LogInformation("Google Routes API ključ nije postavljen (Google:RoutesApiKey). Vraća se stub procjena.");
        }

        var distanceKm = HaversineKm(originLatitude, originLongitude, destinationLatitude, destinationLongitude);
        var durationMinutes = Math.Max(1, (int)Math.Round(distanceKm / 70.0 * 60.0));

        return Task.FromResult(new RouteEstimateDto(
            Math.Round(distanceKm, 1),
            durationMinutes,
            "google-routes-stub",
            "Stub procjena (Haversine). Zamijeniti stvarnim Google Routes pozivom."));
    }

    private static double HaversineKm(double lat1, double lon1, double lat2, double lon2)
    {
        const double r = 6371;
        var dLat = DegreesToRadians(lat2 - lat1);
        var dLon = DegreesToRadians(lon2 - lon1);
        var a = Math.Sin(dLat / 2) * Math.Sin(dLat / 2)
                + Math.Cos(DegreesToRadians(lat1)) * Math.Cos(DegreesToRadians(lat2))
                * Math.Sin(dLon / 2) * Math.Sin(dLon / 2);
        return r * 2 * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1 - a));
    }

    private static double DegreesToRadians(double degrees) => degrees * Math.PI / 180.0;
}
