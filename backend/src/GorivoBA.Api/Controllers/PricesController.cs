using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Domain.Enums;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Api.Controllers;

[ApiController]
[Route("api/prices")]
public sealed class PricesController(IAppDbContext db) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType(typeof(IReadOnlyList<FuelPriceDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<FuelPriceDto>>> Get(
        [FromQuery] Guid? cityId,
        [FromQuery] Guid? fuelTypeId,
        [FromQuery] FuelCategoryType? category,
        [FromQuery] string sort = "price",
        CancellationToken cancellationToken = default)
    {
        var query = db.FuelPrices
            .AsNoTracking()
            .Include(p => p.Station).ThenInclude(s => s.City)
            .Include(p => p.FuelType)
            .AsQueryable();

        if (cityId is not null)
        {
            query = query.Where(p => p.Station.CityId == cityId);
        }

        if (fuelTypeId is not null)
        {
            query = query.Where(p => p.FuelTypeId == fuelTypeId);
        }

        if (category is not null)
        {
            query = query.Where(p => p.FuelType.Category == category);
        }

        query = sort.Equals("name", StringComparison.OrdinalIgnoreCase)
            ? query.OrderBy(p => p.Station.Name).ThenBy(p => p.Amount)
            : query.OrderBy(p => p.Amount).ThenBy(p => p.Station.Name);

        var items = await query
            .Select(p => new FuelPriceDto(
                p.Id,
                p.StationId,
                p.Station.Name,
                p.Station.CityId,
                p.Station.City.Name,
                p.FuelTypeId,
                p.FuelType.Name,
                p.FuelType.Category,
                p.Amount,
                p.Currency,
                p.ObservedAt,
                p.Source))
            .ToListAsync(cancellationToken);

        return Ok(items);
    }

    [HttpGet("fuel-types")]
    [ProducesResponseType(typeof(IReadOnlyList<FuelTypeDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<FuelTypeDto>>> GetFuelTypes(CancellationToken cancellationToken)
    {
        var items = await db.FuelTypes
            .AsNoTracking()
            .OrderBy(x => x.Name)
            .Select(x => new FuelTypeDto(x.Id, x.Code, x.Name, x.Category))
            .ToListAsync(cancellationToken);

        return Ok(items);
    }
}
