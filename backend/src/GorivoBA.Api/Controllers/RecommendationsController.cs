using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Api.Controllers;

[ApiController]
[Route("api/recommendations")]
public sealed class RecommendationsController(IAppDbContext db) : ControllerBase
{
    [HttpPost("fuel-stop")]
    [ProducesResponseType(typeof(RecommendFuelStopDto), StatusCodes.Status200OK)]
    public async Task<ActionResult<RecommendFuelStopDto>> Recommend(
        RecommendFuelStopRequest request,
        CancellationToken cancellationToken)
    {
        Guid? fuelTypeId = request.FuelTypeId;
        decimal consumption = 7.0m;

        if (request.VehicleId is not null)
        {
            var vehicle = await db.Vehicles.AsNoTracking().FirstOrDefaultAsync(v => v.Id == request.VehicleId, cancellationToken);
            if (vehicle is not null)
            {
                fuelTypeId ??= vehicle.FuelTypeId;
                consumption = vehicle.ConsumptionLitersPer100Km;
            }
        }

        if (request.ConsumptionLitersPer100Km is > 0)
        {
            consumption = request.ConsumptionLitersPer100Km.Value;
        }

        var prices = db.FuelPrices
            .AsNoTracking()
            .Include(p => p.Station).ThenInclude(s => s.City)
            .AsQueryable();

        if (fuelTypeId is not null)
        {
            prices = prices.Where(p => p.FuelTypeId == fuelTypeId);
        }

        var candidates = await prices.ToListAsync(cancellationToken);
        if (candidates.Count == 0)
        {
            return NotFound("Nema cijena za preporuku.");
        }

        var liters = request.LitersToRefuel is > 0 ? request.LitersToRefuel.Value : 30m;

        var best = candidates
            .Select(p =>
            {
                var detour = DistanceKm(
                    request.CurrentLatitude,
                    request.CurrentLongitude,
                    p.Station.Latitude,
                    p.Station.Longitude);
                var extraFuel = (decimal)(detour / 100.0) * consumption;
                var cost = (liters + extraFuel) * p.Amount;
                return new { Price = p, Detour = detour, Cost = cost };
            })
            .OrderBy(x => x.Cost)
            .First();

        return Ok(new RecommendFuelStopDto(
            best.Price.StationId,
            best.Price.Station.Name,
            best.Price.Station.City.Name,
            best.Price.Station.Latitude,
            best.Price.Station.Longitude,
            best.Price.Amount,
            best.Price.Currency,
            Math.Round(best.Detour, 1),
            decimal.Round(best.Cost, 2),
            "Stub: najniži ukupni trošak (cijena × količina + detour × potrošnja). Algoritam rute nije finalan."));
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
