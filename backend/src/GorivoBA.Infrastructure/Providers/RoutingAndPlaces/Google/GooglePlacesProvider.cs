using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Application.Interfaces.Providers;
using GorivoBA.Infrastructure.Options;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;

public sealed class GooglePlacesProvider(
    GooglePlacesApiClient placesApi,
    IAppDbContext db,
    IOptions<GoogleMapsOptions> options,
    ILogger<GooglePlacesProvider> logger) : IPlacesProvider
{
    public async Task<IReadOnlyList<PlaceSuggestionDto>> SearchAsync(
        string query,
        double? latitude = null,
        double? longitude = null,
        CancellationToken cancellationToken = default)
    {
        if (!options.Value.IsConfigured)
        {
            logger.LogInformation("Google Maps API ključ nije postavljen. Vraćaju se seed lokacije za /api/map/places.");
            return await SearchSeedAsync(query, cancellationToken);
        }

        var textQuery = string.IsNullOrWhiteSpace(query) ? "gas station" : query.Trim();
        var places = await placesApi.SearchTextAsync(
            textQuery,
            includedType: null,
            strictTypeFiltering: false,
            latitude,
            longitude,
            radiusMeters: null,
            cancellationToken);

        return places
            .Where(HasCoordinates)
            .Select(p => new PlaceSuggestionDto(
                p.Id ?? string.Empty,
                p.DisplayName?.Text ?? string.Empty,
                p.FormattedAddress ?? string.Empty,
                p.Location!.Latitude,
                p.Location.Longitude))
            .ToList();
    }

    public async Task<IReadOnlyList<GasStationPlaceDto>> SearchGasStationsAsync(
        GasStationSearchQuery query,
        CancellationToken cancellationToken = default)
    {
        var maps = options.Value;
        GoogleMapsGuard.EnsureConfigured(maps);

        var maxRadius = maps.MaxNearbyRadiusMeters <= 0 ? 50_000 : maps.MaxNearbyRadiusMeters;
        var radius = query.RadiusMeters is int requested
            ? Math.Min(requested, maxRadius)
            : Math.Min(10_000, maxRadius);

        if (query.RadiusMeters is int tooLarge && tooLarge > maxRadius)
        {
            throw new ArgumentException($"RadiusMeters must be between 1 and {maxRadius}.");
        }

        IReadOnlyList<GooglePlacesApiClient.GooglePlace> places;
        if (!string.IsNullOrWhiteSpace(query.Query))
        {
            places = await placesApi.SearchTextAsync(
                query.Query.Trim(),
                "gas_station",
                strictTypeFiltering: true,
                query.Latitude,
                query.Longitude,
                radius,
                cancellationToken);
        }
        else
        {
            places = await placesApi.SearchNearbyGasStationsAsync(
                query.Latitude!.Value,
                query.Longitude!.Value,
                radius,
                cancellationToken);
        }

        return places
            .Where(HasCoordinates)
            .Where(p => !IsElectricChargerOnly(p.DisplayName?.Text))
            .Select(p =>
            {
                double? distanceKm = null;
                if (query.Latitude is double lat && query.Longitude is double lng)
                {
                    distanceKm = HaversineKm(lat, lng, p.Location!.Latitude, p.Location.Longitude);
                }

                return new GasStationPlaceDto(
                    p.Id ?? string.Empty,
                    p.DisplayName?.Text ?? string.Empty,
                    p.FormattedAddress ?? string.Empty,
                    p.Location!.Latitude,
                    p.Location.Longitude,
                    distanceKm);
            })
            .OrderBy(p => p.DistanceKm ?? double.MaxValue)
            .ThenBy(p => p.Name)
            .ToList();
    }

    public Task<IReadOnlyList<PlaceAutocompleteDto>> AutocompletePlacesAsync(
        PlaceAutocompleteQuery query,
        CancellationToken cancellationToken = default) =>
        placesApi.AutocompleteAsync(query, cancellationToken);

    private async Task<IReadOnlyList<PlaceSuggestionDto>> SearchSeedAsync(
        string query,
        CancellationToken cancellationToken)
    {
        var stations = db.Stations.AsNoTracking().Include(s => s.City).AsQueryable();

        if (!string.IsNullOrWhiteSpace(query))
        {
            var term = query.Trim().ToLower();
            stations = stations.Where(s =>
                s.Name.ToLower().Contains(term) ||
                s.City.Name.ToLower().Contains(term) ||
                s.Address.ToLower().Contains(term));
        }

        return await stations
            .OrderBy(s => s.Name)
            .Take(20)
            .Select(s => new PlaceSuggestionDto(
                s.Id.ToString(),
                s.Name,
                s.Address + ", " + s.City.Name,
                s.Latitude,
                s.Longitude))
            .ToListAsync(cancellationToken);
    }

    private static bool HasCoordinates(GooglePlacesApiClient.GooglePlace place) =>
        place.Location is not null;

    private static bool IsElectricChargerOnly(string? name)
    {
        if (string.IsNullOrWhiteSpace(name))
        {
            return false;
        }

        var value = name.Trim().ToLowerInvariant();
        return value.Contains("electric vehicle charger")
            || value.Contains("ev charger")
            || value.Contains("punjač za električna")
            || value.Contains("punjac za elektricna");
    }

    private static double HaversineKm(double latitude, double longitude, double stationLatitude, double stationLongitude)
    {
        const double earthRadiusKm = 6371d;
        var lat1 = latitude * Math.PI / 180d;
        var lat2 = stationLatitude * Math.PI / 180d;
        var dLat = (stationLatitude - latitude) * Math.PI / 180d;
        var dLon = (stationLongitude - longitude) * Math.PI / 180d;
        var sinLat = Math.Sin(dLat / 2d);
        var sinLon = Math.Sin(dLon / 2d);
        var a = sinLat * sinLat + Math.Cos(lat1) * Math.Cos(lat2) * sinLon * sinLon;
        var c = 2d * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1d - a));
        return Math.Round(earthRadiusKm * c, 1, MidpointRounding.AwayFromZero);
    }
}
