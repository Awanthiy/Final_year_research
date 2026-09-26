import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'collector_storage_service.dart';

class CollectionService {
  // =========================================================
  // BASE URL
  // =========================================================

  static String get _baseUrl {
    if (kIsWeb) {
      return 'https://final-year-research-rust.vercel.app';
    }

    if (defaultTargetPlatform ==
        TargetPlatform.android) {
      return 'https://final-year-research-rust.vercel.app';
    }

    // Windows / macOS / Linux desktop
    return 'https://final-year-research-rust.vercel.app';
  }

  // =========================================================
  // GET AUTH HEADERS
  // =========================================================

  static Future<Map<String, String>?>
      _getAuthHeaders() async {
    final token =
        await CollectorStorageService.getToken();

    if (token == null ||
        token.trim().isEmpty) {
      return null;
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // =========================================================
  // FIND FARMER
  //
  // GET /api/collections/farmers/:farmerId
  // =========================================================

  static Future<Map<String, dynamic>>
      findFarmer({
    required String farmerId,
  }) async {
    final cleanFarmerId =
        farmerId.trim().toUpperCase();

    if (cleanFarmerId.isEmpty) {
      return {
        'success': false,
        'message': 'Farmer ID is required',
      };
    }

    try {
      final headers =
          await _getAuthHeaders();

      if (headers == null) {
        return {
          'success': false,
          'message':
              'Collector session not found. Please login again.',
        };
      }

      final url =
          '$_baseUrl/api/collections/farmers/$cleanFarmerId';

      debugPrint(
        'FIND FARMER URL: $url',
      );

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      debugPrint(
        'FIND FARMER STATUS: ${response.statusCode}',
      );

      debugPrint(
        'FIND FARMER BODY: ${response.body}',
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
          'Find farmer JSON parse error: $error',
        );

        return {
          'success': false,
          'message':
              'Invalid server response. Status: ${response.statusCode}',
        };
      }
    } catch (error) {
      debugPrint(
        'Find farmer API error: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to the server.',
      };
    }
  }

  // =========================================================
  // CREATE COLLECTION
  //
  // POST /api/collections
  // =========================================================

  static Future<Map<String, dynamic>>
      createCollection({
    required String farmerId,
    required String collectionDate,
    required double grossWeight,
    required int bagCount,
    required double otherDeduction,
  }) async {
    try {
      final headers =
          await _getAuthHeaders();

      if (headers == null) {
        return {
          'success': false,
          'message':
              'Collector session not found. Please login again.',
        };
      }

      final url =
          '$_baseUrl/api/collections';

      debugPrint(
        'CREATE COLLECTION URL: $url',
      );

      final body = {
        'farmer_id':
            farmerId.trim().toUpperCase(),

        'collection_date':
            collectionDate,

        'gross_weight':
            grossWeight,

        'bag_count':
            bagCount,

        'other_deduction':
            otherDeduction,
      };

      debugPrint(
        'CREATE COLLECTION REQUEST: ${jsonEncode(body)}',
      );

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      debugPrint(
        'CREATE COLLECTION STATUS: ${response.statusCode}',
      );

      debugPrint(
        'CREATE COLLECTION BODY: ${response.body}',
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
          'Create collection JSON parse error: $error',
        );

        return {
          'success': false,
          'message':
              'Invalid server response. Status: ${response.statusCode}',
        };
      }
    } catch (error) {
      debugPrint(
        'Create collection API error: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to the server.',
      };
    }
  }

  // =========================================================
  // GET MY COLLECTIONS
  //
  // GET /api/collections/my
  // =========================================================

  static Future<Map<String, dynamic>>
      getMyCollections() async {
    try {
      final headers =
          await _getAuthHeaders();

      if (headers == null) {
        return {
          'success': false,
          'message':
              'Collector session not found. Please login again.',
          'collections': [],
        };
      }

      final url =
          '$_baseUrl/api/collections/my';

      debugPrint(
        'MY COLLECTIONS URL: $url',
      );

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      debugPrint(
        'MY COLLECTIONS STATUS: ${response.statusCode}',
      );

      debugPrint(
        'MY COLLECTIONS BODY: ${response.body}',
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
          'My collections JSON parse error: $error',
        );

        return {
          'success': false,
          'message':
              'Invalid server response. Status: ${response.statusCode}',
          'collections': [],
        };
      }
    } catch (error) {
      debugPrint(
        'My collections API error: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to the server.',
        'collections': [],
      };
    }
  }
}