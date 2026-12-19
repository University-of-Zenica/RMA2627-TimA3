using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Infrastructure.Persistence;

public sealed class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options), IAppDbContext
{
    public DbSet<City> Cities => Set<City>();
    public DbSet<Brand> Brands => Set<Brand>();
    public DbSet<Station> Stations => Set<Station>();
    public DbSet<FuelType> FuelTypes => Set<FuelType>();
    public DbSet<FuelPrice> FuelPrices => Set<FuelPrice>();
    public DbSet<PriceHistory> PriceHistory => Set<PriceHistory>();
    public DbSet<AppUser> Users => Set<AppUser>();
    public DbSet<Vehicle> Vehicles => Set<Vehicle>();
    public DbSet<FavoriteStation> FavoriteStations => Set<FavoriteStation>();
    public DbSet<Trip> Trips => Set<Trip>();
    public DbSet<TripStage> TripStages => Set<TripStage>();
    public DbSet<TripStop> TripStops => Set<TripStop>();
    public DbSet<ProductCategory> ProductCategories => Set<ProductCategory>();
    public DbSet<Product> Products => Set<Product>();
    public DbSet<Cart> Carts => Set<Cart>();
    public DbSet<CartItem> CartItems => Set<CartItem>();
    public DbSet<Order> Orders => Set<Order>();
    public DbSet<OrderItem> OrderItems => Set<OrderItem>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<City>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.ExternalId).HasMaxLength(80);
            entity.Property(x => x.Name).HasMaxLength(120).IsRequired();
            entity.Property(x => x.Region).HasMaxLength(120).IsRequired();
            entity.HasIndex(x => x.Name);
            entity.HasIndex(x => x.ExternalId).IsUnique().HasFilter("\"ExternalId\" IS NOT NULL");
        });

        modelBuilder.Entity<Brand>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Name).HasMaxLength(120).IsRequired();
        });

        modelBuilder.Entity<Station>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.ExternalId).HasMaxLength(250);
            entity.HasIndex(x => x.ExternalId).IsUnique().HasFilter("\"ExternalId\" IS NOT NULL");
            entity.Property(x => x.Name).HasMaxLength(160).IsRequired();
            entity.Property(x => x.Description).HasMaxLength(2000);
            entity.Property(x => x.Address).HasMaxLength(250).IsRequired();
            entity.Property(x => x.OpeningHours).HasMaxLength(250).IsRequired();
            entity.Property(x => x.Phone).HasMaxLength(40);
            entity.HasIndex(x => new { x.Latitude, x.Longitude });
            entity.HasOne(x => x.Brand).WithMany(x => x.Stations).HasForeignKey(x => x.BrandId);
            entity.HasOne(x => x.City).WithMany(x => x.Stations).HasForeignKey(x => x.CityId);
        });

        modelBuilder.Entity<FuelType>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Code).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Name).HasMaxLength(80).IsRequired();
            entity.HasIndex(x => x.Code).IsUnique();
        });

        modelBuilder.Entity<FuelPrice>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Amount).HasPrecision(10, 3);
            entity.Property(x => x.Source).HasMaxLength(80).IsRequired();
            entity.HasIndex(x => new { x.StationId, x.FuelTypeId }).IsUnique();
            entity.HasIndex(x => new { x.StationId, x.FuelTypeId, x.ObservedAt });
            entity.HasOne(x => x.Station).WithMany(x => x.Prices).HasForeignKey(x => x.StationId);
            entity.HasOne(x => x.FuelType).WithMany(x => x.Prices).HasForeignKey(x => x.FuelTypeId);
        });

        modelBuilder.Entity<PriceHistory>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Amount).HasPrecision(10, 3);
            entity.Property(x => x.Source).HasMaxLength(80).IsRequired();
            entity.HasIndex(x => new { x.StationId, x.FuelTypeId, x.ObservedAt });
            entity.HasOne(x => x.Station).WithMany(x => x.PriceHistory).HasForeignKey(x => x.StationId);
            entity.HasOne(x => x.FuelType).WithMany(x => x.PriceHistory).HasForeignKey(x => x.FuelTypeId);
        });

        modelBuilder.Entity<AppUser>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Email).HasMaxLength(160).IsRequired();
            entity.Property(x => x.DisplayName).HasMaxLength(120).IsRequired();
            entity.Property(x => x.PasswordPlaceholder).HasMaxLength(200);
            entity.HasIndex(x => x.Email).IsUnique();
        });

        modelBuilder.Entity<Vehicle>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Label).HasMaxLength(80).IsRequired();
            entity.Property(x => x.ConsumptionLitersPer100Km).HasPrecision(6, 2);
            entity.Property(x => x.TankCapacityLiters).HasPrecision(6, 2);
            entity.HasOne(x => x.User).WithMany(x => x.Vehicles).HasForeignKey(x => x.UserId);
            entity.HasOne(x => x.FuelType).WithMany(x => x.Vehicles).HasForeignKey(x => x.FuelTypeId);
        });

        modelBuilder.Entity<FavoriteStation>(entity =>
        {
            entity.HasKey(x => new { x.UserId, x.StationId });
            entity.HasOne(x => x.User).WithMany(x => x.FavoriteStations).HasForeignKey(x => x.UserId);
            entity.HasOne(x => x.Station).WithMany(x => x.FavoritedBy).HasForeignKey(x => x.StationId);
        });

        modelBuilder.Entity<Trip>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Name).HasMaxLength(160).IsRequired();
            entity.Property(x => x.OriginLabel).HasMaxLength(160).IsRequired();
            entity.Property(x => x.DestinationLabel).HasMaxLength(160).IsRequired();
            entity.HasOne(x => x.User).WithMany(x => x.Trips).HasForeignKey(x => x.UserId);
        });

        modelBuilder.Entity<TripStage>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.FromLabel).HasMaxLength(160).IsRequired();
            entity.Property(x => x.ToLabel).HasMaxLength(160).IsRequired();
            entity.HasOne(x => x.Trip).WithMany(x => x.Stages).HasForeignKey(x => x.TripId);
        });

        modelBuilder.Entity<TripStop>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Kind).HasMaxLength(40).IsRequired();
            entity.HasOne(x => x.Stage).WithMany(x => x.Stops).HasForeignKey(x => x.TripStageId);
            entity.HasOne(x => x.Station).WithMany(x => x.TripStops).HasForeignKey(x => x.StationId);
        });

        modelBuilder.Entity<ProductCategory>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Name).HasMaxLength(120).IsRequired();
        });

        modelBuilder.Entity<Product>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Name).HasMaxLength(160).IsRequired();
            entity.Property(x => x.Description).HasMaxLength(1000);
            entity.Property(x => x.Price).HasPrecision(10, 2);
            entity.HasOne(x => x.Category).WithMany(x => x.Products).HasForeignKey(x => x.CategoryId);
            entity.HasOne(x => x.Station).WithMany(x => x.Products).HasForeignKey(x => x.StationId);
        });

        modelBuilder.Entity<Cart>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.UserId).IsUnique();
            entity.HasOne(x => x.User).WithOne(x => x.Cart).HasForeignKey<Cart>(x => x.UserId);
        });

        modelBuilder.Entity<CartItem>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.CartId, x.ProductId }).IsUnique();
            entity.HasOne(x => x.Cart).WithMany(x => x.Items).HasForeignKey(x => x.CartId);
            entity.HasOne(x => x.Product).WithMany().HasForeignKey(x => x.ProductId);
        });

        modelBuilder.Entity<Order>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.TotalAmount).HasPrecision(10, 2);
            entity.HasOne(x => x.User).WithMany(x => x.Orders).HasForeignKey(x => x.UserId);
        });

        modelBuilder.Entity<OrderItem>(entity =>
        {
            entity.HasKey(x => x.Id);
            entity.Property(x => x.UnitPrice).HasPrecision(10, 2);
            entity.HasOne(x => x.Order).WithMany(x => x.Items).HasForeignKey(x => x.OrderId);
            entity.HasOne(x => x.Product).WithMany().HasForeignKey(x => x.ProductId);
        });
    }
}
