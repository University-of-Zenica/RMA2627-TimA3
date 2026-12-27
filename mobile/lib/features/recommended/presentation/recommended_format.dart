String formatKmAmount(double amount, {int fractionDigits = 1}) {
  return '${amount.toStringAsFixed(fractionDigits).replaceAll('.', ',')} KM';
}

String formatPricePerLiter(double amount) {
  return '${amount.toStringAsFixed(2).replaceAll('.', ',')} KM/l';
}

String formatDistanceKm(double km) {
  return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
}

String formatTotalNumber(double amount) {
  return amount.toStringAsFixed(1).replaceAll('.', ',');
}

String formatLiters(double liters) {
  final isWhole = liters.truncateToDouble() == liters;
  final text = isWhole
      ? liters.toStringAsFixed(0)
      : liters.toStringAsFixed(1).replaceAll('.', ',');
  return '$text l';
}
