using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Providers;

namespace GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;

public sealed class GoogleGeocodingProvider(GoogleGeocodingApiClient geocodingApi) : IGeocodingProvider
{
    public Task<GeocodeResultDto> GeocodeAsync(
        string address,
        CancellationToken cancellationToken = default) =>
        geocodingApi.GeocodeAsync(address, cancellationToken);
}
