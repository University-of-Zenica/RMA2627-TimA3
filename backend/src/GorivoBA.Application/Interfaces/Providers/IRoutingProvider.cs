using GorivoBA.Application.DTOs;

namespace GorivoBA.Application.Interfaces.Providers;

public interface IRoutingProvider
{
    Task<RouteEstimateDto> EstimateAsync(
        double originLatitude,
        double originLongitude,
        double destinationLatitude,
        double destinationLongitude,
        CancellationToken cancellationToken = default);

    Task<ComputedRouteDto> ComputeRouteAsync(
        RouteWaypointDto origin,
        RouteWaypointDto destination,
        CancellationToken cancellationToken = default);
}
