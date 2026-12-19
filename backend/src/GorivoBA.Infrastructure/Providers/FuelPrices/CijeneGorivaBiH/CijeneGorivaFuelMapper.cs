using GorivoBA.Domain.Enums;

namespace GorivoBA.Infrastructure.Providers.FuelPrices.CijeneGorivaBiH;

internal static class CijeneGorivaFuelMapper
{
    public static readonly IReadOnlyDictionary<string, string> FuelTypeToCode =
        new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["Super 95"] = "BMB95",
            ["Super 98"] = "BMB98",
            ["Diesel"] = "DIZEL",
            ["LPG"] = "LPG"
        };

    public static bool TryMap(string? fuelType, out string code) =>
        FuelTypeToCode.TryGetValue(fuelType ?? string.Empty, out code!);

    public static (string Name, FuelCategoryType Category) Describe(string code) => code switch
    {
        "BMB95" => ("BMB 95", FuelCategoryType.Petrol),
        "BMB98" => ("BMB 98", FuelCategoryType.Petrol),
        "DIZEL" => ("Dizel", FuelCategoryType.Diesel),
        "LPG" => ("LPG", FuelCategoryType.Lpg),
        _ => (code, FuelCategoryType.Petrol)
    };
}
