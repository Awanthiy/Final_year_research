import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CollectorStorageService {
  static const String _tokenKey =
      'collector_auth_token';

  static const String _collectorKey =
      'collector_data';

  // =========================================================
  // SAVE SESSION
  // =========================================================

  static Future<void> saveSession({
    required String token,
    required Map<String, dynamic> collector,
  }) async {
    final prefs =
        await SharedPreferences.getInstance();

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
  // GET TOKEN
  // =========================================================

  static Future<String?> getToken() async {
    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getString(
      _tokenKey,
    );
  }

  // =========================================================
  // GET COLLECTOR
  // =========================================================

  static Future<Map<String, dynamic>?>
      getCollector() async {
    final prefs =
        await SharedPreferences.getInstance();

    final value =
        prefs.getString(
      _collectorKey,
    );

    if (value == null) {
      return null;
    }

    try {
      final decoded =
          jsonDecode(value);

      return Map<String, dynamic>.from(
        decoded,
      );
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
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(
      _collectorKey,
      jsonEncode(collector),
    );
  }

  // =========================================================
  // LOGIN STATUS
  // =========================================================

  static Future<bool> isLoggedIn() async {
    final token =
        await getToken();

    return token != null &&
        token.trim().isNotEmpty;
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  static Future<void> clearSession() async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(
      _tokenKey,
    );

    await prefs.remove(
      _collectorKey,
    );
  }
}