using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Application.Interfaces.Providers;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Api.Controllers;

[ApiController]
[Route("api/map")]
public sealed class MapController(IAppDbContext db, IPlacesProvider places) : ControllerBase
{
    [HttpGet("stations")]
    [ProducesResponseType(typeof(IReadOnlyList<MapStationDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<MapStationDto>>> GetStations(
        [FromQuery] Guid? cityId,
        [FromQuery] double? latitude,
        [FromQuery] double? longitude,
        [FromQuery] double? radiusKm,
        CancellationToken cancellationToken)
    {
        var query = db.Stations
            .AsNoTracking()
            .Include(s => s.Brand)
            .Include(s => s.City)
            .AsQueryable();

        if (cityId is not null)
        {
            query = query.Where(s => s.CityId == cityId);
        }

        var items = await query
            .Select(s => new MapStationDto(
                s.Id,
                s.Name,
                s.Brand.Name,
                s.CityId,
                s.City.Name,
                s.Latitude,
                s.Longitude,
                s.Address))
            .ToListAsync(cancellationToken);

        if (latitude is not null && longitude is not null && radiusKm is not null)
        {
            items = items
                .Where(s => DistanceKm(latitude.Value, longitude.Value, s.Latitude, s.Longitude) <= radiusKm.Value)
                .ToList();
        }

        return Ok(items);
    }

    [HttpGet("places")]
    [ProducesResponseType(typeof(IReadOnlyList<PlaceSuggestionDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<PlaceSuggestionDto>>> SearchPlaces(
        [FromQuery] string query = "",
        [FromQuery] double? latitude = null,
        [FromQuery] double? longitude = null,
        CancellationToken cancellationToken = default)
    {
        var items = await places.SearchAsync(query, latitude, longitude, cancellationToken);
        return Ok(items);
    }

    [HttpGet("cities")]
    [ProducesResponseType(typeof(IReadOnlyList<object>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetCities(CancellationToken cancellationToken)
    {
        var cities = await db.Cities
            .AsNoTracking()
            .OrderBy(c => c.Name)
            .Select(c => new { c.Id, c.Name, c.Region, c.Latitude, c.Longitude })
            .ToListAsync(cancellationToken);

        return Ok(cities);
    }

    private static double DistanceKm(double lat1, double lon1, double lat2, double lon2)
    {
        const double r = 6371;
        var dLat = (lat2 - lat1) * Math.PI / 180.0;
        var dLon = (lon2 - lon1) * Math.PI / 180.0;
        var a = Math.Sin(dLat / 2) * Math.Sin(dLat / 2)
                + Math.Cos(lat1 * Math.PI / 180.0) * Math.Cos(lat2 * Math.PI / 180.0)
                * Math.Sin(dLon / 2) * Math.Sin(dLon / 2);
        return r * 2 * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1 - a));
    }
}
