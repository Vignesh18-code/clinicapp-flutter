import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/login_response.dart';

class StorageService {
  // Secure storage for tokens (encrypted)
  static const _secureStorage = FlutterSecureStorage();

  // Keys
  static const _accessTokenKey  = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _fullNameKey     = 'full_name';
  static const _emailKey        = 'email';
  static const _roleKey         = 'role';
  static const _totalPointsKey  = 'total_points';
  static const _isLoggedInKey   = 'is_logged_in';

  // ── Save all login data ──────────────────────────
  static Future<void> saveLoginData(LoginResponse data) async {
    final prefs = await SharedPreferences.getInstance();

    // Tokens → secure storage (encrypted)
    await _secureStorage.write(key: _accessTokenKey, value: data.accessToken);
    await _secureStorage.write(key: _refreshTokenKey, value: data.refreshToken);

    // User info → shared preferences
    await prefs.setString(_fullNameKey, data.fullName);
    await prefs.setString(_emailKey, data.email);
    await prefs.setString(_roleKey, data.role);
    await prefs.setInt(_totalPointsKey, data.totalPoints);
    await prefs.setBool(_isLoggedInKey, true);
  }
  /*
   * WHY two storages?
   * Tokens → FlutterSecureStorage (encrypted, hackers can't read)
   * User info → SharedPreferences (fast, for display only)
   *
   * If phone is hacked:
   *   SharedPreferences: hacker sees "Vignesh Kumar" (not dangerous)
   *   SecureStorage: hacker sees encrypted text (can't use tokens!)
   */

  // ── Get tokens ───────────────��───────────────────
  static Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  // ── Update access token (after refresh) ──────────
  static Future<void> updateAccessToken(String newToken) async {
    await _secureStorage.write(key: _accessTokenKey, value: newToken);
  }

  // ── Get user info ────────────────────────────────
  static Future<String?> getFullName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fullNameKey);
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  static Future<int> getTotalPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalPointsKey) ?? 0;
  }

  // ── Check if logged in ───────────────────────────
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  // ── Clear all data (logout) ──────────────────────
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await _secureStorage.deleteAll();
    await prefs.clear();
  }
  /*
   * Called when:
   *   User taps "Logout"
   *   Refresh token expired (day 7)
   *   Account blocked by admin
   */
}