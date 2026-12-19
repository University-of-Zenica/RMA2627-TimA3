namespace GorivoBA.Domain.Entities;

public sealed class Station
{
    public Guid Id { get; set; }
    public string? ExternalId { get; set; }
    public Guid BrandId { get; set; }
    public Guid CityId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public string Address { get; set; } = string.Empty;
    public double Latitude { get; set; }
    public double Longitude { get; set; }
    public string OpeningHours { get; set; } = string.Empty;
    public string? Phone { get; set; }

    public Brand Brand { get; set; } = null!;
    public City City { get; set; } = null!;
    public ICollection<FuelPrice> Prices { get; set; } = new List<FuelPrice>();
    public ICollection<PriceHistory> PriceHistory { get; set; } = new List<PriceHistory>();
    public ICollection<FavoriteStation> FavoritedBy { get; set; } = new List<FavoriteStation>();
    public ICollection<Product> Products { get; set; } = new List<Product>();
    public ICollection<TripStop> TripStops { get; set; } = new List<TripStop>();
}
