import 'package:url_launcher/url_launcher.dart';

/// Deep link ka Google Maps navigaciji (bez Navigation SDK).
abstract final class MapLauncher {
  static Future<bool> openDrivingDirections({
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
  }) {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&origin=$originLatitude,$originLongitude'
      '&destination=$destinationLatitude,$destinationLongitude'
      '&travelmode=driving',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
