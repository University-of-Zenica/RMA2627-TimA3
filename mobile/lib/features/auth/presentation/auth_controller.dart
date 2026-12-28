import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_api_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthApiRepository(ref.watch(dioProvider));
});

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthUser?>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    final token = await TokenStorage.readToken();
    if (token == null || token.isEmpty) return null;
    return AuthUser(userId: '', email: '', displayName: '', accessToken: token);
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref
          .read(authRepositoryProvider)
          .login(email: email, password: password);
      await _persist(user);
      return user;
    });
  }

  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref
          .read(authRepositoryProvider)
          .register(displayName: displayName, email: email, password: password);
      await _persist(user);
      return user;
    });
  }

  Future<void> logout() async {
    await TokenStorage.clear();
    state = const AsyncData(null);
  }

  Future<void> _persist(AuthUser user) {
    return TokenStorage.saveSession(
      token: user.accessToken,
      email: user.email,
      displayName: user.displayName,
      userId: user.userId,
    );
  }
}
