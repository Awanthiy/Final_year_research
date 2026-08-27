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
  // GET TOKEN
  // =========================================================

  static Future<String?> getToken() async {
    final token =
        await CollectorStorageService.getToken();

    debugPrint(
      'COLLECTION TOKEN EXISTS: ${token != null && token.isNotEmpty}',
    );

    if (token != null && token.isNotEmpty) {
      debugPrint(
        'COLLECTION TOKEN LENGTH: ${token.length}',
      );
    }

    return token;
  }

  // =========================================================
  // HEADERS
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
    }

    debugPrint(
      'COLLECTION AUTH HEADER EXISTS: '
      '${headers.containsKey('Authorization')}',
    );

    return headers;
  }

  // =========================================================
  // FIND FARMER
  // GET /api/collections/farmers/:farmerId
  // =========================================================

  static Future<Map<String, dynamic>> findFarmer(
    String farmerId,
  ) async {
    try {
      final id =
          farmerId.trim().toUpperCase();

      if (id.isEmpty) {
        return {
          'success': false,
          'message':
              'Please enter a Farmer ID.',
        };
      }

      final response = await http.get(
        Uri.parse(
          '$baseUrl/api/collections/farmers/$id',
        ),
        headers: await getHeaders(),
      );

      debugPrint(
        'FIND FARMER STATUS: ${response.statusCode}',
      );

      debugPrint(
        'FIND FARMER BODY: ${response.body}',
      );

      return _decodeResponse(response);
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
  // GET /api/collections/my
  // =========================================================

  static Future<Map<String, dynamic>>
      getMyCollections() async {
    try {
      final token = await getToken();

      // -----------------------------------------------------
      // NO TOKEN
      // -----------------------------------------------------

      if (token == null || token.isEmpty) {
        debugPrint(
          'GET MY COLLECTIONS: NO TOKEN FOUND',
        );

        return {
          'success': false,
          'message':
              'Authentication token required. Please login again.',
          'statusCode': 401,
        };
      }

      final url = Uri.parse(
        '$baseUrl/api/collections/my',
      );

      debugPrint(
        '======================================',
      );

      debugPrint(
        'GET MY COLLECTIONS',
      );

      debugPrint(
        'URL: $url',
      );

      final headers =
          await getHeaders();

      debugPrint(
        'AUTH HEADER: ${headers.containsKey('Authorization')}',
      );

      final response =
          await http.get(
        url,
        headers: headers,
      );

      debugPrint(
        'STATUS: ${response.statusCode}',
      );

      debugPrint(
        'BODY: ${response.body}',
      );

      // -----------------------------------------------------
      // TOKEN INVALID / EXPIRED
      // -----------------------------------------------------

      if (response.statusCode == 401) {
        debugPrint(
          'TOKEN REJECTED BY SERVER',
        );

        return {
          'success': false,
          'message':
              'Authentication expired. Please login again.',
          'statusCode': 401,
        };
      }

      return _decodeResponse(response);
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
      final token = await getToken();

      // -----------------------------------------------------
      // NO TOKEN
      // -----------------------------------------------------

      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'message':
              'Authentication token required. Please login again.',
          'statusCode': 401,
        };
      }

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

      final url = Uri.parse(
        '$baseUrl/api/collections',
      );

      final headers =
          await getHeaders();

      debugPrint(
        '======================================',
      );

      debugPrint(
        'CREATE COLLECTION',
      );

      debugPrint(
        'URL: $url',
      );

      debugPrint(
        'AUTH HEADER EXISTS: '
        '${headers.containsKey('Authorization')}',
      );

      debugPrint(
        'BODY: ${jsonEncode(body)}',
      );

      final response =
          await http.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );

      debugPrint(
        'STATUS: ${response.statusCode}',
      );

      debugPrint(
        'BODY: ${response.body}',
      );

      if (response.statusCode == 401) {
        return {
          'success': false,
          'message':
              'Authentication expired. Please login again.',
          'statusCode': 401,
        };
      }

      return _decodeResponse(response);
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
      if (response.body.isEmpty) {
        return {
          'success': false,
          'message':
              'Empty response from server.',
          'statusCode':
              response.statusCode,
        };
      }

      final decoded =
          jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is Map) {
        return Map<String, dynamic>.from(
          decoded,
        );
      }

      return {
        'success': false,
        'message':
            'Invalid server response.',
        'statusCode':
            response.statusCode,
      };
    } catch (error) {
      return {
        'success': false,
        'message':
            'Server returned an invalid response.',
        'statusCode':
            response.statusCode,
        'rawResponse':
            response.body,
      };
    }
  }
}