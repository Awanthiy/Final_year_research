import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CollectorStorageService {
  static const String tokenKey = 'collector_auth_token';
  static const String collectorKey = 'collector_data';

  // =========================================================
  // SAVE SESSION
  // =========================================================

  static Future<void> saveSession({
    required String token,
    required Map<String, dynamic> collector,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      tokenKey,
      token.trim(),
    );

    await prefs.setString(
      collectorKey,
      jsonEncode(collector),
    );
  }

  // =========================================================
  // GET TOKEN
  // =========================================================

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString(tokenKey);

    if (token == null || token.trim().isEmpty) {
      return null;
    }

    return token.trim();
  }

  // =========================================================
  // GET COLLECTOR
  // =========================================================

  static Future<Map<String, dynamic>?> getCollector() async {
    final prefs = await SharedPreferences.getInstance();

    final value = prefs.getString(collectorKey);

    if (value == null || value.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(value);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      return null;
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
      collectorKey,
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
  // CLEAR SESSION
  // =========================================================

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(tokenKey);
    await prefs.remove(collectorKey);
  }
}