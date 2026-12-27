using System.Text.Json.Serialization;
using GorivoBA.Application.DTOs;
using GorivoBA.Application.Exceptions;
using GorivoBA.Infrastructure.Options;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;

public sealed class GoogleGeocodingApiClient(
    HttpClient httpClient,
    IOptions<GoogleMapsOptions> options,
    ILogger<GoogleGeocodingApiClient> logger)
{
    public async Task<GeocodeResultDto> GeocodeAsync(string address, CancellationToken cancellationToken)
    {
        var maps = options.Value;
        GoogleMapsGuard.EnsureConfigured(maps);

        var region = string.IsNullOrWhiteSpace(maps.DefaultRegionCode)
            ? "ba"
            : maps.DefaultRegionCode.Trim().ToLowerInvariant();

        var url =
            $"maps/api/geocode/json?address={Uri.EscapeDataString(address)}&language=bs&region={Uri.EscapeDataString(region)}&key={Uri.EscapeDataString(maps.ApiKey)}";

        try
        {
            using var response = await httpClient.GetAsync(url, cancellationToken);
            var body = await response.Content.ReadAsStringAsync(cancellationToken);
            if (!response.IsSuccessStatusCode)
            {
                logger.LogWarning("Google Geocoding API nije uspio ({StatusCode}).", (int)response.StatusCode);
                throw new GoogleMapsRequestException($"Google Geocoding API vratio {(int)response.StatusCode}.");
            }

            var payload = System.Text.Json.JsonSerializer.Deserialize<GeocodeResponse>(body, GeocodeJsonOptions);
            if (payload is null)
            {
                throw new GoogleMapsRequestException("Google Geocoding API vratio prazan JSON.");
            }

            if (string.Equals(payload.Status, "ZERO_RESULTS", StringComparison.OrdinalIgnoreCase))
            {
                throw new ArgumentException("Adresa nije pronađena.");
            }

            if (!string.Equals(payload.Status, "OK", StringComparison.OrdinalIgnoreCase))
            {
                logger.LogWarning("Google Geocoding API status {Status}: {Error}", payload.Status, payload.ErrorMessage);
                throw new GoogleMapsRequestException($"Google Geocoding API status: {payload.Status}.");
            }

            var first = payload.Results?.FirstOrDefault();
            var location = first?.Geometry?.Location;
            if (first is null || location is null)
            {
                throw new ArgumentException("Adresa nije pronađena.");
            }

            return new GeocodeResultDto(
                first.FormattedAddress ?? address,
                location.Lat,
                location.Lng,
                first.PlaceId);
        }
        catch (TaskCanceledException ex) when (!cancellationToken.IsCancellationRequested)
        {
            logger.LogWarning(ex, "Google Geocoding API zahtjev je istekao.");
            throw new GoogleMapsRequestException("Google Geocoding API zahtjev je istekao.", ex);
        }
        catch (HttpRequestException ex) when (ex is not GoogleMapsRequestException)
        {
            logger.LogWarning(ex, "Google Geocoding API zahtjev nije uspio.");
            throw new GoogleMapsRequestException("Google Geocoding API zahtjev nije uspio.", ex);
        }
    }

    private static readonly System.Text.Json.JsonSerializerOptions GeocodeJsonOptions = new()
    {
        PropertyNameCaseInsensitive = true
    };

    private sealed class GeocodeResponse
    {
        public string? Status { get; set; }

        [JsonPropertyName("error_message")]
        public string? ErrorMessage { get; set; }

        public List<GeocodeItem>? Results { get; set; }
    }

    private sealed class GeocodeItem
    {
        [JsonPropertyName("formatted_address")]
        public string? FormattedAddress { get; set; }

        [JsonPropertyName("place_id")]
        public string? PlaceId { get; set; }

        public GeocodeGeometry? Geometry { get; set; }
    }

    private sealed class GeocodeGeometry
    {
        public GeocodeLocation? Location { get; set; }
    }

    private sealed class GeocodeLocation
    {
        public double Lat { get; set; }

        public double Lng { get; set; }
    }
}
