String formatDuration(int totalMinutes) {
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours <= 0) return '$minutes min';
  if (minutes == 0) return '$hours h';
  return '$hours h $minutes min';
}

String formatDistanceKm(double km) {
  if (km >= 100) return '${km.round()} km';
  return '${km.toStringAsFixed(km.truncateToDouble() == km ? 0 : 1)} km';
}

String formatFuelCost(double amount) {
  return '≈ ${amount.round()} KM goriva';
}

String dayCountLabel(int days) {
  if (days == 1) return '1 dan';
  return '$days dana';
}
