using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Providers;
using GorivoBA.Application.Interfaces.Services;

namespace GorivoBA.Application.Services;

public sealed class LocationSearchService(
    IPlacesProvider places,
    IGeocodingProvider geocoding) : ILocationSearchService
{
    public Task<IReadOnlyList<GasStationPlaceDto>> SearchGasStationsAsync(
        GasStationSearchQuery query,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(query);
        ValidateGasStationQuery(query);
        return places.SearchGasStationsAsync(query, cancellationToken);
    }

    public Task<IReadOnlyList<PlaceAutocompleteDto>> AutocompletePlacesAsync(
        PlaceAutocompleteQuery query,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(query);
        if (string.IsNullOrWhiteSpace(query.Input))
        {
            throw new ArgumentException("Input is required.");
        }

        if (!string.IsNullOrWhiteSpace(query.RegionCode) && query.RegionCode.Trim().Length != 2)
        {
            throw new ArgumentException("RegionCode must be a 2-letter code.");
        }

        return places.AutocompletePlacesAsync(query, cancellationToken);
    }

    public Task<GeocodeResultDto> GeocodeAsync(
        string address,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(address))
        {
            throw new ArgumentException("Address is required.");
        }

        return geocoding.GeocodeAsync(address.Trim(), cancellationToken);
    }

    private static void ValidateGasStationQuery(GasStationSearchQuery query)
    {
        var hasLatitude = query.Latitude is not null;
        var hasLongitude = query.Longitude is not null;
        var hasQuery = !string.IsNullOrWhiteSpace(query.Query);

        if (hasLatitude != hasLongitude)
        {
            throw new ArgumentException("Latitude and Longitude must both be provided or both be omitted.");
        }

        if (!hasLatitude && !hasQuery)
        {
            throw new ArgumentException("Provide lat and lng, or a text query.");
        }

        if (query.Latitude is double latitude && (double.IsNaN(latitude) || latitude is < -90 or > 90))
        {
            throw new ArgumentException("Latitude must be between -90 and 90.");
        }

        if (query.Longitude is double longitude && (double.IsNaN(longitude) || longitude is < -180 or > 180))
        {
            throw new ArgumentException("Longitude must be between -180 and 180.");
        }

        if (query.RadiusMeters is int radius && radius <= 0)
        {
            throw new ArgumentException("RadiusMeters must be greater than 0.");
        }
    }
}
