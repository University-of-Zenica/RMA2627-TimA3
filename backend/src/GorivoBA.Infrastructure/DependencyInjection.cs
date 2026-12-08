using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Application.Interfaces.Providers;
using GorivoBA.Infrastructure.Persistence;
using GorivoBA.Infrastructure.Providers.Fallback;
using GorivoBA.Infrastructure.Providers.FuelPrices.CijeneGorivaBiH;
using GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace GorivoBA.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("Default")
            ?? "Host=localhost;Port=5433;Database=gorivoba;Username=gorivoba;Password=gorivoba";

        services.AddDbContext<AppDbContext>(options => options.UseNpgsql(connectionString));
        services.AddScoped<IAppDbContext>(sp => sp.GetRequiredService<AppDbContext>());

        services.AddScoped<CijeneGorivaProvider>();
        services.AddScoped<SeedFuelPriceProvider>();

        var mode = configuration["FuelPriceProvider:Mode"] ?? "Seed";
        if (mode.Equals("CijeneGoriva", StringComparison.OrdinalIgnoreCase))
        {
            services.AddScoped<IFuelPriceProvider, CijeneGorivaProvider>();
        }
        else
        {
            services.AddScoped<IFuelPriceProvider, SeedFuelPriceProvider>();
        }

        services.AddScoped<IRoutingProvider, GoogleRoutesProvider>();
        services.AddScoped<IPlacesProvider, GooglePlacesProvider>();

        return services;
    }
}
