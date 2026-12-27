using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Providers;
using GorivoBA.Application.Interfaces.Services;

namespace GorivoBA.Application.Services;

public sealed class RouteCalculationService(IRoutingProvider routing) : IRouteCalculationService
{
    public async Task<CalculateRouteResponse> ComputeRouteAsync(
        CalculateRouteRequest request,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(request);
        ValidateWaypoint(request.Origin, "Origin");
        ValidateWaypoint(request.Destination, "Destination");
        ValidateFuel(request.FuelConsumptionLPer100Km, request.FuelPricePerLiter);

        var route = await routing.ComputeRouteAsync(request.Origin, request.Destination, cancellationToken);

        double? liters = null;
        decimal? cost = null;
        if (request.FuelConsumptionLPer100Km is double consumption)
        {
            liters = Math.Round(route.DistanceKm * consumption / 100d, 2, MidpointRounding.AwayFromZero);
            if (request.FuelPricePerLiter is decimal price)
            {
                cost = Math.Round((decimal)liters.Value * price, 2, MidpointRounding.AwayFromZero);
            }
        }

        return new CalculateRouteResponse(
            route.DistanceKm,
            route.DurationMinutes,
            route.EncodedPolyline,
            liters,
            cost);
    }

    private static void ValidateWaypoint(RouteWaypointDto? waypoint, string name)
    {
        if (waypoint is null)
        {
            throw new ArgumentException($"{name} is required.");
        }

        var hasLatitude = waypoint.Latitude is not null;
        var hasLongitude = waypoint.Longitude is not null;
        var hasAddress = !string.IsNullOrWhiteSpace(waypoint.Address);

        if (hasLatitude != hasLongitude)
        {
            throw new ArgumentException($"{name} latitude and longitude must both be provided.");
        }

        if (!hasLatitude && !hasAddress)
        {
            throw new ArgumentException($"{name} must include coordinates or an address.");
        }

        if (waypoint.Latitude is double latitude && (double.IsNaN(latitude) || latitude is < -90 or > 90))
        {
            throw new ArgumentException($"{name} latitude must be between -90 and 90.");
        }

        if (waypoint.Longitude is double longitude && (double.IsNaN(longitude) || longitude is < -180 or > 180))
        {
            throw new ArgumentException($"{name} longitude must be between -180 and 180.");
        }
    }

    private static void ValidateFuel(double? consumption, decimal? price)
    {
        if (consumption is double value && (double.IsNaN(value) || value <= 0))
        {
            throw new ArgumentException("FuelConsumptionLPer100Km must be greater than 0.");
        }

        if (price is decimal amount && amount <= 0)
        {
            throw new ArgumentException("FuelPricePerLiter must be greater than 0.");
        }

        if (price is not null && consumption is null)
        {
            throw new ArgumentException("FuelConsumptionLPer100Km is required when FuelPricePerLiter is provided.");
        }
    }
}
