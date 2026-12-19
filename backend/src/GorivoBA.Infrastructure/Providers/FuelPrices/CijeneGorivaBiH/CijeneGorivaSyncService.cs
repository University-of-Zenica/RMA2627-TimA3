using GorivoBA.Application.DTOs;
using GorivoBA.Application.Interfaces.Persistence;
using GorivoBA.Application.Interfaces.Services;
using GorivoBA.Domain.Entities;
using GorivoBA.Domain.Enums;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace GorivoBA.Infrastructure.Providers.FuelPrices.CijeneGorivaBiH;

public sealed class CijeneGorivaSyncService(
    CijeneGorivaApiClient apiClient,
    IAppDbContext db,
    ILogger<CijeneGorivaSyncService> logger) : ICijeneGorivaSyncService
{
    public const string SourceName = "cijenegoriva.ba";

    private const string CoverageNote =
        "Javni API pokriva Federaciju BiH. Republika Srpska nije uključena. " +
        "REST odgovori daju gradove i najjeftiniju pumpu po gorivu (stationName + url), bez adrese i koordinata. " +
        "DIZEL_PLUS i CNG nisu u API-ju (fuelType: Diesel, Super 95, Super 98, LPG).";

    public async Task<CijeneGorivaSyncResultDto> SyncAsync(CancellationToken cancellationToken = default)
    {
        var errors = new List<string>();
        var citiesProcessed = 0;
        var citiesAdded = 0;
        var citiesUpdated = 0;
        var brandsProcessed = 0;
        var brandsAdded = 0;
        var brandsUpdated = 0;
        var stationsProcessed = 0;
        var stationsAdded = 0;
        var stationsUpdated = 0;
        var pricesProcessed = 0;
        var pricesAdded = 0;
        var pricesUpdated = 0;
        DateTimeOffset? dataUpdatedAt = null;

        try
        {
            var status = await apiClient.GetStatusAsync(cancellationToken);
            if (!string.Equals(status.Status, "ok", StringComparison.OrdinalIgnoreCase))
            {
                errors.Add($"Status API-ja nije ok: {status.Status ?? "(prazno)"}.");
            }

            dataUpdatedAt = status.DataUpdatedAt;

            var national = await apiClient.GetNationalPricesAsync(cancellationToken);
            dataUpdatedAt ??= national.DataUpdatedAt;

            var cityIndex = await apiClient.GetCitiesAsync(cancellationToken);
            dataUpdatedAt ??= cityIndex.DataUpdatedAt;
            var observedAt = dataUpdatedAt ?? DateTimeOffset.UtcNow;

            var fuelTypes = await EnsureFuelTypesAsync(cancellationToken);
            var cities = await db.Cities.ToListAsync(cancellationToken);
            var brands = await db.Brands.ToListAsync(cancellationToken);
            var stations = await db.Stations.ToListAsync(cancellationToken);
            var prices = await db.FuelPrices.ToListAsync(cancellationToken);
            var seenBrands = new HashSet<Guid>();
            var seenStations = new HashSet<Guid>();

            foreach (var cityItem in cityIndex.Cities)
            {
                cancellationToken.ThrowIfCancellationRequested();

                if (string.IsNullOrWhiteSpace(cityItem.Slug) || string.IsNullOrWhiteSpace(cityItem.Name))
                {
                    errors.Add("Preskočen grad bez slug ili name polja.");
                    continue;
                }

                citiesProcessed++;
                var city = UpsertCity(cities, cityItem, ref citiesAdded, ref citiesUpdated);

                CijeneGorivaCityDetailDto detail;
                try
                {
                    detail = await apiClient.GetCityAsync(cityItem.Slug, cancellationToken);
                }
                catch (Exception ex) when (ex is not OperationCanceledException)
                {
                    errors.Add($"Grad {cityItem.Slug}: {ex.Message}");
                    continue;
                }

                dataUpdatedAt ??= detail.DataUpdatedAt;
                observedAt = detail.DataUpdatedAt ?? observedAt;

                foreach (var fuel in detail.Fuels)
                {
                    if (fuel.Cheapest is null)
                    {
                        continue;
                    }

                    if (!CijeneGorivaFuelMapper.TryMap(fuel.FuelType, out var code))
                    {
                        errors.Add($"Grad {cityItem.Slug}: nepoznat fuelType '{fuel.FuelType}'.");
                        continue;
                    }

                    if (!fuelTypes.TryGetValue(code, out var fuelType))
                    {
                        errors.Add($"Nedostaje FuelType.Code '{code}'.");
                        continue;
                    }

                    var stationName = Truncate(fuel.Cheapest.StationName, 160);
                    if (string.IsNullOrWhiteSpace(stationName))
                    {
                        errors.Add($"Grad {cityItem.Slug}: cheapest.stationName je prazan za {fuel.FuelType}.");
                        continue;
                    }

                    var stationUrl = fuel.Cheapest.Url?.Trim();
                    var externalId = BuildStationExternalId(stationUrl, cityItem.Slug, stationName);

                    var brand = UpsertBrand(brands, stationName, ref brandsAdded, ref brandsUpdated);
                    if (seenBrands.Add(brand.Id))
                    {
                        brandsProcessed++;
                    }

                    var station = UpsertStation(
                        stations,
                        city,
                        brand,
                        stationName,
                        externalId,
                        stationUrl,
                        ref stationsAdded,
                        ref stationsUpdated);
                    if (seenStations.Add(station.Id))
                    {
                        stationsProcessed++;
                    }

                    pricesProcessed++;
                    UpsertPrice(
                        prices,
                        station,
                        fuelType,
                        fuel.Cheapest.Price,
                        observedAt,
                        ref pricesAdded,
                        ref pricesUpdated);
                }
            }

            await db.SaveChangesAsync(cancellationToken);

            logger.LogInformation(
                "CijeneGoriva sync završen. Gradovi {Cities}, pumpe {Stations}, cijene {Prices}, greške {Errors}.",
                citiesProcessed,
                stationsProcessed,
                pricesProcessed,
                errors.Count);

            return new CijeneGorivaSyncResultDto(
                errors.Count == 0,
                dataUpdatedAt,
                citiesProcessed,
                citiesAdded,
                citiesUpdated,
                brandsProcessed,
                brandsAdded,
                brandsUpdated,
                stationsProcessed,
                stationsAdded,
                stationsUpdated,
                pricesProcessed,
                pricesAdded,
                pricesUpdated,
                errors,
                CoverageNote);
        }
        catch (OperationCanceledException)
        {
            throw;
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "CijeneGoriva sinhronizacija nije uspjela.");
            errors.Add(ex.Message);
            return new CijeneGorivaSyncResultDto(
                false,
                dataUpdatedAt,
                citiesProcessed,
                citiesAdded,
                citiesUpdated,
                brandsProcessed,
                brandsAdded,
                brandsUpdated,
                stationsProcessed,
                stationsAdded,
                stationsUpdated,
                pricesProcessed,
                pricesAdded,
                pricesUpdated,
                errors,
                CoverageNote);
        }
    }

    private async Task<Dictionary<string, FuelType>> EnsureFuelTypesAsync(CancellationToken cancellationToken)
    {
        var existing = await db.FuelTypes.ToListAsync(cancellationToken);
        var byCode = existing.ToDictionary(x => x.Code, StringComparer.Ordinal);

        foreach (var code in CijeneGorivaFuelMapper.FuelTypeToCode.Values.Distinct(StringComparer.Ordinal))
        {
            if (byCode.ContainsKey(code))
            {
                continue;
            }

            var (name, category) = CijeneGorivaFuelMapper.Describe(code);
            var created = new FuelType
            {
                Id = Guid.NewGuid(),
                Code = code,
                Name = name,
                Category = category
            };
            db.FuelTypes.Add(created);
            byCode[code] = created;
        }

        return byCode;
    }

    private City UpsertCity(
        List<City> cities,
        CijeneGorivaCityIndexItemDto item,
        ref int added,
        ref int updated)
    {
        var slug = item.Slug!.Trim();
        var name = Truncate(item.Name, 120)!;
        var existing = cities.FirstOrDefault(c =>
            string.Equals(c.ExternalId, slug, StringComparison.OrdinalIgnoreCase));
        existing ??= cities.FirstOrDefault(c =>
            c.ExternalId is null && string.Equals(c.Name, name, StringComparison.OrdinalIgnoreCase));

        if (existing is null)
        {
            existing = new City
            {
                Id = Guid.NewGuid(),
                ExternalId = slug,
                Name = name,
                Region = "FBiH",
                Latitude = 0,
                Longitude = 0
            };
            db.Cities.Add(existing);
            cities.Add(existing);
            added++;
            return existing;
        }

        var changed = existing.ExternalId != slug
            || existing.Name != name
            || existing.Region != "FBiH";
        existing.ExternalId = slug;
        existing.Name = name;
        existing.Region = "FBiH";
        if (changed)
        {
            updated++;
        }

        return existing;
    }

    private Brand UpsertBrand(List<Brand> brands, string name, ref int added, ref int updated)
    {
        var brandName = Truncate(name, 120)!;
        var existing = brands.FirstOrDefault(b =>
            string.Equals(b.Name, brandName, StringComparison.OrdinalIgnoreCase));
        if (existing is null)
        {
            existing = new Brand { Id = Guid.NewGuid(), Name = brandName };
            db.Brands.Add(existing);
            brands.Add(existing);
            added++;
            return existing;
        }

        if (!string.Equals(existing.Name, brandName, StringComparison.Ordinal))
        {
            existing.Name = brandName;
            updated++;
        }

        return existing;
    }

    private Station UpsertStation(
        List<Station> stations,
        City city,
        Brand brand,
        string stationName,
        string externalId,
        string? stationUrl,
        ref int added,
        ref int updated)
    {
        var existing = stations.FirstOrDefault(s =>
            string.Equals(s.ExternalId, externalId, StringComparison.OrdinalIgnoreCase));

        if (existing is null)
        {
            existing = new Station
            {
                Id = Guid.NewGuid(),
                ExternalId = externalId,
                BrandId = brand.Id,
                CityId = city.Id,
                Name = stationName,
                Description = Truncate(stationUrl, 2000) ?? string.Empty,
                Address = string.Empty,
                Latitude = city.Latitude,
                Longitude = city.Longitude,
                OpeningHours = string.Empty
            };
            db.Stations.Add(existing);
            stations.Add(existing);
            added++;
            return existing;
        }

        var changed = existing.Name != stationName
            || existing.BrandId != brand.Id
            || existing.CityId != city.Id
            || existing.ExternalId != externalId;
        existing.ExternalId = externalId;
        existing.Name = stationName;
        existing.BrandId = brand.Id;
        existing.CityId = city.Id;
        if (!string.IsNullOrWhiteSpace(stationUrl))
        {
            existing.Description = Truncate(stationUrl, 2000) ?? existing.Description;
        }

        if (changed)
        {
            updated++;
        }

        return existing;
    }

    private void UpsertPrice(
        List<FuelPrice> prices,
        Station station,
        FuelType fuelType,
        decimal amount,
        DateTimeOffset observedAt,
        ref int added,
        ref int updated)
    {
        var existing = prices.FirstOrDefault(p => p.StationId == station.Id && p.FuelTypeId == fuelType.Id);
        if (existing is null)
        {
            existing = new FuelPrice
            {
                Id = Guid.NewGuid(),
                StationId = station.Id,
                FuelTypeId = fuelType.Id,
                Amount = amount,
                Currency = CurrencyCode.Bam,
                ObservedAt = observedAt,
                Source = SourceName
            };
            db.FuelPrices.Add(existing);
            prices.Add(existing);
            db.PriceHistory.Add(ToHistory(existing));
            added++;
            return;
        }

        var amountChanged = existing.Amount != amount;
        existing.Amount = amount;
        existing.Currency = CurrencyCode.Bam;
        existing.ObservedAt = observedAt;
        existing.Source = SourceName;
        if (amountChanged)
        {
            db.PriceHistory.Add(ToHistory(existing));
        }

        updated++;
    }

    private static PriceHistory ToHistory(FuelPrice price) =>
        new()
        {
            Id = Guid.NewGuid(),
            StationId = price.StationId,
            FuelTypeId = price.FuelTypeId,
            Amount = price.Amount,
            Currency = price.Currency,
            ObservedAt = price.ObservedAt,
            Source = price.Source
        };

    private static string BuildStationExternalId(string? url, string citySlug, string stationName)
    {
        if (!string.IsNullOrWhiteSpace(url) && Uri.TryCreate(url, UriKind.Absolute, out var uri))
        {
            return Truncate(uri.AbsolutePath.Trim('/'), 250)!;
        }

        return Truncate($"{citySlug}/{stationName}", 250)!;
    }

    private static string? Truncate(string? value, int maxLength)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            return value;
        }

        var trimmed = value.Trim();
        return trimmed.Length <= maxLength ? trimmed : trimmed[..maxLength];
    }
}
