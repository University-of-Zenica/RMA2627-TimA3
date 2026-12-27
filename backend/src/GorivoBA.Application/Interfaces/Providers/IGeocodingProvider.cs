using GorivoBA.Application.DTOs;

namespace GorivoBA.Application.Interfaces.Providers;

public interface IGeocodingProvider
{
    Task<GeocodeResultDto> GeocodeAsync(
        string address,
        CancellationToken cancellationToken = default);
}
