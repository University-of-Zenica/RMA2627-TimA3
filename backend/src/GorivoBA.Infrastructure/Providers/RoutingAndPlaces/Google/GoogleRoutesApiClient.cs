using System.Globalization;
using System.Net.Http.Json;
using System.Text.Json.Serialization;
using GorivoBA.Application.DTOs;
using GorivoBA.Application.Exceptions;
using GorivoBA.Infrastructure.Options;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;

public sealed class GoogleRoutesApiClient(
    HttpClient httpClient,
    IOptions<GoogleMapsOptions> options,
    ILogger<GoogleRoutesApiClient> logger)
{
    private const string FieldMask = "routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline";

    public async Task<ComputedRouteDto> ComputeRouteAsync(
        RouteWaypointDto origin,
        RouteWaypointDto destination,
        CancellationToken cancellationToken)
    {
        var maps = options.Value;
        GoogleMapsGuard.EnsureConfigured(maps);

        var payload = new ComputeRoutesRequest(
            ToWaypoint(origin),
            ToWaypoint(destination),
            "DRIVE",
            "TRAFFIC_UNAWARE",
            "bs",
            maps.DefaultRegionCode,
            "METRIC",
            "OVERVIEW",
            "ENCODED_POLYLINE");

        using var request = new HttpRequestMessage(HttpMethod.Post, "directions/v2:computeRoutes")
        {
            Content = JsonContent.Create(payload, options: GoogleApiJson.Options)
        };
        request.Headers.TryAddWithoutValidation("X-Goog-Api-Key", maps.ApiKey);
        request.Headers.TryAddWithoutValidation("X-Goog-FieldMask", FieldMask);

        var response = await SendAsync<ComputeRoutesResponse>(request, cancellationToken);
        var route = response.Routes?.FirstOrDefault();
        if (route is null)
        {
            throw new ArgumentException("Ruta nije pronađena za zadate tačke.");
        }

        var distanceKm = Math.Round((route.DistanceMeters ?? 0) / 1000d, 2, MidpointRounding.AwayFromZero);
        var durationMinutes = ParseDurationMinutes(route.Duration);
        var polyline = route.Polyline?.EncodedPolyline ?? string.Empty;

        return new ComputedRouteDto(distanceKm, durationMinutes, polyline);
    }

    private async Task<T> SendAsync<T>(HttpRequestMessage request, CancellationToken cancellationToken)
    {
        try
        {
            using var response = await httpClient.SendAsync(request, cancellationToken);
            var body = await response.Content.ReadAsStringAsync(cancellationToken);
            if (!response.IsSuccessStatusCode)
            {
                logger.LogWarning("Google Routes API nije uspio ({StatusCode}): {Body}", (int)response.StatusCode, body);
                throw new GoogleMapsRequestException($"Google Routes API vratio {(int)response.StatusCode}.");
            }

            var payload = System.Text.Json.JsonSerializer.Deserialize<T>(body, GoogleApiJson.Options);
            if (payload is null)
            {
                throw new GoogleMapsRequestException("Google Routes API vratio prazan JSON.");
            }

            return payload;
        }
        catch (TaskCanceledException ex) when (!cancellationToken.IsCancellationRequested)
        {
            logger.LogWarning(ex, "Google Routes API zahtjev je istekao.");
            throw new GoogleMapsRequestException("Google Routes API zahtjev je istekao.", ex);
        }
        catch (HttpRequestException ex) when (ex is not GoogleMapsRequestException)
        {
            logger.LogWarning(ex, "Google Routes API zahtjev nije uspio.");
            throw new GoogleMapsRequestException("Google Routes API zahtjev nije uspio.", ex);
        }
    }

    private static GoogleWaypoint ToWaypoint(RouteWaypointDto waypoint)
    {
        if (waypoint.Latitude is double latitude && waypoint.Longitude is double longitude)
        {
            return new GoogleWaypoint(new GoogleLocation(new GoogleLatLng(latitude, longitude)), null);
        }

        return new GoogleWaypoint(null, waypoint.Address!.Trim());
    }

    private static int ParseDurationMinutes(string? duration)
    {
        if (string.IsNullOrWhiteSpace(duration))
        {
            return 0;
        }

        var raw = duration.Trim();
        if (raw.EndsWith('s') || raw.EndsWith('S'))
        {
            raw = raw[..^1];
        }

        if (!double.TryParse(raw, NumberStyles.Float, CultureInfo.InvariantCulture, out var seconds))
        {
            return 0;
        }

        return Math.Max(0, (int)Math.Round(seconds / 60d, MidpointRounding.AwayFromZero));
    }

    private sealed record ComputeRoutesRequest(
        GoogleWaypoint Origin,
        GoogleWaypoint Destination,
        string TravelMode,
        string RoutingPreference,
        string LanguageCode,
        string RegionCode,
        string Units,
        string PolylineQuality,
        string PolylineEncoding);

    private sealed record GoogleWaypoint(GoogleLocation? Location, string? Address);

    private sealed record GoogleLocation(GoogleLatLng LatLng);

    private sealed record GoogleLatLng(double Latitude, double Longitude);

    private sealed class ComputeRoutesResponse
    {
        public List<GoogleRoute>? Routes { get; set; }
    }

    private sealed class GoogleRoute
    {
        public int? DistanceMeters { get; set; }

        public string? Duration { get; set; }

        public GooglePolyline? Polyline { get; set; }
    }

    private sealed class GooglePolyline
    {
        [JsonPropertyName("encodedPolyline")]
        public string? EncodedPolyline { get; set; }
    }
}
