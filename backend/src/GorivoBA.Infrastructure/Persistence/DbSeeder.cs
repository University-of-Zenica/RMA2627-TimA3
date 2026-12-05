using GorivoBA.Domain.Entities;
using GorivoBA.Domain.Enums;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Infrastructure.Persistence;

public static class DbSeeder
{
    public static readonly Guid SarajevoId = Guid.Parse("11111111-1111-1111-1111-111111111111");
    public static readonly Guid ZenicaId = Guid.Parse("11111111-1111-1111-1111-111111111112");
    public static readonly Guid MostarId = Guid.Parse("11111111-1111-1111-1111-111111111113");
    public static readonly Guid BanjaLukaId = Guid.Parse("11111111-1111-1111-1111-111111111114");
    public static readonly Guid TuzlaId = Guid.Parse("11111111-1111-1111-1111-111111111115");

    public static readonly Guid Bmb95Id = Guid.Parse("22222222-2222-2222-2222-222222222221");
    public static readonly Guid Bmb100Id = Guid.Parse("22222222-2222-2222-2222-222222222222");
    public static readonly Guid DizelId = Guid.Parse("22222222-2222-2222-2222-222222222223");
    public static readonly Guid LpgId = Guid.Parse("22222222-2222-2222-2222-222222222224");

    public static readonly Guid DemoUserId = Guid.Parse("33333333-3333-3333-3333-333333333333");
    public static readonly Guid DemoVehicleId = Guid.Parse("44444444-4444-4444-4444-444444444444");

    public static async Task SeedAsync(AppDbContext db, CancellationToken cancellationToken = default)
    {
        if (await db.Cities.AnyAsync(cancellationToken))
        {
            return;
        }

        var observedAt = new DateTimeOffset(2026, 12, 5, 7, 0, 0, TimeSpan.Zero);

        var energopetrol = new Brand { Id = Guid.Parse("55555555-5555-5555-5555-555555555551"), Name = "Energopetrol" };
        var hifa = new Brand { Id = Guid.Parse("55555555-5555-5555-5555-555555555552"), Name = "Hifa Petrol" };
        var petrol = new Brand { Id = Guid.Parse("55555555-5555-5555-5555-555555555553"), Name = "Petrol" };

        var cities = new[]
        {
            new City { Id = SarajevoId, Name = "Sarajevo", Region = "FBiH", Latitude = 43.8563, Longitude = 18.4131 },
            new City { Id = ZenicaId, Name = "Zenica", Region = "FBiH", Latitude = 44.2034, Longitude = 17.9078 },
            new City { Id = MostarId, Name = "Mostar", Region = "FBiH", Latitude = 43.3438, Longitude = 17.8078 },
            new City { Id = BanjaLukaId, Name = "Banja Luka", Region = "RS", Latitude = 44.7722, Longitude = 17.1910 },
            new City { Id = TuzlaId, Name = "Tuzla", Region = "FBiH", Latitude = 44.5384, Longitude = 18.6671 }
        };

        var fuelTypes = new[]
        {
            new FuelType { Id = Bmb95Id, Code = "BMB95", Name = "BMB 95", Category = FuelCategoryType.Petrol },
            new FuelType { Id = Bmb100Id, Code = "BMB100", Name = "BMB 100", Category = FuelCategoryType.Petrol },
            new FuelType { Id = DizelId, Code = "DIZEL", Name = "Dizel", Category = FuelCategoryType.Diesel },
            new FuelType { Id = LpgId, Code = "LPG", Name = "LPG", Category = FuelCategoryType.Lpg }
        };

        var sa1 = Station("aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa1", energopetrol.Id, SarajevoId, "Energopetrol Sarajevo Centar", "Pumpa uz glavni pravac kroz centar.", "Zmaja od Bosne 8", 43.8560, 18.3990, "Pon-Ned 00:00-24:00", "033/111-111");
        var sa2 = Station("aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa2", hifa.Id, SarajevoId, "Hifa Ilidža", "Širi parking i shop.", "Bosanska 12, Ilidža", 43.8300, 18.3100, "Pon-Ned 06:00-23:00", "033/222-222");
        var ze1 = Station("aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa3", energopetrol.Id, ZenicaId, "Energopetrol Zenica", "Blizu izlaza sa M17.", "Sarajevska 90", 44.2010, 17.9085, "Pon-Ned 05:00-23:00", "032/333-333");
        var mo1 = Station("aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa4", petrol.Id, MostarId, "Petrol Mostar", "Uz koridor prema Jadranu.", "Kralja Tvrtka 4", 43.3430, 17.8085, "Pon-Ned 06:00-22:00", "036/444-444");
        var bl1 = Station("aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa5", hifa.Id, BanjaLukaId, "Hifa Banja Luka", "Veća pumpa sa restoranom.", "Kralja Petra I 15", 44.7750, 17.1870, "Pon-Ned 00:00-24:00", "051/555-555");
        var tz1 = Station("aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaa6", petrol.Id, TuzlaId, "Petrol Tuzla", "Izlaz prema Živinicama.", "Slavka Mičića 2", 44.5370, 18.6700, "Pon-Ned 06:00-22:00", "035/666-666");

        var stations = new[] { sa1, sa2, ze1, mo1, bl1, tz1 };

        var prices = new List<FuelPrice>
        {
            Price(sa1.Id, Bmb95Id, 2.31m, observedAt),
            Price(sa1.Id, DizelId, 2.18m, observedAt),
            Price(sa2.Id, Bmb95Id, 2.28m, observedAt),
            Price(sa2.Id, Bmb100Id, 2.52m, observedAt),
            Price(sa2.Id, DizelId, 2.16m, observedAt),
            Price(ze1.Id, Bmb95Id, 2.29m, observedAt),
            Price(ze1.Id, DizelId, 2.15m, observedAt),
            Price(ze1.Id, LpgId, 1.19m, observedAt),
            Price(mo1.Id, Bmb95Id, 2.34m, observedAt),
            Price(mo1.Id, DizelId, 2.21m, observedAt),
            Price(bl1.Id, Bmb95Id, 2.27m, observedAt),
            Price(bl1.Id, DizelId, 2.14m, observedAt),
            Price(tz1.Id, Bmb95Id, 2.30m, observedAt),
            Price(tz1.Id, DizelId, 2.17m, observedAt)
        };

        var history = prices.Select(p => new PriceHistory
        {
            Id = Guid.NewGuid(),
            StationId = p.StationId,
            FuelTypeId = p.FuelTypeId,
            Amount = p.Amount + 0.02m,
            Currency = p.Currency,
            ObservedAt = observedAt.AddDays(-7),
            Source = "seed"
        }).ToList();

        var user = new AppUser
        {
            Id = DemoUserId,
            Email = "demo@gorivoba.ba",
            DisplayName = "Demo vozač",
            Role = UserRole.Driver,
            PasswordPlaceholder = "demo"
        };

        var vehicle = new Vehicle
        {
            Id = DemoVehicleId,
            UserId = DemoUserId,
            FuelTypeId = Bmb95Id,
            Label = "Golf 7",
            ConsumptionLitersPer100Km = 6.4m,
            TankCapacityLiters = 50m
        };

        var favorite = new FavoriteStation { UserId = DemoUserId, StationId = ze1.Id };

        var trip = new Trip
        {
            Id = Guid.Parse("66666666-6666-6666-6666-666666666666"),
            UserId = DemoUserId,
            Name = "Zenica – Mostar (vikend)",
            OriginLabel = "Zenica",
            DestinationLabel = "Mostar",
            OriginLatitude = 44.2034,
            OriginLongitude = 17.9078,
            DestinationLatitude = 43.3438,
            DestinationLongitude = 17.8078,
            StartDate = new DateOnly(2026, 12, 12),
            DayCount = 2
        };

        var stage1 = new TripStage
        {
            Id = Guid.Parse("77777777-7777-7777-7777-777777777771"),
            TripId = trip.Id,
            DayNumber = 1,
            FromLabel = "Zenica",
            ToLabel = "Jablanica",
            DistanceKm = 78,
            DurationMinutes = 85
        };

        var stage2 = new TripStage
        {
            Id = Guid.Parse("77777777-7777-7777-7777-777777777772"),
            TripId = trip.Id,
            DayNumber = 2,
            FromLabel = "Jablanica",
            ToLabel = "Mostar",
            DistanceKm = 52,
            DurationMinutes = 55
        };

        var stop = new TripStop
        {
            Id = Guid.Parse("88888888-8888-8888-8888-888888888881"),
            TripStageId = stage1.Id,
            StationId = ze1.Id,
            Sequence = 1,
            Kind = "Fuel",
            Note = "Točenje prije izlaska na M17"
        };

        var shop = new ProductCategory { Id = Guid.Parse("99999999-9999-9999-9999-999999999991"), Name = "Shop" };
        var auto = new ProductCategory { Id = Guid.Parse("99999999-9999-9999-9999-999999999992"), Name = "Auto oprema" };

        var oil = new Product
        {
            Id = Guid.Parse("aaaa1111-aaaa-aaaa-aaaa-aaaaaaaaaa01"),
            CategoryId = auto.Id,
            StationId = ze1.Id,
            Name = "Motorno ulje 5W-30 1L",
            Description = "Sintetičko ulje za benzinske motore.",
            Price = 18.90m
        };

        var water = new Product
        {
            Id = Guid.Parse("aaaa1111-aaaa-aaaa-aaaa-aaaaaaaaaa02"),
            CategoryId = shop.Id,
            Name = "Voda 0.5L",
            Description = "Negazirana voda.",
            Price = 1.50m
        };

        var washer = new Product
        {
            Id = Guid.Parse("aaaa1111-aaaa-aaaa-aaaa-aaaaaaaaaa03"),
            CategoryId = auto.Id,
            StationId = sa1.Id,
            Name = "Teka za stakla 4L",
            Description = "Zimska teka do -20°C.",
            Price = 7.90m
        };

        var cart = new Cart { Id = Guid.Parse("bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb"), UserId = DemoUserId };
        var cartItem = new CartItem
        {
            Id = Guid.Parse("cccccccc-cccc-cccc-cccc-cccccccccccc"),
            CartId = cart.Id,
            ProductId = water.Id,
            Quantity = 2
        };

        db.Brands.AddRange(energopetrol, hifa, petrol);
        db.Cities.AddRange(cities);
        db.FuelTypes.AddRange(fuelTypes);
        db.Stations.AddRange(stations);
        db.FuelPrices.AddRange(prices);
        db.PriceHistory.AddRange(history);
        db.Users.Add(user);
        db.Vehicles.Add(vehicle);
        db.FavoriteStations.Add(favorite);
        db.Trips.Add(trip);
        db.TripStages.AddRange(stage1, stage2);
        db.TripStops.Add(stop);
        db.ProductCategories.AddRange(shop, auto);
        db.Products.AddRange(oil, water, washer);
        db.Carts.Add(cart);
        db.CartItems.Add(cartItem);

        await db.SaveChangesAsync(cancellationToken);
    }

    private static Station Station(
        string id,
        Guid brandId,
        Guid cityId,
        string name,
        string description,
        string address,
        double lat,
        double lng,
        string hours,
        string phone) =>
        new()
        {
            Id = Guid.Parse(id),
            BrandId = brandId,
            CityId = cityId,
            Name = name,
            Description = description,
            Address = address,
            Latitude = lat,
            Longitude = lng,
            OpeningHours = hours,
            Phone = phone
        };

    private static FuelPrice Price(Guid stationId, Guid fuelTypeId, decimal amount, DateTimeOffset observedAt) =>
        new()
        {
            Id = Guid.NewGuid(),
            StationId = stationId,
            FuelTypeId = fuelTypeId,
            Amount = amount,
            Currency = CurrencyCode.Bam,
            ObservedAt = observedAt,
            Source = "seed"
        };
}
