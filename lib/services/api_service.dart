import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';
import '../config/api_config.dart';

class ApiService {

  // ── Public API call (no token needed) ────────────
  static Future<Map<String, dynamic>> post(
    String url,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));
      /*
       * timeout: 30 seconds
       * If server doesn't respond in 30 sec → throw error
       * User won't wait forever!
       */

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection failed. Please check your internet',
      };
    }
  }

  // ── Protected API call (with token) ──────────────
  static Future<Map<String, dynamic>> secureGet(String url) async {
    try {
      String? token = await StorageService.getAccessToken();

      if (token == null) {
        return {'success': false, 'message': 'Please login again'};
      }

      var response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 30));

      // ── If 401 → token expired → try refresh ────
      if (response.statusCode == 401) {
        final refreshed = await _refreshToken();

        if (refreshed) {
          // Retry with new token
          token = await StorageService.getAccessToken();
          response = await http.get(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          ).timeout(const Duration(seconds: 30));
        } else {
          return {'success': false, 'message': 'Session expired. Please login again'};
        }
      }

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection failed. Please check your internet',
      };
    }
  }

  // ── Protected POST (with token) ──────────────────
  static Future<Map<String, dynamic>> securePost(
    String url,
    Map<String, dynamic> body,
  ) async {
    try {
      String? token = await StorageService.getAccessToken();

      if (token == null) {
        return {'success': false, 'message': 'Please login again'};
      }

      var response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      // ── If 401 → token expired → try refresh ────
      if (response.statusCode == 401) {
        final refreshed = await _refreshToken();

        if (refreshed) {
          token = await StorageService.getAccessToken();
          response = await http.post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          ).timeout(const Duration(seconds: 30));
        } else {
          return {'success': false, 'message': 'Session expired. Please login again'};
        }
      }

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection failed. Please check your internet',
      };
    }
  }

  // ── Auto Refresh Token ───────────────────────────
  static Future<bool> _refreshToken() async {
    try {
      final refreshToken = await StorageService.getRefreshToken();

      if (refreshToken == null) return false;

      final response = await http.post(
        Uri.parse(ApiConfig.refresh),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (data['success'] == true && data['data'] != null) {
        // Save new access token
        await StorageService.updateAccessToken(data['data']['accessToken']);
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }
  /*
   * This is the AUTO-REFRESH we discussed!
   *
   * Flow:
   * API call → 401 expired → _refreshToken() → new token → retry API
   * User doesn't know anything happened! ✨
   */
}