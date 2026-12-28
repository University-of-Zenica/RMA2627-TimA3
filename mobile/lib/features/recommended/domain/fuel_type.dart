/// Domain oblik backend `FuelTypeDto`.
class FuelType {
  const FuelType({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
  });

  final String id;
  final String code;
  final String name;
  final int category;
}
