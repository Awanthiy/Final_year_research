import 'dart:convert';

import 'package:http/http.dart' as http;

import 'storage_service.dart';

class FarmerService {
  static const String baseUrl =
      'http://localhost:5000/api/farmers';

  // ==========================================================
  // COMMON HELPERS
  // ==========================================================

  static Future<String?> _getToken() async {
    final token = await StorageService.getToken();

    if (token == null || token.trim().isEmpty) {
      return null;
    }

    return token;
  }

  static Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {
        'success': false,
        'message': 'Invalid server response',
      };
    } catch (_) {
      return {
        'success': false,
        'message': response.body.isNotEmpty
            ? response.body
            : 'Invalid server response',
      };
    }
  }

  static Map<String, dynamic> _failure(
    String message,
  ) {
    return {
      'success': false,
      'message': message,
    };
  }

  static Map<String, String> _headers(
    String token,
  ) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ==========================================================
  // GET PROFILE
  // ==========================================================

  static Future<Map<String, dynamic>> getProfile() async {
    final token = await _getToken();

    if (token == null) {
      return _failure('Not logged in');
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: _headers(token),
      );

      final data = _decodeResponse(response);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return {
          'success': data['success'] ?? true,
          'profile': data['profile'] ?? {},
          'message': data['message'],
        };
      }

      return _failure(
        data['message']?.toString() ??
            'Failed to load profile',
      );
    } catch (e) {
      return _failure(
        'Could not connect to server',
      );
    }
  }

  // ==========================================================
  // UPDATE PROFILE
  // ==========================================================

  static Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String phoneNumber,
    String? district,
  }) async {
    final token = await _getToken();

    if (token == null) {
      return _failure('Not logged in');
    }

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: _headers(token),
        body: jsonEncode({
          'full_name': fullName,
          'phone_number': phoneNumber,
          'district': district,
        }),
      );

      final data = _decodeResponse(response);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return {
          'success': data['success'] ?? true,
          'message':
              data['message'] ??
              'Profile updated successfully',
          'profile': data['profile'] ?? {},
        };
      }

      return _failure(
        data['message']?.toString() ??
            'Profile update failed',
      );
    } catch (_) {
      return _failure(
        'Could not connect to server',
      );
    }
  }

  // ==========================================================
  // GET PASSBOOK
  // ==========================================================

  static Future<Map<String, dynamic>> getPassbook() async {
    final token = await _getToken();

    if (token == null) {
      return _failure('Not logged in');
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/passbook'),
        headers: _headers(token),
      );

      final data = _decodeResponse(response);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return {
          'success': data['success'] ?? true,
          'summary': data['summary'] ?? {},
          'collections': data['collections'] ?? [],
        };
      }

      return _failure(
        data['message']?.toString() ??
            'Failed to load passbook',
      );
    } catch (_) {
      return _failure(
        'Could not connect to server',
      );
    }
  }

  // ==========================================================
  // GET FARMER COLLECTIONS
  // ==========================================================

  static Future<Map<String, dynamic>> getCollections() async {
    final token = await _getToken();

    if (token == null) {
      return _failure('Not logged in');
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/collections'),
        headers: _headers(token),
      );

      final data = _decodeResponse(response);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return {
          'success': data['success'] ?? true,
          'collections': data['collections'] ?? [],
        };
      }

      return _failure(
        data['message']?.toString() ??
            'Failed to load collections',
      );
    } catch (_) {
      return _failure(
        'Could not connect to server',
      );
    }
  }

  // ==========================================================
  // GET FARMER EARNINGS
  //
  // Expected backend:
  //
  // GET /api/farmers/earnings
  //
  // The method accepts both:
  //
  // {
  //   success: true,
  //   summary: {...},
  //   collections: [...]
  // }
  //
  // and direct arrays / alternative field names.
  // ==========================================================

  static Future<Map<String, dynamic>> getEarnings() async {
    final token = await _getToken();

    if (token == null) {
      return _failure('Not logged in');
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/earnings'),
        headers: _headers(token),
      );

      final data = _decodeResponse(response);

      // --------------------------------------------------------
      // SUCCESS
      // --------------------------------------------------------

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        dynamic collectionsData =
            data['collections'] ??
            data['records'] ??
            data['earnings'] ??
            [];

        dynamic summaryData =
            data['summary'] ??
            data['statistics'] ??
            data['totals'] ??
            {};

        // Sometimes backend returns:
        // { data: { summary: ..., collections: ... } }

        if (data['data'] is Map) {
          final nested =
              Map<String, dynamic>.from(
            data['data'],
          );

          collectionsData =
              nested['collections'] ??
              nested['records'] ??
              nested['earnings'] ??
              collectionsData;

          summaryData =
              nested['summary'] ??
              nested['statistics'] ??
              nested['totals'] ??
              summaryData;
        }

        // Sometimes data itself is a list
        if (data['data'] is List) {
          collectionsData = data['data'];
        }

        final List<dynamic> collections =
            collectionsData is List
                ? collectionsData
                : [];

        final Map<String, dynamic> summary =
            summaryData is Map
                ? Map<String, dynamic>.from(
                    summaryData,
                  )
                : {};

        return {
          'success': true,
          'summary': summary,
          'collections': collections,
          'message': data['message'],
        };
      }

      // --------------------------------------------------------
      // SERVER ERROR
      // --------------------------------------------------------

      String message =
          data['message']?.toString() ??
          data['error']?.toString() ??
          'Failed to load earnings';

      return {
        'success': false,
        'message': message,
        'statusCode': response.statusCode,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Could not connect to server',
      };
    }
  }
}