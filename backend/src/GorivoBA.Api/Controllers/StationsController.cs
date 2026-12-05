using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Api.Controllers;

[ApiController]
[Route("api/stations")]
public sealed class StationsController(IAppDbContext db) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType(typeof(IReadOnlyList<StationListItemDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<StationListItemDto>>> Get(
        [FromQuery] Guid? cityId,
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
            .OrderBy(s => s.Name)
            .Select(s => new StationListItemDto(
                s.Id,
                s.Name,
                s.Brand.Name,
                s.CityId,
                s.City.Name,
                s.Address,
                s.Latitude,
                s.Longitude,
                s.OpeningHours))
            .ToListAsync(cancellationToken);

        return Ok(items);
    }

    [HttpGet("{id:guid}")]
    [ProducesResponseType(typeof(StationDetailDto), StatusCodes.Status200OK)]
    public async Task<ActionResult<StationDetailDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var station = await db.Stations
            .AsNoTracking()
            .Include(s => s.Brand)
            .Include(s => s.City)
            .Include(s => s.Prices).ThenInclude(p => p.FuelType)
            .FirstOrDefaultAsync(s => s.Id == id, cancellationToken);

        if (station is null)
        {
            return NotFound();
        }

        var prices = station.Prices
            .OrderBy(p => p.Amount)
            .Select(p => new FuelPriceDto(
                p.Id,
                p.StationId,
                station.Name,
                station.CityId,
                station.City.Name,
                p.FuelTypeId,
                p.FuelType.Name,
                p.FuelType.Category,
                p.Amount,
                p.Currency,
                p.ObservedAt,
                p.Source))
            .ToList();

        return Ok(new StationDetailDto(
            station.Id,
            station.Name,
            station.Brand.Name,
            station.Description,
            station.CityId,
            station.City.Name,
            station.Address,
            station.Latitude,
            station.Longitude,
            station.OpeningHours,
            station.Phone,
            prices));
    }
}
