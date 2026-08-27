import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'collector_storage_service.dart';

class CollectorCollectionService {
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
  // GET MY COLLECTIONS
  // =========================================================

  static Future<Map<String, dynamic>> getMyCollections() async {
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

      final url = Uri.parse(
        '$baseUrl/api/collections/my',
      );

      debugPrint(
        'GET MY COLLECTIONS URL: $url',
      );

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint(
        'GET MY COLLECTIONS STATUS: ${response.statusCode}',
      );

      debugPrint(
        'GET MY COLLECTIONS BODY: ${response.body}',
      );

      final decoded =
          jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {
        'success': false,
        'message':
            'Invalid server response.',
      };
    } catch (error) {
      debugPrint(
        'GET MY COLLECTIONS ERROR: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to the server.',
      };
    }
  }
}