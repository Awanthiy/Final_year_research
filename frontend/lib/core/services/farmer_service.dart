import 'dart:convert';

import 'package:http/http.dart' as http;

import 'storage_service.dart';

class FarmerService {
  static const String baseUrl =
      "http://localhost:5000/api/farmers";

  // ==========================================================
  // GET PROFILE
  // ==========================================================

  static Future<Map<String, dynamic>> getProfile() async {
    final token = await StorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Not logged in',
      };
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return {
          'success': true,
          'profile': data['profile'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Failed to load profile',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Could not connect to server',
      };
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
    final token = await StorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Not logged in',
      };
    }

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'full_name': fullName,
          'phone_number': phoneNumber,
          'district': district,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return {
          'success': true,
          'message': data['message'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Update failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Could not connect to server',
      };
    }
  }

  // ==========================================================
  // GET PASSBOOK
  // ==========================================================

  static Future<Map<String, dynamic>>
      getPassbook() async {
    final token = await StorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Not logged in',
      };
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/passbook'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return {
          'success': true,
          'summary':
              data['summary'] ?? {},
          'collections':
              data['collections'] ?? [],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Failed to load passbook',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Could not connect to server',
      };
    }
  }

  // ==========================================================
  // GET FARMER COLLECTIONS
  // ==========================================================

  static Future<Map<String, dynamic>>
      getCollections() async {
    final token = await StorageService.getToken();

    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Not logged in',
      };
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/collections'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return {
          'success': true,
          'collections':
              data['collections'] ?? [],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Failed to load collections',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Could not connect to server',
      };
    }
  }
}