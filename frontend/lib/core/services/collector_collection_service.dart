import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'collector_storage_service.dart';

class CollectorCollectionService {
  // =========================================================
  // BASE URL
  // =========================================================

  static String get baseUrl {
    // Flutter Web
    if (kIsWeb) {
      return 'https://final-year-research-rust.vercel.app';
    }

    // Android Emulator
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'https://final-year-research-rust.vercel.app';
    }

    // Windows / iOS Simulator / Other
    return 'https://final-year-research-rust.vercel.app';
  }

  // =========================================================
  // GET SAVED COLLECTOR AUTH TOKEN
  // =========================================================
  //
  // IMPORTANT:
  // CollectorStorageService is the ONLY place responsible
  // for storing and reading the collector authentication token.
  //
  // Token key:
  // collector_auth_token
  //
  // This prevents the old:
  // "Authentication token required"
  // problem caused by looking for different token keys.
  // =========================================================

  static Future<String?> getToken() async {
    try {
      final token =
          await CollectorStorageService.getToken();

      if (token == null || token.trim().isEmpty) {
        debugPrint(
          'COLLECTION AUTH: No collector token found.',
        );

        return null;
      }

      debugPrint(
        'COLLECTION AUTH: Collector token found.',
      );

      return token.trim();
    } catch (error) {
      debugPrint(
        'COLLECTION AUTH TOKEN ERROR: $error',
      );

      return null;
    }
  }

  // =========================================================
  // GET AUTHENTICATED HEADERS
  // =========================================================

  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] =
          'Bearer $token';

      debugPrint(
        'COLLECTION AUTH HEADER: Bearer token attached.',
      );
    } else {
      debugPrint(
        'COLLECTION AUTH HEADER: No token attached.',
      );
    }

    return headers;
  }

  // =========================================================
  // FIND FARMER
  //
  // GET /api/collections/farmers/:farmerId
  // =========================================================

  static Future<Map<String, dynamic>> findFarmer(
    String farmerId,
  ) async {
    try {
      final id =
          farmerId.trim().toUpperCase();

      // -------------------------------------------------------
      // VALIDATION
      // -------------------------------------------------------

      if (id.isEmpty || id == 'FRM') {
        return {
          'success': false,
          'message':
              'Please enter a Farmer ID.',
        };
      }

      // -------------------------------------------------------
      // GET HEADERS
      // -------------------------------------------------------

      final headers =
          await getHeaders();

      // -------------------------------------------------------
      // REQUEST
      // -------------------------------------------------------

      final url = Uri.parse(
        '$baseUrl/api/collections/farmers/$id',
      );

      debugPrint(
        'FIND FARMER URL: $url',
      );

      final response =
          await http.get(
        url,
        headers: headers,
      );

      debugPrint(
        'FIND FARMER STATUS: ${response.statusCode}',
      );

      debugPrint(
        'FIND FARMER BODY: ${response.body}',
      );

      // -------------------------------------------------------
      // HANDLE 401
      // -------------------------------------------------------

      if (response.statusCode == 401) {
        return {
          'success': false,
          'message':
              'Authentication expired. Please login again.',
          'statusCode': 401,
        };
      }

      // -------------------------------------------------------
      // RESPONSE
      // -------------------------------------------------------

      return _decodeResponse(
        response,
      );
    } catch (error) {
      debugPrint(
        'FIND FARMER ERROR: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to server.',
        'error': error.toString(),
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
      // -------------------------------------------------------
      // CHECK TOKEN FIRST
      // -------------------------------------------------------

      final token =
          await getToken();

      if (token == null ||
          token.isEmpty) {
        debugPrint(
          'GET MY COLLECTIONS: No authentication token.',
        );

        return {
          'success': false,
          'message':
              'Authentication token required. Please login again.',
          'statusCode': 401,
        };
      }

      // -------------------------------------------------------
      // GET HEADERS
      // -------------------------------------------------------

      final headers =
          await getHeaders();

      // -------------------------------------------------------
      // REQUEST
      // -------------------------------------------------------

      final url = Uri.parse(
        '$baseUrl/api/collections/my',
      );

      debugPrint(
        'GET MY COLLECTIONS URL: $url',
      );

      final response =
          await http.get(
        url,
        headers: headers,
      );

      debugPrint(
        'GET MY COLLECTIONS STATUS: ${response.statusCode}',
      );

      debugPrint(
        'GET MY COLLECTIONS BODY: ${response.body}',
      );

      // -------------------------------------------------------
      // HANDLE UNAUTHORIZED
      // -------------------------------------------------------

      if (response.statusCode == 401) {
        return {
          'success': false,
          'message':
              'Authentication expired. Please login again.',
          'statusCode': 401,
        };
      }

      // -------------------------------------------------------
      // RESPONSE
      // -------------------------------------------------------

      return _decodeResponse(
        response,
      );
    } catch (error) {
      debugPrint(
        'GET MY COLLECTIONS ERROR: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to server.',
        'error': error.toString(),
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
    String? routeId,
    required String collectionDate,
    required double grossWeight,
    required int bagCount,
    double? bagDeduction,
    double? otherDeduction,
    double? rate,
    String? remarks,
  }) async {
    try {
      // -------------------------------------------------------
      // CHECK TOKEN
      // -------------------------------------------------------

      final token =
          await getToken();

      if (token == null ||
          token.isEmpty) {
        debugPrint(
          'CREATE COLLECTION: No authentication token.',
        );

        return {
          'success': false,
          'message':
              'Authentication token required. Please login again.',
          'statusCode': 401,
        };
      }

      // -------------------------------------------------------
      // REQUEST BODY
      // -------------------------------------------------------

      final body = {
        'farmer_id':
            farmerId.trim(),

        'route_id':
            routeId,

        'collection_date':
            collectionDate,

        'gross_weight':
            grossWeight,

        'bag_count':
            bagCount,

        'bag_deduction':
            bagDeduction ?? 0.0,

        'other_deduction':
            otherDeduction ?? 0.0,

        'rate':
            rate,

        'remarks':
            remarks ?? '',
      };

      // -------------------------------------------------------
      // HEADERS
      // -------------------------------------------------------

      final headers =
          await getHeaders();

      // -------------------------------------------------------
      // URL
      // -------------------------------------------------------

      final url = Uri.parse(
        '$baseUrl/api/collections',
      );

      debugPrint(
        'CREATE COLLECTION URL: $url',
      );

      debugPrint(
        'CREATE COLLECTION BODY: ${jsonEncode(body)}',
      );

      // -------------------------------------------------------
      // REQUEST
      // -------------------------------------------------------

      final response =
          await http.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );

      debugPrint(
        'CREATE COLLECTION STATUS: ${response.statusCode}',
      );

      debugPrint(
        'CREATE COLLECTION RESPONSE: ${response.body}',
      );

      // -------------------------------------------------------
      // HANDLE 401
      // -------------------------------------------------------

      if (response.statusCode == 401) {
        return {
          'success': false,
          'message':
              'Authentication expired. Please login again.',
          'statusCode': 401,
        };
      }

      // -------------------------------------------------------
      // RESPONSE
      // -------------------------------------------------------

      return _decodeResponse(
        response,
      );
    } catch (error) {
      debugPrint(
        'CREATE COLLECTION ERROR: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to server.',
        'error': error.toString(),
      };
    }
  }

  // =========================================================
  // RESPONSE DECODER
  // =========================================================

  static Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    try {
      // -------------------------------------------------------
      // EMPTY RESPONSE
      // -------------------------------------------------------

      if (response.body.trim().isEmpty) {
        return {
          'success': false,
          'message':
              'Empty response from server.',
          'statusCode':
              response.statusCode,
        };
      }

      // -------------------------------------------------------
      // JSON DECODE
      // -------------------------------------------------------

      final decoded =
          jsonDecode(response.body);

      // -------------------------------------------------------
      // MAP<String, dynamic>
      // -------------------------------------------------------

      if (decoded
          is Map<String, dynamic>) {
        return decoded;
      }

      // -------------------------------------------------------
      // GENERIC MAP
      // -------------------------------------------------------

      if (decoded is Map) {
        return Map<String, dynamic>.from(
          decoded,
        );
      }

      // -------------------------------------------------------
      // INVALID RESPONSE
      // -------------------------------------------------------

      return {
        'success': false,
        'message':
            'Invalid server response.',
        'statusCode':
            response.statusCode,
      };
    } catch (error) {
      debugPrint(
        'RESPONSE DECODE ERROR: $error',
      );

      return {
        'success': false,
        'message':
            'Invalid server response.',
        'statusCode':
            response.statusCode,
        'rawResponse':
            response.body,
      };
    }
  }
}