import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _farmerKey = 'farmer_data';
  static const String _profileImageKey = 'profile_image_path'; // NEW

  // Save token + farmer data after login/register
  static Future<void> saveSession({
    required String token,
    required Map<String, dynamic> farmer,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_farmerKey, jsonEncode(farmer));
  }

  // Get saved token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Get saved farmer data
  static Future<Map<String, dynamic>?> getFarmer() async {
    final prefs = await SharedPreferences.getInstance();
    final farmerString = prefs.getString(_farmerKey);
    if (farmerString == null) return null;
    return jsonDecode(farmerString) as Map<String, dynamic>;
  }

  // Update only the farmer data (after profile edit), keeps token untouched
  static Future<void> updateFarmer(Map<String, dynamic> farmer) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_farmerKey, jsonEncode(farmer));
  }

  // NEW: Save the locally-picked profile photo's file path (local-only, not sent to backend)
  static Future<void> saveProfileImagePath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileImageKey, path);
  }

  // NEW: Get the saved profile photo's file path, if any
  static Future<String?> getProfileImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_profileImageKey);
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Clear session (logout)
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_farmerKey);
    await prefs.remove(_profileImageKey); // NEW: clear photo too on logout
  }
}