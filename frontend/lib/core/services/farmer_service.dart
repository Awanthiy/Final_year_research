import 'dart:convert';

import 'package:http/http.dart' as http;

import 'storage_service.dart';

class FarmerService {
  static const String baseUrl =
      "https://final-year-research-rust.vercel.app/api/farmers";

  // ==========================================================
  // ADVANCE REQUEST BASE URL
  // ==========================================================

  static const String advanceRequestBaseUrl =
      "https://final-year-research-rust.vercel.app/api/advance-requests";

  // ==========================================================
  // GET AUTH TOKEN
  // ==========================================================

  static Future<String?> _getToken() async {
    final token = await StorageService.getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    return token;
  }

  // ==========================================================
  // COMMON HEADERS
  // ==========================================================

  static Map<String, String> _headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ==========================================================
  // GET PROFILE
  // ==========================================================

  static Future<Map<String, dynamic>> getProfile() async {
    final token = await _getToken();

    if (token == null) {
      return {
        'success': false,
        'message': 'Not logged in',
      };
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: _headers(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return {
          'success': true,
          'profile': data['profile'] ?? {},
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
    final token = await _getToken();

    if (token == null) {
      return {
        'success': false,
        'message': 'Not logged in',
      };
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

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return {
          'success': true,
          'message':
              data['message'] ??
              'Profile updated successfully',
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

  static Future<Map<String, dynamic>> getPassbook() async {
    final token = await _getToken();

    if (token == null) {
      return {
        'success': false,
        'message': 'Not logged in',
      };
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/passbook'),
        headers: _headers(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return {
          'success': true,
          'summary': data['summary'] ?? {},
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

  static Future<Map<String, dynamic>> getCollections() async {
    final token = await _getToken();

    if (token == null) {
      return {
        'success': false,
        'message': 'Not logged in',
      };
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/collections'),
        headers: _headers(token),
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

  // ==========================================================
  // GET FARMER EARNINGS
  // ==========================================================
  //
  // Backend response:
  //
  // {
  //   success: true,
  //   summary: {...},
  //   collections: [...],
  //   monthly_earnings: [...]
  // }
  //
  // monthly_earnings is used by EarningsScreen
  // for the month-by-month line chart.
  // ==========================================================

  static Future<Map<String, dynamic>> getEarnings() async {
    final token = await _getToken();

    if (token == null) {
      return {
        'success': false,
        'message': 'Not logged in',
      };
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/earnings'),
        headers: _headers(token),
      );

      dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = {};
      }

      final data =
          decoded is Map<String, dynamic>
              ? decoded
              : <String, dynamic>{};

      if (response.statusCode == 200 &&
          data['success'] == true) {
        return {
          'success': true,

          // --------------------------------------------------
          // SUMMARY
          // --------------------------------------------------

          'summary':
              data['summary'] ?? {},

          // --------------------------------------------------
          // COLLECTIONS
          // --------------------------------------------------

          'collections':
              data['collections'] ?? [],

          // --------------------------------------------------
          // MONTHLY EARNINGS
          // --------------------------------------------------

          'monthly_earnings':
              data['monthly_earnings'] ?? [],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Failed to load earnings',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Could not connect to server',
      };
    }
  }

  // ==========================================================
  // GET HOME DASHBOARD
  //
  // Uses existing collections endpoint.
  // No new backend endpoint required.
  // ==========================================================

  static Future<Map<String, dynamic>> getHomeDashboard() async {
    final result = await getCollections();

    if (result['success'] != true) {
      return {
        'success': false,
        'message':
            result['message'] ??
            'Failed to load dashboard',
      };
    }

    final rawCollections =
        result['collections'] ?? [];

    final collections =
        rawCollections is List
            ? rawCollections
            : [];

    final now = DateTime.now();

    double todayWeight = 0;
    double todayEarnings = 0;

    double monthWeight = 0;
    double monthEarnings = 0;

    double paidAmount = 0;
    double pendingAmount = 0;

    int monthCollectionDays = 0;

    final Set<String> collectionDates = {};

    for (final raw in collections) {
      if (raw is! Map) {
        continue;
      }

      final collection =
          Map<String, dynamic>.from(raw);

      final dateValue =
          collection['collection_date'];

      final date =
          _parseDate(dateValue);

      if (date == null) {
        continue;
      }

      final weight = _number(
        collection['net_weight'] ??
            collection['gross_weight'],
      );

      final earnings = _number(
        collection['estimated_value'] ??
            collection['total_earnings'] ??
            collection['net_amount'] ??
            collection['amount'],
      );

      final paymentStatus =
          collection['payment_status']
                  ?.toString()
                  .toLowerCase() ??
              '';

      // ======================================================
      // TODAY
      // ======================================================

      final isToday =
          date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;

      if (isToday) {
        todayWeight += weight;
        todayEarnings += earnings;
      }

      // ======================================================
      // CURRENT MONTH
      // ======================================================

      final isCurrentMonth =
          date.year == now.year &&
          date.month == now.month;

      if (isCurrentMonth) {
        monthWeight += weight;
        monthEarnings += earnings;

        collectionDates.add(
          '${date.year}-${date.month}-${date.day}',
        );

        // ====================================================
        // PAYMENT STATUS
        // ====================================================

        final isPaid =
            paymentStatus == 'paid' ||
            paymentStatus == 'completed' ||
            paymentStatus == 'settled';

        final isPending =
            paymentStatus == 'pending' ||
            paymentStatus == 'unpaid' ||
            paymentStatus == 'not_paid' ||
            paymentStatus == 'processing';

        if (isPaid) {
          paidAmount += earnings;
        } else if (isPending) {
          pendingAmount += earnings;
        } else {
          pendingAmount += earnings;
        }
      }
    }

    monthCollectionDays =
        collectionDates.length;

    return {
      'success': true,

      // ======================================================
      // TODAY
      // ======================================================

      'today': {
        'weight': todayWeight,
        'earnings': todayEarnings,
      },

      // ======================================================
      // CURRENT MONTH
      // ======================================================

      'month': {
        'weight': monthWeight,
        'earnings': monthEarnings,
        'payments': paidAmount,
        'pending': pendingAmount,
        'collection_days':
            monthCollectionDays,
      },

      // ======================================================
      // COLLECTIONS
      // ======================================================

      'collections': collections,
    };
  }

  // ==========================================================
  // CREATE ADVANCE REQUEST
  // ==========================================================

  static Future<Map<String, dynamic>>
      createAdvanceRequest({
    required double amount,
    required String reason,
    String? note,
  }) async {
    final token = await _getToken();

    if (token == null) {
      return {
        'success': false,
        'message': 'Not logged in',
      };
    }

    try {
      final response = await http.post(
        Uri.parse(
          advanceRequestBaseUrl,
        ),
        headers: _headers(token),
        body: jsonEncode({
          'amount': amount,
          'reason': reason,
          'note':
              note?.trim().isEmpty == true
                  ? null
                  : note?.trim(),
        }),
      );

      dynamic decoded;

      try {
        decoded =
            jsonDecode(response.body);
      } catch (_) {
        decoded = {};
      }

      final data =
          decoded is Map<String, dynamic>
              ? decoded
              : <String, dynamic>{};

      if ((response.statusCode == 200 ||
              response.statusCode == 201) &&
          data['success'] == true) {
        return {
          'success': true,
          'message':
              data['message'] ??
              'Advance request submitted successfully',
          'request':
              data['request'] ?? {},
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ??
            'Failed to submit advance request',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Could not connect to server',
      };
    }
  }

  // ==========================================================
  // NUMBER HELPER
  // ==========================================================

  static double _number(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString(),
        ) ??
        0;
  }

  // ==========================================================
  // DATE HELPER
  // ==========================================================

  static DateTime? _parseDate(dynamic value) {
    if (value == null) {
      return null;
    }

    final raw =
        value.toString().trim();

    if (raw.isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(raw);
    } catch (_) {
      return null;
    }
  }
}