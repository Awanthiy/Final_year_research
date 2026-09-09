import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'collector_storage_service.dart';

class CollectorAuthService {
  // ==========================================================
  // BASE URL
  // ==========================================================

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000';
    }

    if (
      defaultTargetPlatform ==
      TargetPlatform.android
    ) {
      return 'http://10.0.2.2:5000';
    }

    return 'http://localhost:5000';
  }

  // ==========================================================
  // SAFE JSON DECODER
  // ==========================================================

  static Map<String, dynamic> _parseResponse(
    http.Response response,
  ) {
    try {
      final body =
          response.body.trim();

      if (body.isEmpty) {
        return {
          'success': false,
          'message':
              'Empty response from server.',
        };
      }

      final decoded =
          jsonDecode(body);

      if (
        decoded
        is Map<String, dynamic>
      ) {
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
      };
    } catch (error) {
      debugPrint(
        'JSON PARSE ERROR: $error',
      );

      debugPrint(
        'RAW RESPONSE: ${response.body}',
      );

      return {
        'success': false,
        'message':
            response.statusCode == 404
                ? 'Authentication endpoint was not found on the server.'
                : 'Invalid response from server.',
      };
    }
  }

  // ==========================================================
  // PASSWORD LOGIN
  // ==========================================================

  static Future<
      Map<String, dynamic>>
    loginWithPassword({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final url =
          Uri.parse(
        '$baseUrl/api/collector-auth/login',
      );

      debugPrint(
        '======================================',
      );

      debugPrint(
        'COLLECTOR LOGIN',
      );

      debugPrint(
        'URL: $url',
      );

      debugPrint(
        'PHONE: $phoneNumber',
      );

      final response =
          await http.post(
        url,
        headers: {
          'Content-Type':
              'application/json',
          'Accept':
              'application/json',
        },
        body: jsonEncode({
          'phone_number':
              phoneNumber.trim(),
          'password':
              password,
        }),
      );

      debugPrint(
        'STATUS: ${response.statusCode}',
      );

      debugPrint(
        'BODY: ${response.body}',
      );

      return _parseResponse(
        response,
      );
    } catch (error) {
      debugPrint(
        'COLLECTOR LOGIN ERROR: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to the server.',
        'error':
            error.toString(),
      };
    }
  }

  // ==========================================================
  // SEND LOGIN OTP
  // ==========================================================

  static Future<
      Map<String, dynamic>>
    sendLoginOtp({
    required String phoneNumber,
  }) async {
    try {
      final url =
          Uri.parse(
        '$baseUrl/api/collector-auth/login/otp/send',
      );

      debugPrint(
        '======================================',
      );

      debugPrint(
        'COLLECTOR LOGIN OTP - SEND',
      );

      debugPrint(
        'URL: $url',
      );

      debugPrint(
        'PHONE: $phoneNumber',
      );

      final response =
          await http.post(
        url,
        headers: {
          'Content-Type':
              'application/json',
          'Accept':
              'application/json',
        },
        body: jsonEncode({
          'phone_number':
              phoneNumber.trim(),
        }),
      );

      debugPrint(
        'OTP SEND STATUS: ${response.statusCode}',
      );

      debugPrint(
        'OTP SEND BODY: ${response.body}',
      );

      final data =
          _parseResponse(
        response,
      );

      if (
        response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true
      ) {
        return {
          'success': true,
          'message':
              data['message'] ??
              'OTP sent successfully.',
          'expires_in':
              data['expires_in'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Failed to send OTP.',
      };
    } catch (error) {
      debugPrint(
        'COLLECTOR SEND OTP ERROR: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to the server.',
        'error':
            error.toString(),
      };
    }
  }

  // ==========================================================
  // VERIFY LOGIN OTP
  // ==========================================================

  static Future<
      Map<String, dynamic>>
    verifyLoginOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    try {
      final url =
          Uri.parse(
        '$baseUrl/api/collector-auth/login/otp/verify',
      );

      debugPrint(
        '======================================',
      );

      debugPrint(
        'COLLECTOR LOGIN OTP - VERIFY',
      );

      debugPrint(
        'URL: $url',
      );

      debugPrint(
        'PHONE: $phoneNumber',
      );

      debugPrint(
        'OTP: $otp',
      );

      final response =
          await http.post(
        url,
        headers: {
          'Content-Type':
              'application/json',
          'Accept':
              'application/json',
        },
        body: jsonEncode({
          'phone_number':
              phoneNumber.trim(),
          'otp':
              otp.trim(),
        }),
      );

      debugPrint(
        'OTP VERIFY STATUS: ${response.statusCode}',
      );

      debugPrint(
        'OTP VERIFY BODY: ${response.body}',
      );

      final data =
          _parseResponse(
        response,
      );

      if (
        response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true
      ) {
        return {
          'success': true,
          'message':
              data['message'] ??
              'OTP login successful.',
          'token':
              data['token'],
          'collector':
              data['collector'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Invalid OTP.',
      };
    } catch (error) {
      debugPrint(
        'COLLECTOR VERIFY OTP ERROR: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to the server.',
        'error':
            error.toString(),
      };
    }
  }

  // ==========================================================
  // CHANGE PASSWORD
  // ==========================================================

  static Future<
      Map<String, dynamic>>
    changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final token =
          await CollectorStorageService
              .getToken();

      if (
        token == null ||
        token.isEmpty
      ) {
        return {
          'success': false,
          'message':
              'Collector session not found. Please login again.',
        };
      }

      final url =
          Uri.parse(
        '$baseUrl/api/collector-auth/change-password',
      );

      final response =
          await http.put(
        url,
        headers: {
          'Content-Type':
              'application/json',
          'Accept':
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

      debugPrint(
        'CHANGE PASSWORD STATUS: ${response.statusCode}',
      );

      debugPrint(
        'CHANGE PASSWORD BODY: ${response.body}',
      );

      return _parseResponse(
        response,
      );
    } catch (error) {
      debugPrint(
        'CHANGE PASSWORD ERROR: $error',
      );

      return {
        'success': false,
        'message':
            'Unable to connect to the server.',
        'error':
            error.toString(),
      };
    }
  }
}