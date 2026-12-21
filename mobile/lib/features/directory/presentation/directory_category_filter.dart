import '../domain/product.dart';

/// Filter čipovi sa ekrana Direktorij.
enum DirectoryCategoryFilter {
  all,
  oils,
  additives,
  food,
}

extension DirectoryCategoryFilterX on DirectoryCategoryFilter {
  String get label => switch (this) {
        DirectoryCategoryFilter.all => 'Sve',
        DirectoryCategoryFilter.oils => 'Ulja',
        DirectoryCategoryFilter.additives => 'Dodaci',
        DirectoryCategoryFilter.food => 'Hrana',
      };

  bool matches(Product product) {
    if (this == DirectoryCategoryFilter.all) return true;

    final name = product.categoryName.toLowerCase();
    return switch (this) {
      DirectoryCategoryFilter.all => true,
      DirectoryCategoryFilter.oils =>
        name.contains('ulja') || name.contains('ulje'),
      DirectoryCategoryFilter.additives => name.contains('dodaci'),
      DirectoryCategoryFilter.food => name.contains('hrana'),
    };
  }
}
