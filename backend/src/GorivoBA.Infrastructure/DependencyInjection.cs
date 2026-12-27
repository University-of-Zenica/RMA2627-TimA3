using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Application.Interfaces.Providers;
using GorivoBA.Application.Interfaces.Services;
using GorivoBA.Infrastructure.Jobs;
using GorivoBA.Infrastructure.Options;
using GorivoBA.Infrastructure.Persistence;
using GorivoBA.Infrastructure.Providers.Fallback;
using GorivoBA.Infrastructure.Providers.FuelPrices.CijeneGorivaBiH;
using GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;

namespace GorivoBA.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("Default")
            ?? "Host=localhost;Port=5433;Database=gorivoba;Username=gorivoba;Password=gorivoba";

        services.AddDbContext<AppDbContext>(options => options.UseNpgsql(connectionString));
        services.AddScoped<IAppDbContext>(sp => sp.GetRequiredService<AppDbContext>());

        services.Configure<CijeneGorivaOptions>(configuration.GetSection(CijeneGorivaOptions.SectionName));
        services.AddHttpClient<CijeneGorivaApiClient>((sp, client) =>
        {
            var options = sp.GetRequiredService<IOptions<CijeneGorivaOptions>>().Value;
            var baseUrl = string.IsNullOrWhiteSpace(options.BaseUrl)
                ? "https://www.cijenegoriva.ba"
                : options.BaseUrl.TrimEnd('/') + "/";
            client.BaseAddress = new Uri(baseUrl);
            client.Timeout = TimeSpan.FromSeconds(options.TimeoutSeconds <= 0 ? 30 : options.TimeoutSeconds);
            client.DefaultRequestHeaders.Accept.ParseAdd("application/json");
        });

        services.AddScoped<CijeneGorivaProvider>();
        services.AddScoped<SeedFuelPriceProvider>();
        services.AddScoped<ICijeneGorivaSyncService, CijeneGorivaSyncService>();
        services.AddHostedService<CijeneGorivaSyncBackgroundService>();

        var mode = configuration["FuelPriceProvider:Mode"] ?? "Seed";
        if (mode.Equals("CijeneGoriva", StringComparison.OrdinalIgnoreCase))
        {
            services.AddScoped<IFuelPriceProvider, CijeneGorivaProvider>();
        }
        else
        {
            services.AddScoped<IFuelPriceProvider, SeedFuelPriceProvider>();
        }

        services.Configure<GoogleMapsOptions>(configuration.GetSection(GoogleMapsOptions.SectionName));
        services.AddHttpClient<GoogleRoutesApiClient>((sp, client) =>
            ConfigureGoogleClient(sp, client, "https://routes.googleapis.com/"));
        services.AddHttpClient<GooglePlacesApiClient>((sp, client) =>
            ConfigureGoogleClient(sp, client, "https://places.googleapis.com/"));
        services.AddHttpClient<GoogleGeocodingApiClient>((sp, client) =>
            ConfigureGoogleClient(sp, client, "https://maps.googleapis.com/"));

        services.AddScoped<IRoutingProvider, GoogleRoutesProvider>();
        services.AddScoped<IPlacesProvider, GooglePlacesProvider>();
        services.AddScoped<IGeocodingProvider, GoogleGeocodingProvider>();

        return services;
    }

    private static void ConfigureGoogleClient(IServiceProvider sp, HttpClient client, string baseAddress)
    {
        var options = sp.GetRequiredService<IOptions<GoogleMapsOptions>>().Value;
        client.BaseAddress = new Uri(baseAddress);
        client.Timeout = TimeSpan.FromSeconds(options.TimeoutSeconds <= 0 ? 15 : options.TimeoutSeconds);
        client.DefaultRequestHeaders.Accept.ParseAdd("application/json");
    }
}
