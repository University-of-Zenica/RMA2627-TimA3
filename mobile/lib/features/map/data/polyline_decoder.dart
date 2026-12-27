import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

List<LatLng> decodePolyline(String encoded) {
  if (encoded.isEmpty) return const [];

  final points = <LatLng>[];
  var index = 0;
  var lat = 0;
  var lng = 0;

  while (index < encoded.length) {
    final latChunk = _decodeChunk(encoded, index);
    lat += latChunk.value;
    index = latChunk.nextIndex;
    if (index >= encoded.length) break;

    final lngChunk = _decodeChunk(encoded, index);
    lng += lngChunk.value;
    index = lngChunk.nextIndex;

    final point = LatLng(lat / 1e5, lng / 1e5);
    if (point.latitude.isFinite &&
        point.longitude.isFinite &&
        point.latitude.abs() <= 90 &&
        point.longitude.abs() <= 180) {
      points.add(point);
    }
  }

  return points;
}

({int value, int nextIndex}) _decodeChunk(String encoded, int start) {
  var result = 0;
  var shift = 0;
  var index = start;
  var byte = 0;

  do {
    if (index >= encoded.length) break;
    byte = encoded.codeUnitAt(index++) - 63;
    result += (byte & 0x1f) * math.pow(2, shift).toInt();
    shift += 5;
  } while (byte >= 0x20);

  final shifted = result ~/ 2;
  final value = result.isOdd ? -shifted - 1 : shifted;
  return (value: value, nextIndex: index);
}
