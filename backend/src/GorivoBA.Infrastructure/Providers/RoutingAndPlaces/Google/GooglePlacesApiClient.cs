using System.Net.Http.Json;
using GorivoBA.Application.DTOs;
using GorivoBA.Application.Exceptions;
using GorivoBA.Infrastructure.Options;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;

public sealed class GooglePlacesApiClient(
    HttpClient httpClient,
    IOptions<GoogleMapsOptions> options,
    ILogger<GooglePlacesApiClient> logger)
{
    public const string PlacesFieldMask = "places.id,places.displayName,places.formattedAddress,places.location";
    private const string AutocompleteFieldMask =
        "suggestions.placePrediction.placeId,suggestions.placePrediction.text,suggestions.placePrediction.structuredFormat";

    public Task<IReadOnlyList<GooglePlace>> SearchNearbyGasStationsAsync(
        double latitude,
        double longitude,
        int radiusMeters,
        CancellationToken cancellationToken)
    {
        var maps = options.Value;
        var payload = new SearchNearbyRequest(
            ["gas_station"],
            20,
            new LocationRestriction(new Circle(new LatLng(latitude, longitude), radiusMeters)),
            "DISTANCE",
            "bs",
            maps.DefaultRegionCode);

        return SearchPlacesAsync("v1/places:searchNearby", payload, cancellationToken);
    }

    public Task<IReadOnlyList<GooglePlace>> SearchTextAsync(
        string textQuery,
        string? includedType,
        bool strictTypeFiltering,
        double? latitude,
        double? longitude,
        int? radiusMeters,
        CancellationToken cancellationToken)
    {
        var maps = options.Value;
        LocationBias? bias = null;
        if (latitude is double lat && longitude is double lng)
        {
            var radius = radiusMeters is > 0 ? radiusMeters.Value : Math.Min(5_000, maps.MaxNearbyRadiusMeters);
            bias = new LocationBias(new Circle(new LatLng(lat, lng), radius));
        }

        var payload = new SearchTextRequest(
            textQuery,
            includedType,
            includedType is null ? null : strictTypeFiltering,
            20,
            bias,
            "bs",
            maps.DefaultRegionCode);

        return SearchPlacesAsync("v1/places:searchText", payload, cancellationToken);
    }

    public async Task<IReadOnlyList<PlaceAutocompleteDto>> AutocompleteAsync(
        PlaceAutocompleteQuery query,
        CancellationToken cancellationToken)
    {
        var maps = options.Value;
        GoogleMapsGuard.EnsureConfigured(maps);

        var region = string.IsNullOrWhiteSpace(query.RegionCode)
            ? maps.DefaultRegionCode
            : query.RegionCode.Trim().ToUpperInvariant();

        var payload = new AutocompleteRequest(
            query.Input.Trim(),
            string.IsNullOrWhiteSpace(query.SessionToken) ? null : query.SessionToken.Trim(),
            "bs",
            region);

        using var request = new HttpRequestMessage(HttpMethod.Post, "v1/places:autocomplete")
        {
            Content = JsonContent.Create(payload, options: GoogleApiJson.Options)
        };
        request.Headers.TryAddWithoutValidation("X-Goog-Api-Key", maps.ApiKey);
        request.Headers.TryAddWithoutValidation("X-Goog-FieldMask", AutocompleteFieldMask);

        var response = await SendAsync<AutocompleteResponse>(request, "Places Autocomplete", cancellationToken);
        if (response.Suggestions is null || response.Suggestions.Count == 0)
        {
            return [];
        }

        return response.Suggestions
            .Select(s => s.PlacePrediction)
            .Where(p => p is not null && !string.IsNullOrWhiteSpace(p.PlaceId))
            .Select(p => new PlaceAutocompleteDto(
                p!.PlaceId!,
                p.Text?.Text ?? p.StructuredFormat?.MainText?.Text ?? string.Empty,
                p.StructuredFormat?.MainText?.Text,
                p.StructuredFormat?.SecondaryText?.Text))
            .ToList();
    }

    private async Task<IReadOnlyList<GooglePlace>> SearchPlacesAsync<T>(
        string path,
        T payload,
        CancellationToken cancellationToken)
    {
        var maps = options.Value;
        GoogleMapsGuard.EnsureConfigured(maps);

        using var request = new HttpRequestMessage(HttpMethod.Post, path)
        {
            Content = JsonContent.Create(payload, options: GoogleApiJson.Options)
        };
        request.Headers.TryAddWithoutValidation("X-Goog-Api-Key", maps.ApiKey);
        request.Headers.TryAddWithoutValidation("X-Goog-FieldMask", PlacesFieldMask);

        var response = await SendAsync<SearchPlacesResponse>(request, "Places API", cancellationToken);
        return response.Places ?? [];
    }

    private async Task<T> SendAsync<T>(HttpRequestMessage request, string apiName, CancellationToken cancellationToken)
    {
        try
        {
            using var response = await httpClient.SendAsync(request, cancellationToken);
            var body = await response.Content.ReadAsStringAsync(cancellationToken);
            if (!response.IsSuccessStatusCode)
            {
                logger.LogWarning("{Api} nije uspio ({StatusCode}): {Body}", apiName, (int)response.StatusCode, body);
                throw new GoogleMapsRequestException($"{apiName} vratio {(int)response.StatusCode}.");
            }

            var payload = System.Text.Json.JsonSerializer.Deserialize<T>(body, GoogleApiJson.Options);
            if (payload is null)
            {
                throw new GoogleMapsRequestException($"{apiName} vratio prazan JSON.");
            }

            return payload;
        }
        catch (TaskCanceledException ex) when (!cancellationToken.IsCancellationRequested)
        {
            logger.LogWarning(ex, "{Api} zahtjev je istekao.", apiName);
            throw new GoogleMapsRequestException($"{apiName} zahtjev je istekao.", ex);
        }
        catch (HttpRequestException ex) when (ex is not GoogleMapsRequestException)
        {
            logger.LogWarning(ex, "{Api} zahtjev nije uspio.", apiName);
            throw new GoogleMapsRequestException($"{apiName} zahtjev nije uspio.", ex);
        }
    }

    public sealed class GooglePlace
    {
        public string? Id { get; set; }

        public LocalizedText? DisplayName { get; set; }

        public string? FormattedAddress { get; set; }

        public LatLng? Location { get; set; }
    }

    public sealed class LocalizedText
    {
        public string? Text { get; set; }
    }

    public sealed class LatLng
    {
        public LatLng()
        {
        }

        public LatLng(double latitude, double longitude)
        {
            Latitude = latitude;
            Longitude = longitude;
        }

        public double Latitude { get; set; }

        public double Longitude { get; set; }
    }

    private sealed record SearchNearbyRequest(
        string[] IncludedTypes,
        int MaxResultCount,
        LocationRestriction LocationRestriction,
        string RankPreference,
        string LanguageCode,
        string RegionCode);

    private sealed record SearchTextRequest(
        string TextQuery,
        string? IncludedType,
        bool? StrictTypeFiltering,
        int PageSize,
        LocationBias? LocationBias,
        string LanguageCode,
        string RegionCode);

    private sealed record AutocompleteRequest(
        string Input,
        string? SessionToken,
        string LanguageCode,
        string RegionCode);

    private sealed record LocationRestriction(Circle Circle);

    private sealed record LocationBias(Circle Circle);

    private sealed record Circle(LatLng Center, double Radius);

    private sealed class SearchPlacesResponse
    {
        public List<GooglePlace>? Places { get; set; }
    }

    private sealed class AutocompleteResponse
    {
        public List<AutocompleteSuggestion>? Suggestions { get; set; }
    }

    private sealed class AutocompleteSuggestion
    {
        public PlacePrediction? PlacePrediction { get; set; }
    }

    private sealed class PlacePrediction
    {
        public string? PlaceId { get; set; }

        public LocalizedText? Text { get; set; }

        public StructuredFormat? StructuredFormat { get; set; }
    }

    private sealed class StructuredFormat
    {
        public LocalizedText? MainText { get; set; }

        public LocalizedText? SecondaryText { get; set; }
    }
}
