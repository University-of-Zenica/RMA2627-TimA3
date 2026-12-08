String formatPrice(double? price) {
  if (price == null) return '—';
  return price.toStringAsFixed(2).replaceAll('.', ',');
}

String formatDistanceKm(double km) {
  return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
}

String formatUpdatedAgo(DateTime? updatedAt) {
  if (updatedAt == null) return 'Ažurirano · KM po litru';
  final hours = DateTime.now().difference(updatedAt).inHours;
  if (hours <= 0) return 'Ažurirano upravo · KM po litru';
  return 'Ažurirano prije $hours h · KM po litru';
}
