using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Application.Interfaces.Providers;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Infrastructure.Providers.Fallback;

public sealed class SeedFuelPriceProvider(IAppDbContext db) : IFuelPriceProvider
{
    public string SourceName => "seed";

    public async Task<IReadOnlyList<FuelPriceSnapshot>> GetLatestAsync(CancellationToken cancellationToken = default)
    {
        return await db.FuelPrices
            .AsNoTracking()
            .Select(p => new FuelPriceSnapshot(
                p.StationId,
                p.FuelTypeId,
                p.Amount,
                p.Currency,
                p.ObservedAt,
                p.Source))
            .ToListAsync(cancellationToken);
    }
}
