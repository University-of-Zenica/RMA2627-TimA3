import 'package:dio/dio.dart';

String apiErrorMessage(
  Object error, {
  String fallback = 'Došlo je do greške. Pokušajte ponovo.',
}) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }
    if (data is Map && data['title'] is String) {
      return data['title'] as String;
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return 'Nema veze sa serverom. Provjerite da li je backend pokrenut.';
    }
    final status = error.response?.statusCode;
    if (status == 503) {
      return 'Servis mapa trenutno nije dostupan.';
    }
    if (status == 401) {
      return 'Neispravni podaci za prijavu.';
    }
    if (status == 409) {
      return 'Korisnik sa ovim emailom već postoji.';
    }
  }
  return fallback;
}

bool isGoogleMapsUnavailable(Object error) {
  if (error is! DioException) return false;
  final status = error.response?.statusCode;
  return status == 502 || status == 503;
}
