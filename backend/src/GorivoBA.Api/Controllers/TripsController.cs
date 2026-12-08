using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Application.Interfaces.Providers;
using GorivoBA.Domain.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Api.Controllers;

[ApiController]
[Route("api/trips")]
public sealed class TripsController(IAppDbContext db, IRoutingProvider routing) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType(typeof(IReadOnlyList<TripDto>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<TripDto>>> Get([FromQuery] Guid? userId, CancellationToken cancellationToken)
    {
        var query = db.Trips
            .AsNoTracking()
            .Include(t => t.Stages).ThenInclude(s => s.Stops).ThenInclude(s => s.Station)
            .AsQueryable();

        if (userId is not null)
        {
            query = query.Where(t => t.UserId == userId);
        }

        var trips = await query.OrderByDescending(t => t.StartDate).ToListAsync(cancellationToken);
        return Ok(trips.Select(Map).ToList());
    }

    [HttpGet("{id:guid}")]
    [ProducesResponseType(typeof(TripDto), StatusCodes.Status200OK)]
    public async Task<ActionResult<TripDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var trip = await db.Trips
            .AsNoTracking()
            .Include(t => t.Stages).ThenInclude(s => s.Stops).ThenInclude(s => s.Station)
            .FirstOrDefaultAsync(t => t.Id == id, cancellationToken);

        return trip is null ? NotFound() : Ok(Map(trip));
    }

    [HttpPost]
    [ProducesResponseType(typeof(TripDto), StatusCodes.Status200OK)]
    public async Task<ActionResult<TripDto>> Create(CreateTripRequest request, CancellationToken cancellationToken)
    {
        var userId = await db.Users.Select(u => u.Id).FirstOrDefaultAsync(cancellationToken);
        if (userId == Guid.Empty)
        {
            return BadRequest("Nema korisnika za koje bi se kreiralo putovanje (seed).");
        }

        var estimate = await routing.EstimateAsync(
            request.OriginLatitude,
            request.OriginLongitude,
            request.DestinationLatitude,
            request.DestinationLongitude,
            cancellationToken);

        var trip = new Trip
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            Name = request.Name,
            OriginLabel = request.OriginLabel,
            DestinationLabel = request.DestinationLabel,
            OriginLatitude = request.OriginLatitude,
            OriginLongitude = request.OriginLongitude,
            DestinationLatitude = request.DestinationLatitude,
            DestinationLongitude = request.DestinationLongitude,
            StartDate = request.StartDate,
            DayCount = Math.Max(1, request.DayCount)
        };

        var perDayKm = estimate.DistanceKm / trip.DayCount;
        var perDayMin = estimate.DurationMinutes / trip.DayCount;

        for (var day = 1; day <= trip.DayCount; day++)
        {
            trip.Stages.Add(new TripStage
            {
                Id = Guid.NewGuid(),
                DayNumber = day,
                FromLabel = day == 1 ? request.OriginLabel : $"Etapa {day}",
                ToLabel = day == trip.DayCount ? request.DestinationLabel : $"Etapa {day} odredište",
                DistanceKm = Math.Round(perDayKm, 1),
                DurationMinutes = perDayMin
            });
        }

        db.Trips.Add(trip);
        await db.SaveChangesAsync(cancellationToken);

        return Ok(Map(trip));
    }

    [HttpPost("estimate")]
    [ProducesResponseType(typeof(RouteEstimateDto), StatusCodes.Status200OK)]
    public async Task<ActionResult<RouteEstimateDto>> Estimate(
        [FromQuery] double originLatitude,
        [FromQuery] double originLongitude,
        [FromQuery] double destinationLatitude,
        [FromQuery] double destinationLongitude,
        CancellationToken cancellationToken)
    {
        var estimate = await routing.EstimateAsync(
            originLatitude,
            originLongitude,
            destinationLatitude,
            destinationLongitude,
            cancellationToken);

        return Ok(estimate);
    }

    private static TripDto Map(Trip trip) =>
        new(
            trip.Id,
            trip.Name,
            trip.OriginLabel,
            trip.DestinationLabel,
            trip.StartDate,
            trip.DayCount,
            trip.Stages
                .OrderBy(s => s.DayNumber)
                .Select(s => new TripStageDto(
                    s.Id,
                    s.DayNumber,
                    s.FromLabel,
                    s.ToLabel,
                    s.DistanceKm,
                    s.DurationMinutes,
                    s.Stops
                        .OrderBy(x => x.Sequence)
                        .Select(x => new TripStopDto(
                            x.Id,
                            x.StationId,
                            x.Station?.Name,
                            x.Sequence,
                            x.Kind,
                            x.Note))
                        .ToList()))
                .ToList());
}
