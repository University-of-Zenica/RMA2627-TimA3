using GorivoBA.Domain.Enums;

namespace GorivoBA.Domain.Entities;

public sealed class PriceHistory
{
    public Guid Id { get; set; }
    public Guid StationId { get; set; }
    public Guid FuelTypeId { get; set; }
    public decimal Amount { get; set; }
    public CurrencyCode Currency { get; set; } = CurrencyCode.Bam;
    public DateTimeOffset ObservedAt { get; set; }
    public string Source { get; set; } = "seed";

    public Station Station { get; set; } = null!;
    public FuelType FuelType { get; set; } = null!;
}
