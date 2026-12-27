using GorivoBA.Application.DTOs;

namespace GorivoBA.Application.Interfaces.Services;

public interface IRouteCalculationService
{
    Task<CalculateRouteResponse> ComputeRouteAsync(
        CalculateRouteRequest request,
        CancellationToken cancellationToken = default);
}
