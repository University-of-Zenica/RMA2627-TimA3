using GorivoBA.Application.DTOs;

namespace GorivoBA.Application.Interfaces.Services;

public interface ILocationSearchService
{
    Task<IReadOnlyList<GasStationPlaceDto>> SearchGasStationsAsync(
        GasStationSearchQuery query,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<PlaceAutocompleteDto>> AutocompletePlacesAsync(
        PlaceAutocompleteQuery query,
        CancellationToken cancellationToken = default);

    Task<GeocodeResultDto> GeocodeAsync(
        string address,
        CancellationToken cancellationToken = default);
}
