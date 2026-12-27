String formatMapPrice(double? price) {
  if (price == null) return 'Cijena nije dostupna';
  return price.toStringAsFixed(2).replaceAll('.', ',');
}

String formatMapDistance(double? km) {
  if (km == null) return '—';
  return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
}

String formatOpeningStatus(String hours) {
  final value = hours.trim();
  if (value.isEmpty) return 'radno vrijeme nije navedeno';
  if (value.contains('00:00-24:00') || value.contains('24:00')) {
    return 'otvoreno do 24 h';
  }
  final match = RegExp(r'(\d{2}:\d{2})\s*-\s*(\d{2}:\d{2})').firstMatch(value);
  if (match != null) {
    return 'otvoreno do ${match.group(2)}';
  }
  return value;
}

String formatRouteDuration(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours <= 0) return '$rest min';
  if (rest == 0) return '$hours h';
  return '$hours h $rest min';
}
