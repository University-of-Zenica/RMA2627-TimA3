enum FuelType { bmb95, bmb98, diesel, dieselPlus, autoplin, cng }

enum FuelCategory { all, petrol, diesel, lpg }

extension FuelCategoryX on FuelCategory {
  String get label => switch (this) {
    FuelCategory.all => 'Sve',
    FuelCategory.petrol => 'Benzin',
    FuelCategory.diesel => 'Dizel',
    FuelCategory.lpg => 'Plin',
  };

  /// Dvije kolone cijena koje kartica prikazuje za odabranu kategoriju.
  (FuelType, FuelType) get displayedFuels => switch (this) {
    FuelCategory.all => (FuelType.bmb95, FuelType.diesel),
    FuelCategory.petrol => (FuelType.bmb95, FuelType.bmb98),
    FuelCategory.diesel => (FuelType.diesel, FuelType.dieselPlus),
    FuelCategory.lpg => (FuelType.autoplin, FuelType.cng),
  };

  FuelType get primaryFuel => displayedFuels.$1;
}

extension FuelTypeX on FuelType {
  String get label => switch (this) {
    FuelType.bmb95 => 'BMB 95',
    FuelType.bmb98 => 'BMB 98',
    FuelType.diesel => 'Dizel',
    FuelType.dieselPlus => 'Dizel+',
    FuelType.autoplin => 'Autoplin',
    FuelType.cng => 'CNG',
  };
}
