using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Providers;
using GorivoBA.Infrastructure.Options;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;

public sealed class GoogleRoutesProvider(
    GoogleRoutesApiClient routesApi,
    IOptions<GoogleMapsOptions> options,
    ILogger<GoogleRoutesProvider> logger) : IRoutingProvider
{
    public async Task<RouteEstimateDto> EstimateAsync(
        double originLatitude,
        double originLongitude,
        double destinationLatitude,
        double destinationLongitude,
        CancellationToken cancellationToken = default)
    {
        if (!options.Value.IsConfigured)
        {
            logger.LogInformation("Google Maps API ključ nije postavljen. Vraća se stub procjena za postojeće trip endpointe.");
            var distanceKm = HaversineKm(originLatitude, originLongitude, destinationLatitude, destinationLongitude);
            var durationMinutes = Math.Max(1, (int)Math.Round(distanceKm / 70.0 * 60.0));
            return new RouteEstimateDto(
                Math.Round(distanceKm, 1),
                durationMinutes,
                "google-routes-stub",
                "Stub procjena (Haversine). Google Maps API ključ nije konfigurisan.");
        }

        var route = await ComputeRouteAsync(
            new RouteWaypointDto(originLatitude, originLongitude, null),
            new RouteWaypointDto(destinationLatitude, destinationLongitude, null),
            cancellationToken);

        return new RouteEstimateDto(route.DistanceKm, Math.Max(1, route.DurationMinutes), "google-routes", null);
    }

    public Task<ComputedRouteDto> ComputeRouteAsync(
        RouteWaypointDto origin,
        RouteWaypointDto destination,
        CancellationToken cancellationToken = default) =>
        routesApi.ComputeRouteAsync(origin, destination, cancellationToken);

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
