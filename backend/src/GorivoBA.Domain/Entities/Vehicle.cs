namespace GorivoBA.Domain.Entities;

public sealed class Vehicle
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public Guid FuelTypeId { get; set; }
    public string Label { get; set; } = string.Empty;
    public decimal ConsumptionLitersPer100Km { get; set; }
    public decimal TankCapacityLiters { get; set; }

    public AppUser User { get; set; } = null!;
    public FuelType FuelType { get; set; } = null!;
}
