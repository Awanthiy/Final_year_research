import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CollectorStorageService {
  static const String _tokenKey = 'collector_auth_token';
  static const String _collectorKey = 'collector_data';

  // =========================================================
  // SAVE COLLECTOR SESSION
  // =========================================================

  static Future<void> saveSession({
    required String token,
    required Map<String, dynamic> collector,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _tokenKey,
      token,
    );

    await prefs.setString(
      _collectorKey,
      jsonEncode(collector),
    );
  }

  // =========================================================
  // GET COLLECTOR TOKEN
  // =========================================================

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString(_tokenKey);

    if (token == null || token.trim().isEmpty) {
      return null;
    }

    return token.trim();
  }

  // =========================================================
  // GET COLLECTOR DATA
  // =========================================================

  static Future<Map<String, dynamic>?> getCollector() async {
    final prefs = await SharedPreferences.getInstance();

    final value = prefs.getString(_collectorKey);

    if (value == null || value.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(value);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return Map<String, dynamic>.from(decoded as Map);
    } catch (_) {
      return null;
    }
  }

  // =========================================================
  // UPDATE COLLECTOR
  // =========================================================

  static Future<void> updateCollector(
    Map<String, dynamic> collector,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _collectorKey,
      jsonEncode(collector),
    );
  }

  // =========================================================
  // CHECK LOGIN
  // =========================================================

  static Future<bool> isLoggedIn() async {
    final token = await getToken();

    return token != null && token.isNotEmpty;
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_collectorKey);
  }
}