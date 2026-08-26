import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _farmerKey = 'farmer_data';

  // =========================================================
  // PROFILE IMAGE BASE KEY
  //
  // Actual saved keys will be:
  // profile_image_path_FRM00001
  // profile_image_path_FRM00002
  // etc.
  // =========================================================

  static const String _profileImageKeyPrefix =
      'profile_image_path_';

  // =========================================================
  // SAVE LOGIN SESSION
  // =========================================================

  static Future<void> saveSession({
    required String token,
    required Map<String, dynamic> farmer,
  }) async {
    final prefs =
        await SharedPreferences.getInstance();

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
    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getString(
      _tokenKey,
    );
  }

  // =========================================================
  // GET FARMER DATA
  // =========================================================

  static Future<Map<String, dynamic>?>
      getFarmer() async {
    final prefs =
        await SharedPreferences.getInstance();

    final farmerString =
        prefs.getString(
      _farmerKey,
    );

    if (farmerString == null) {
      return null;
    }

    try {
      final decoded =
          jsonDecode(farmerString);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return Map<String, dynamic>.from(
        decoded as Map,
      );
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
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(
      _farmerKey,
      jsonEncode(farmer),
    );
  }

  // =========================================================
  // GET CURRENT FARMER ID
  //
  // Example:
  // FRM00001
  // =========================================================

  static Future<String?> getCurrentFarmerId() async {
    final farmer =
        await getFarmer();

    final farmerId =
        farmer?['farmer_id']?.toString();

    if (farmerId == null ||
        farmerId.trim().isEmpty) {
      return null;
    }

    return farmerId.trim();
  }

  // =========================================================
  // BUILD FARMER-SPECIFIC PROFILE IMAGE KEY
  // =========================================================

  static String _profileImageKey(
    String farmerId,
  ) {
    return '$_profileImageKeyPrefix$farmerId';
  }

  // =========================================================
  // SAVE PROFILE IMAGE
  //
  // Farmer-specific:
  // profile_image_path_FRM00001
  // =========================================================

  static Future<void> saveProfileImagePath(
    String farmerId,
    String path,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final cleanFarmerId =
        farmerId.trim();

    if (cleanFarmerId.isEmpty ||
        path.trim().isEmpty) {
      return;
    }

    await prefs.setString(
      _profileImageKey(
        cleanFarmerId,
      ),
      path,
    );
  }

  // =========================================================
  // SAVE PROFILE IMAGE FOR CURRENT LOGGED-IN FARMER
  //
  // This helper is useful so other screens do not need
  // to manually obtain farmer_id first.
  // =========================================================

  static Future<bool>
      saveCurrentFarmerProfileImagePath(
    String path,
  ) async {
    final farmerId =
        await getCurrentFarmerId();

    if (farmerId == null) {
      return false;
    }

    await saveProfileImagePath(
      farmerId,
      path,
    );

    return true;
  }

  // =========================================================
  // GET PROFILE IMAGE
  // =========================================================

  static Future<String?> getProfileImagePath(
    String farmerId,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final cleanFarmerId =
        farmerId.trim();

    if (cleanFarmerId.isEmpty) {
      return null;
    }

    final path =
        prefs.getString(
      _profileImageKey(
        cleanFarmerId,
      ),
    );

    if (path == null ||
        path.trim().isEmpty) {
      return null;
    }

    return path;
  }

  // =========================================================
  // GET CURRENT FARMER PROFILE IMAGE
  // =========================================================

  static Future<String?>
      getCurrentFarmerProfileImagePath() async {
    final farmerId =
        await getCurrentFarmerId();

    if (farmerId == null) {
      return null;
    }

    return getProfileImagePath(
      farmerId,
    );
  }

  // =========================================================
  // REMOVE PROFILE IMAGE
  // =========================================================

  static Future<void> removeProfileImage(
    String farmerId,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final cleanFarmerId =
        farmerId.trim();

    if (cleanFarmerId.isEmpty) {
      return;
    }

    await prefs.remove(
      _profileImageKey(
        cleanFarmerId,
      ),
    );
  }

  // =========================================================
  // REMOVE CURRENT FARMER PROFILE IMAGE
  // =========================================================

  static Future<bool>
      removeCurrentFarmerProfileImage() async {
    final farmerId =
        await getCurrentFarmerId();

    if (farmerId == null) {
      return false;
    }

    await removeProfileImage(
      farmerId,
    );

    return true;
  }

  // =========================================================
  // CHECK LOGIN STATUS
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

    // Remove only current login/session data.
    await prefs.remove(
      _tokenKey,
    );

    await prefs.remove(
      _farmerKey,
    );

    // IMPORTANT:
    // Do NOT remove farmer-specific profile image keys.
    //
    // Example:
    // profile_image_path_FRM00001
    //
    // This allows the same farmer to see their own
    // locally selected photo again after logging back in,
    // while other farmers have their own separate image.
  }
}