using GorivoBA.Application.DTOs;

namespace GorivoBA.Application.Interfaces.Providers;

public interface IPlacesProvider
{
    Task<IReadOnlyList<PlaceSuggestionDto>> SearchAsync(
        string query,
        double? latitude = null,
        double? longitude = null,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<GasStationPlaceDto>> SearchGasStationsAsync(
        GasStationSearchQuery query,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<PlaceAutocompleteDto>> AutocompletePlacesAsync(
        PlaceAutocompleteQuery query,
        CancellationToken cancellationToken = default);
}
