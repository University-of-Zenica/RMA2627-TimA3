using GorivoBA.Domain.Enums;

namespace GorivoBA.Application.Interfaces.Providers;

public sealed record FuelPriceSnapshot(
    Guid StationId,
    Guid FuelTypeId,
    decimal Amount,
    CurrencyCode Currency,
    DateTimeOffset ObservedAt,
    string Source);

public interface IFuelPriceProvider
{
    string SourceName { get; }

    Task<IReadOnlyList<FuelPriceSnapshot>> GetLatestAsync(CancellationToken cancellationToken = default);
}
