using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Application.Interfaces.Providers;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace GorivoBA.Infrastructure.Providers.FuelPrices.CijeneGorivaBiH;

/// <summary>
/// Čita cijene koje je CijeneGorivaSyncService upisao iz javnog API-ja cijenegoriva.ba.
/// </summary>
public sealed class CijeneGorivaProvider(
    IAppDbContext db,
    ILogger<CijeneGorivaProvider> logger) : IFuelPriceProvider
{
    public string SourceName => CijeneGorivaSyncService.SourceName;

    public async Task<IReadOnlyList<FuelPriceSnapshot>> GetLatestAsync(CancellationToken cancellationToken = default)
    {
        var snapshots = await db.FuelPrices
            .AsNoTracking()
            .Where(p => p.Source == SourceName)
            .Select(p => new FuelPriceSnapshot(
                p.StationId,
                p.FuelTypeId,
                p.Amount,
                p.Currency,
                p.ObservedAt,
                p.Source))
            .ToListAsync(cancellationToken);

        if (snapshots.Count == 0)
        {
            logger.LogInformation("Nema cijena izvora {Source}. Pokrenite POST /api/prices/sync.", SourceName);
        }

        return snapshots;
    }
}
