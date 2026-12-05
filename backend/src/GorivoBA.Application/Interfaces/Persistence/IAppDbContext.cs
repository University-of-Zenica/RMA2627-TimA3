using GorivoBA.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Application.Interfaces.Persistence;

public interface IAppDbContext
{
    DbSet<City> Cities { get; }
    DbSet<Brand> Brands { get; }
    DbSet<Station> Stations { get; }
    DbSet<FuelType> FuelTypes { get; }
    DbSet<FuelPrice> FuelPrices { get; }
    DbSet<PriceHistory> PriceHistory { get; }
    DbSet<AppUser> Users { get; }
    DbSet<Vehicle> Vehicles { get; }
    DbSet<FavoriteStation> FavoriteStations { get; }
    DbSet<Trip> Trips { get; }
    DbSet<TripStage> TripStages { get; }
    DbSet<TripStop> TripStops { get; }
    DbSet<ProductCategory> ProductCategories { get; }
    DbSet<Product> Products { get; }
    DbSet<Cart> Carts { get; }
    DbSet<CartItem> CartItems { get; }
    DbSet<Order> Orders { get; }
    DbSet<OrderItem> OrderItems { get; }

    Task<int> SaveChangesAsync(CancellationToken cancellationToken = default);
}
