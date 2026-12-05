using GorivoBA.Domain.Enums;

namespace GorivoBA.Domain.Entities;

public sealed class FuelType
{
    public Guid Id { get; set; }
    public string Code { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public FuelCategoryType Category { get; set; }

    public ICollection<FuelPrice> Prices { get; set; } = new List<FuelPrice>();
    public ICollection<PriceHistory> PriceHistory { get; set; } = new List<PriceHistory>();
    public ICollection<Vehicle> Vehicles { get; set; } = new List<Vehicle>();
}
