using GorivoBA.Domain.Enums;

namespace GorivoBA.Domain.Entities;

public sealed class OrderItem
{
    public Guid Id { get; set; }
    public Guid OrderId { get; set; }
    public Guid ProductId { get; set; }
    public int Quantity { get; set; }
    public decimal UnitPrice { get; set; }
    public CurrencyCode Currency { get; set; } = CurrencyCode.Bam;

    public Order Order { get; set; } = null!;
    public Product Product { get; set; } = null!;
}
