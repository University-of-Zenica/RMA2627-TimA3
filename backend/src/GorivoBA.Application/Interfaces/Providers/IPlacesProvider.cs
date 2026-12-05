using GorivoBA.Application.DTOs;

namespace GorivoBA.Application.Interfaces.Providers;

public interface IPlacesProvider
{
    Task<IReadOnlyList<PlaceSuggestionDto>> SearchAsync(
        string query,
        double? latitude = null,
        double? longitude = null,
        CancellationToken cancellationToken = default);
}
