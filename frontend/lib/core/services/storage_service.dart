import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _farmerKey = 'farmer_data';
  static const String _profileImageKey = 'profile_image_path';

  // =========================================================
  // SAVE LOGIN SESSION
  // =========================================================

  static Future<void> saveSession({
    required String token,
    required Map<String, dynamic> farmer,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _tokenKey,
      token,
    );

    await prefs.setString(
      _farmerKey,
      jsonEncode(farmer),
    );
  }

  // =========================================================
  // GET TOKEN
  // =========================================================

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(
      _tokenKey,
    );
  }

  // =========================================================
  // GET FARMER DATA
  // =========================================================

  static Future<Map<String, dynamic>?> getFarmer() async {
    final prefs = await SharedPreferences.getInstance();

    final farmerString = prefs.getString(
      _farmerKey,
    );

    if (farmerString == null) {
      return null;
    }

    try {
      return jsonDecode(
        farmerString,
      ) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // =========================================================
  // UPDATE FARMER DATA
  // =========================================================

  static Future<void> updateFarmer(
    Map<String, dynamic> farmer,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _farmerKey,
      jsonEncode(farmer),
    );
  }

  // =========================================================
  // PROFILE IMAGE
  // LOCAL ONLY - NOT SENT TO BACKEND
  // =========================================================

  static Future<void> saveProfileImagePath(
    String path,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _profileImageKey,
      path,
    );
  }

  // =========================================================
  // GET PROFILE IMAGE
  // =========================================================

  static Future<String?> getProfileImagePath() async {
    final prefs = await SharedPreferences.getInstance();

    final path = prefs.getString(
      _profileImageKey,
    );

    if (path == null || path.trim().isEmpty) {
      return null;
    }

    return path;
  }

  // =========================================================
  // REMOVE PROFILE IMAGE MANUALLY
  // =========================================================

  static Future<void> removeProfileImage() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(
      _profileImageKey,
    );
  }

  // =========================================================
  // CHECK LOGIN STATUS
  // =========================================================

  static Future<bool> isLoggedIn() async {
    final token = await getToken();

    return token != null &&
        token.trim().isNotEmpty;
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    // Remove only login/session related data.
    await prefs.remove(
      _tokenKey,
    );

    await prefs.remove(
      _farmerKey,
    );

    // IMPORTANT:
    // Do NOT remove _profileImageKey here.
    // This keeps the locally selected profile photo
    // after logout and login again.
  }
}