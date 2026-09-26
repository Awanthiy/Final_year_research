import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl =
      "https://final-year-research-rust.vercel.app/api/auth";

  // ==========================================================
  // LOGIN WITH PASSWORD
  // ==========================================================

  static Future<Map<String, dynamic>>
      loginWithPassword({
    required String phoneNumber,
    required String password,
  }) async {
    final url =
        Uri.parse('$baseUrl/login/password');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'phone_number':
              phoneNumber.trim(),
          'password':
              password,
        }),
      );

      final data =
          jsonDecode(response.body);

      if (
        response.statusCode == 200 &&
        data['success'] == true
      ) {
        return {
          'success': true,
          'token': data['token'],
          'farmer': data['farmer'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
                'Login failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Could not connect to server. Check your connection.',
      };
    }
  }

  // ==========================================================
  // LOGIN WITH OTP
  // SEND OTP
  // ==========================================================

  static Future<Map<String, dynamic>>
      sendLoginOtp({
    required String phoneNumber,
  }) async {
    final url =
        Uri.parse(
      '$baseUrl/login/otp/send',
    );

    try {
      final response =
          await http.post(
        url,
        headers: {
          'Content-Type':
              'application/json',
        },
        body: jsonEncode({
          'phone_number':
              phoneNumber.trim(),
        }),
      );

      final data =
          jsonDecode(response.body);

      if (
        response.statusCode == 200 &&
        data['success'] == true
      ) {
        return {
          'success': true,
          'message':
              data['message'] ??
                  'OTP sent successfully',
          'expires_in':
              data['expires_in'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
                'Failed to send OTP',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Could not connect to server. Check your connection.',
      };
    }
  }

  // ==========================================================
  // LOGIN WITH OTP
  // VERIFY OTP
  // ==========================================================

  static Future<Map<String, dynamic>>
      verifyLoginOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    final url =
        Uri.parse(
      '$baseUrl/login/otp/verify',
    );

    try {
      final response =
          await http.post(
        url,
        headers: {
          'Content-Type':
              'application/json',
        },
        body: jsonEncode({
          'phone_number':
              phoneNumber.trim(),
          'otp':
              otp.trim(),
        }),
      );

      final data =
          jsonDecode(response.body);

      if (
        response.statusCode == 200 &&
        data['success'] == true
      ) {
        return {
          'success': true,
          'message':
              data['message'] ??
                  'OTP login successful',
          'token':
              data['token'],
          'farmer':
              data['farmer'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
                'Invalid OTP',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Could not connect to server. Check your connection.',
      };
    }
  }

  // ==========================================================
  // REGISTER
  // ==========================================================

  static Future<Map<String, dynamic>>
      register({
    required String fullName,
    required String nicNumber,
    required String phoneNumber,
    required String password,
    String? district,
  }) async {
    final url =
        Uri.parse(
      '$baseUrl/register',
    );

    try {
      final response =
          await http.post(
        url,
        headers: {
          'Content-Type':
              'application/json',
        },
        body: jsonEncode({
          'full_name':
              fullName,
          'nic_number':
              nicNumber,
          'phone_number':
              phoneNumber,
          'password':
              password,
          'district':
              district,
        }),
      );

      final data =
          jsonDecode(response.body);

      if (
        response.statusCode == 201 &&
        data['success'] == true
      ) {
        return {
          'success': true,
          'farmer':
              data['farmer'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
                'Registration failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Could not connect to server. Check your connection.',
      };
    }
  }

  // ==========================================================
  // FORGOT PASSWORD
  // SEND OTP
  // ==========================================================

  static Future<Map<String, dynamic>>
      sendForgotPasswordOtp({
    required String phoneNumber,
  }) async {
    final url =
        Uri.parse(
      '$baseUrl/forgot-password/send-otp',
    );

    try {
      final response =
          await http.post(
        url,
        headers: {
          'Content-Type':
              'application/json',
        },
        body: jsonEncode({
          'phone_number':
              phoneNumber.trim(),
        }),
      );

      final data =
          jsonDecode(response.body);

      if (
        response.statusCode == 200 &&
        data['success'] == true
      ) {
        return {
          'success': true,
          'message':
              data['message'] ??
                  'OTP sent successfully',
          'expires_in':
              data['expires_in'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
                'Failed to send OTP',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Could not connect to server. Check your connection.',
      };
    }
  }

  // ==========================================================
  // FORGOT PASSWORD
  // VERIFY OTP
  // ==========================================================

  static Future<Map<String, dynamic>>
      verifyForgotPasswordOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    final url =
        Uri.parse(
      '$baseUrl/forgot-password/verify-otp',
    );

    try {
      final response =
          await http.post(
        url,
        headers: {
          'Content-Type':
              'application/json',
        },
        body: jsonEncode({
          'phone_number':
              phoneNumber.trim(),
          'otp':
              otp.trim(),
        }),
      );

      final data =
          jsonDecode(response.body);

      if (
        response.statusCode == 200 &&
        data['success'] == true
      ) {
        final dynamic token =
            data['reset_token'];

        if (
          token == null ||
          token
              .toString()
              .trim()
              .isEmpty
        ) {
          return {
            'success': false,
            'message':
                'Reset session could not be created. Please request a new OTP.',
          };
        }

        return {
          'success': true,
          'message':
              data['message'] ??
                  'OTP verified successfully',
          'reset_token':
              token.toString(),
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
                'Invalid OTP',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Could not connect to server. Check your connection.',
      };
    }
  }

  // ==========================================================
  // FORGOT PASSWORD
  // RESET PASSWORD
  // ==========================================================

  static Future<Map<String, dynamic>>
      resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final url =
        Uri.parse(
      '$baseUrl/forgot-password/reset',
    );

    try {
      final response =
          await http.post(
        url,
        headers: {
          'Content-Type':
              'application/json',
        },
        body: jsonEncode({
          'reset_token':
              resetToken.trim(),
          'new_password':
              newPassword,
          'confirm_password':
              confirmPassword,
        }),
      );

      final data =
          jsonDecode(response.body);

      if (
        response.statusCode == 200 &&
        data['success'] == true
      ) {
        return {
          'success': true,
          'message':
              data['message'] ??
                  'Password reset successfully',
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
                'Failed to reset password',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Could not connect to server. Check your connection.',
      };
    }
  }
}