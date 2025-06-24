import 'package:shared_preferences/shared_preferences.dart';

/// Token Helper - Fixed to use consistent key with main app
/// This ensures tokens are properly persisted across app refreshes

/// Get the stored authentication token
Future<String?> getToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('auth_token'); // Fixed: Use proper key instead of JWT secret
}

/// Save authentication token
Future<void> saveToken(String token) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('auth_token', token);
}

/// Remove authentication token
Future<void> removeToken() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('auth_token');
}

/// Check if user has a valid token stored
Future<bool> hasToken() async {
  final token = await getToken();
  return token != null && token.isNotEmpty;
}