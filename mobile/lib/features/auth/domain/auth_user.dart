class AuthUser {
  const AuthUser({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.accessToken,
  });

  final String userId;
  final String email;
  final String displayName;
  final String accessToken;
}
