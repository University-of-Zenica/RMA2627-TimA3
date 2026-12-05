using GorivoBA.Domain.Enums;

namespace GorivoBA.Domain.Entities;

public sealed class Product
{
    public Guid Id { get; set; }
    public Guid CategoryId { get; set; }
    public Guid? StationId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public CurrencyCode Currency { get; set; } = CurrencyCode.Bam;
    public string? ImageUrl { get; set; }

    public ProductCategory Category { get; set; } = null!;
    public Station? Station { get; set; }
}
