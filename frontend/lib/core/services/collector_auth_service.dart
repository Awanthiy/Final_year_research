import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'collector_storage_service.dart';

class CollectorAuthService {
  // =========================================================
  // BASE URL
  // =========================================================

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }

    return 'http://localhost:5000';
  }

  // =========================================================
  // COLLECTOR LOGIN
  // =========================================================

  static Future<Map<String, dynamic>> loginWithPassword({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final url = Uri.parse(
        '$baseUrl/api/collector-auth/login',
      );

      debugPrint('COLLECTOR LOGIN URL: $url');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'phone_number': phoneNumber,
          'password': password,
        }),
      );

      debugPrint(
        'COLLECTOR LOGIN STATUS: ${response.statusCode}',
      );

      debugPrint(
        'COLLECTOR LOGIN BODY: ${response.body}',
      );

      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return Map<String, dynamic>.from(decoded as Map);
    } catch (error) {
      debugPrint(
        'COLLECTOR LOGIN ERROR: $error',
      );

      return {
        'success': false,
        'message': 'Unable to connect to the server.',
      };
    }
  }

  // =========================================================
  // CHANGE PASSWORD
  // =========================================================

  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final token =
          await CollectorStorageService.getToken();

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message':
              'Collector session not found. Please login again.',
        };
      }

      final response = await http.put(
        Uri.parse(
          '$baseUrl/api/collector-auth/change-password',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      );

      debugPrint(
        'CHANGE PASSWORD STATUS: ${response.statusCode}',
      );

      debugPrint(
        'CHANGE PASSWORD BODY: ${response.body}',
      );

      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return Map<String, dynamic>.from(decoded as Map);
    } catch (error) {
      debugPrint(
        'CHANGE PASSWORD ERROR: $error',
      );

      return {
        'success': false,
        'message': 'Unable to connect to the server.',
      };
    }
  }
}