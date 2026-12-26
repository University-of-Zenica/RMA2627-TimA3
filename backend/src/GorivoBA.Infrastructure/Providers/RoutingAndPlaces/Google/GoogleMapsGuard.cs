using GorivoBA.Application.Exceptions;
using GorivoBA.Infrastructure.Options;

namespace GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;

internal static class GoogleMapsGuard
{
    public static void EnsureConfigured(GoogleMapsOptions options)
    {
        if (!options.IsConfigured)
        {
            throw new GoogleMapsNotConfiguredException();
        }
    }
}
