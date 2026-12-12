import 'package:shared_preferences/shared_preferences.dart';

/// Persists only the Remember Me flag and the access token. Never passwords.
class StorageService {
  static const String _rememberKey = 'remember_me';
  static const String _tokenKey = 'access_token';

  Future<String?> readToken() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_rememberKey) != true) return null;
    return prefs.getString(_tokenKey);
  }

  Future<void> saveSession(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberKey, true);
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_rememberKey);
    await prefs.remove(_tokenKey);
  }
}
