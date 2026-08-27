import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'collector_storage_service.dart';

class CollectorAuthService {
  // =========================================================
  // BASE URL
  // =========================================================

  static String get _baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000';
    }

    if (defaultTargetPlatform ==
        TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }

    // Windows / Linux / macOS desktop
    return 'http://localhost:5000';
  }

  // =========================================================
  // LOGIN
  // =========================================================

  static Future<Map<String, dynamic>>
      loginWithPassword({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(
          '$_baseUrl/api/collector-auth/login',
        ),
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

      try {
        final decoded =
            jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          return decoded;
        }

        return Map<String, dynamic>.from(
          decoded as Map,
        );
      } catch (error) {
        debugPrint(
          'Collector login JSON parse error: $error',
        );

        return {
          'success': false,
          'message':
              'Invalid server response. Status: ${response.statusCode}',
        };
      }
    } catch (error) {
      debugPrint(
        'Collector login API error: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to the server.',
      };
    }
  }

  // =========================================================
  // CHANGE PASSWORD
  // =========================================================

  static Future<Map<String, dynamic>>
      changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      // =====================================================
      // GET COLLECTOR TOKEN
      // =====================================================

      final token =
          await CollectorStorageService
              .getToken();

      if (token == null ||
          token.trim().isEmpty) {
        debugPrint(
          'CHANGE PASSWORD: Collector token not found',
        );

        return {
          'success': false,
          'message':
              'Collector session not found. Please login again.',
        };
      }

      // =====================================================
      // API REQUEST
      // =====================================================

      final url =
          '$_baseUrl/api/collector-auth/change-password';

      debugPrint(
        'CHANGE PASSWORD URL: $url',
      );

      final response =
          await http.put(
        Uri.parse(url),
        headers: {
          'Content-Type':
              'application/json',
          'Authorization':
              'Bearer $token',
        },
        body: jsonEncode({
          'current_password':
              currentPassword,
          'new_password':
              newPassword,
        }),
      );

      // =====================================================
      // DEBUG RESPONSE
      // =====================================================

      debugPrint(
        'CHANGE PASSWORD STATUS: ${response.statusCode}',
      );

      debugPrint(
        'CHANGE PASSWORD BODY: ${response.body}',
      );

      // =====================================================
      // PARSE JSON
      // =====================================================

      try {
        final decoded =
            jsonDecode(response.body);

        if (decoded
            is Map<String, dynamic>) {
          return decoded;
        }

        return Map<String, dynamic>.from(
          decoded as Map,
        );
      } catch (error) {
        debugPrint(
          'CHANGE PASSWORD JSON PARSE ERROR: $error',
        );

        return {
          'success': false,
          'message':
              'Invalid server response. Status: ${response.statusCode}',
        };
      }
    } catch (error) {
      debugPrint(
        'Collector change password API error: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to the server.',
      };
    }
  }
}