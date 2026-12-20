import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Bazni Dio klijent usmjeren na lokalni GorivoBA .NET API.
///
/// Android emulator koristi `10.0.2.2` (host mašina);
/// web / desktop koriste `localhost`. Port iz `launchSettings.json`: 5225.
class ApiClient {
  ApiClient({Dio? dio})
      : dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: resolveBaseUrl(),
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {
                  Headers.acceptHeader: Headers.jsonContentType,
                  Headers.contentTypeHeader: Headers.jsonContentType,
                },
              ),
            );

  final Dio dio;

  static String resolveBaseUrl() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5225';
    }
    return 'http://localhost:5225';
  }
}
