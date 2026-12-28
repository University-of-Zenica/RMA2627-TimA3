import 'package:shared_preferences/shared_preferences.dart';

abstract final class TokenStorage {
  static const _tokenKey = 'auth_access_token';
  static const _emailKey = 'auth_email';
  static const _nameKey = 'auth_display_name';
  static const _userIdKey = 'auth_user_id';

  static Future<String?> readToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveSession({
    required String token,
    required String email,
    required String displayName,
    required String userId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_emailKey, email);
    await prefs.setString(_nameKey, displayName);
    await prefs.setString(_userIdKey, userId);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_userIdKey);
  }
}
