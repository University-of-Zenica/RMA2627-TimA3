import 'package:dio/dio.dart';

import '../../../core/network/api_error.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

class AuthApiRepository implements AuthRepository {
  AuthApiRepository(this._dio);

  final Dio _dio;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: {'email': email, 'password': password},
      );
      return _parse(response.data);
    } on DioException catch (error) {
      throw AuthException(
        apiErrorMessage(error, fallback: 'Prijava nije uspjela.'),
      );
    }
  }

  @override
  Future<AuthUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/register',
        data: {
          'email': email,
          'displayName': displayName,
          'password': password,
        },
      );
      return _parse(response.data);
    } on DioException catch (error) {
      throw AuthException(
        apiErrorMessage(error, fallback: 'Registracija nije uspjela.'),
      );
    }
  }

  AuthUser _parse(Map<String, dynamic>? data) {
    if (data == null) {
      throw const AuthException('Prazan odgovor servera.');
    }
    return AuthUser(
      userId: data['userId'].toString(),
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      accessToken: data['accessToken'] as String? ?? '',
    );
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
