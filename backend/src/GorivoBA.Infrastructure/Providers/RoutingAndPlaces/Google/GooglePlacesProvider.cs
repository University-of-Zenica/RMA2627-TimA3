using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Application.Interfaces.Providers;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace GorivoBA.Infrastructure.Providers.RoutingAndPlaces.Google;

/// <summary>
/// Stub za Google Places API. Dok nema ključa, vraća seed pumpe kao prijedloge mjesta.
/// </summary>
public sealed class GooglePlacesProvider(
    IAppDbContext db,
    IConfiguration configuration,
    ILogger<GooglePlacesProvider> logger) : IPlacesProvider
{
    public async Task<IReadOnlyList<PlaceSuggestionDto>> SearchAsync(
        string query,
        double? latitude = null,
        double? longitude = null,
        CancellationToken cancellationToken = default)
    {
        var apiKey = configuration["Google:PlacesApiKey"];
        if (string.IsNullOrWhiteSpace(apiKey))
        {
            logger.LogInformation("Google Places API ključ nije postavljen (Google:PlacesApiKey). Vraćaju se seed lokacije.");
        }

        var stations = db.Stations.AsNoTracking().Include(s => s.City).AsQueryable();

        if (!string.IsNullOrWhiteSpace(query))
        {
            var term = query.Trim().ToLower();
            stations = stations.Where(s =>
                s.Name.ToLower().Contains(term) ||
                s.City.Name.ToLower().Contains(term) ||
                s.Address.ToLower().Contains(term));
        }

        var items = await stations
            .OrderBy(s => s.Name)
            .Take(20)
            .Select(s => new PlaceSuggestionDto(
                s.Id.ToString(),
                s.Name,
                s.Address + ", " + s.City.Name,
                s.Latitude,
                s.Longitude))
            .ToListAsync(cancellationToken);

        return items;
    }
}
