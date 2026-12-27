using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Application.Interfaces.Services;
using GorivoBA.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace GorivoBA.Application.Services;

public sealed class StationPriceQuery(IAppDbContext db) : IStationPriceQuery
{
    private static readonly (string Code, string Key)[] PriceCodeOrder =
    [
        ("BMB95", "bmb95"),
        ("BMB98", "bmb98"),
        ("DIZEL", "diesel"),
        ("DIZEL_PLUS", "dieselPlus"),
        ("LPG", "autoplin"),
        ("CNG", "cng"),
    ];

    private static readonly Dictionary<string, string> PriceCodeKeys =
        PriceCodeOrder.ToDictionary(pair => pair.Code, pair => pair.Key, StringComparer.Ordinal);

    public async Task<IReadOnlyList<StationPriceCardDto>> GetCardsAsync(
        StationPriceCardQuery query,
        CancellationToken cancellationToken)
    {
        ValidateCoordinates(query);

        var hasLivePrices = await db.FuelPrices
            .AsNoTracking()
            .AnyAsync(price => price.Source != "seed", cancellationToken);

        var stations = db.Stations
            .AsNoTracking()
            .Include(station => station.Brand)
            .Include(station => station.City)
            .Include(station => station.Prices)
            .ThenInclude(price => price.FuelType)
            .Where(station => station.Prices.Any());

        if (hasLivePrices)
        {
            stations = stations.Where(station =>
                station.Prices.Any(price => price.Source != "seed"));
        }

        if (query.CityId is Guid cityId)
        {
            stations = stations.Where(station => station.CityId == cityId);
        }

        if (query.Latitude is double latitude && query.Longitude is double longitude)
        {
            var located = await stations.ToListAsync(cancellationToken);
            return located
                .Select(station => Map(
                    station,
                    HaversineKm(latitude, longitude, station.Latitude, station.Longitude)))
                .OfType<StationPriceCardDto>()
                .OrderBy(card => card.DistanceKm)
                .ThenBy(card => card.Name)
                .ToArray();
        }

        var rows = await stations
            .OrderBy(station => station.City.Name)
            .ThenBy(station => station.Name)
            .ToListAsync(cancellationToken);

        return rows
            .Select(station => Map(station, null))
            .OfType<StationPriceCardDto>()
            .ToArray();
    }

    private static void ValidateCoordinates(StationPriceCardQuery query)
    {
        if (query.Latitude is null != query.Longitude is null)
        {
            throw new ArgumentException("Latitude and Longitude must both be provided or both be omitted.");
        }

        if (query.Latitude is not double latitude || query.Longitude is not double longitude)
        {
            return;
        }

        if (double.IsNaN(latitude) || latitude is < -90 or > 90)
        {
            throw new ArgumentException("Latitude must be between -90 and 90.");
        }

        if (double.IsNaN(longitude) || longitude is < -180 or > 180)
        {
            throw new ArgumentException("Longitude must be between -180 and 180.");
        }
    }

    private static double HaversineKm(double latitude, double longitude, double stationLatitude, double stationLongitude)
    {
        const double earthRadiusKm = 6371d;
        var lat1 = latitude * Math.PI / 180d;
        var lat2 = stationLatitude * Math.PI / 180d;
        var dLat = (stationLatitude - latitude) * Math.PI / 180d;
        var dLon = (stationLongitude - longitude) * Math.PI / 180d;
        var sinLat = Math.Sin(dLat / 2d);
        var sinLon = Math.Sin(dLon / 2d);
        var a = sinLat * sinLat + Math.Cos(lat1) * Math.Cos(lat2) * sinLon * sinLon;
        var c = 2d * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1d - a));
        return Math.Round(earthRadiusKm * c, 1, MidpointRounding.AwayFromZero);
    }

    private static StationPriceCardDto? Map(Station station, double? distanceKm)
    {
        var livePrices = station.Prices.Where(price => price.Source != "seed").ToList();
        var sourcePrices = livePrices.Count > 0 ? livePrices : station.Prices;

        var latestByCode = new Dictionary<string, FuelPrice>(StringComparer.Ordinal);
        foreach (var price in sourcePrices)
        {
            if (!PriceCodeKeys.ContainsKey(price.FuelType.Code))
            {
                continue;
            }

            if (!latestByCode.TryGetValue(price.FuelType.Code, out var existing)
                || price.ObservedAt > existing.ObservedAt)
            {
                latestByCode[price.FuelType.Code] = price;
            }
        }

        var prices = new Dictionary<string, decimal>(latestByCode.Count);
        foreach (var (code, key) in PriceCodeOrder)
        {
            if (latestByCode.TryGetValue(code, out var price))
            {
                prices[key] = price.Amount;
            }
        }

        if (prices.Count == 0)
        {
            return null;
        }

        return new StationPriceCardDto(
            station.Id,
            station.Name,
            station.Brand.Name,
            station.City.Name,
            distanceKm,
            prices,
            latestByCode.Values.Max(price => price.ObservedAt),
            station.Latitude,
            station.Longitude);
    }
}
