import 'auth_user.dart';

abstract class AuthRepository {
  Future<AuthUser> login({required String email, required String password});

  Future<AuthUser> register({
    required String displayName,
    required String email,
    required String password,
  });
}
