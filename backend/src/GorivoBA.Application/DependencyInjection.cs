using GorivoBA.Application.Interfaces.Services;
using GorivoBA.Application.Services;
using Microsoft.Extensions.DependencyInjection;

namespace GorivoBA.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddScoped<IStationPriceQuery, StationPriceQuery>();
        services.AddScoped<IRouteCalculationService, RouteCalculationService>();
        services.AddScoped<ILocationSearchService, LocationSearchService>();
        return services;
    }
}
