import 'dart:convert';

import 'package:http/http.dart' as http;

class FarmerNotificationService {
  FarmerNotificationService({
    required this.baseUrl,
    required this.token,
  });

  final String baseUrl;
  final String token;

  String get _baseUrl =>
      baseUrl.replaceFirst(RegExp(r'/+$'), '');

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer ${token.trim()}',
      };

  Future<List<Map<String, dynamic>>> getNotifications() async {
    final url = Uri.parse(
      '$_baseUrl/farmer-notifications',
    );

    print('======================================');
    print('FARMER NOTIFICATION GET');
    print('URL: $url');
    print('TOKEN EXISTS: ${token.trim().isNotEmpty}');
    print('TOKEN LENGTH: ${token.trim().length}');
    print('======================================');

    try {
      final response = await http
          .get(
            url,
            headers: _headers,
          )
          .timeout(
            const Duration(seconds: 15),
          );

      print('NOTIFICATION STATUS: ${response.statusCode}');
      print('NOTIFICATION RESPONSE: ${response.body}');
      print('======================================');

      if (response.statusCode == 401) {
        throw Exception(
          'Authentication failed. Please login again.',
        );
      }

      if (response.statusCode == 403) {
        throw Exception(
          'You are not authorized to view notifications.',
        );
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Server error ${response.statusCode}',
        );
      }

      if (response.body.trim().isEmpty) {
        throw Exception(
          'Server returned an empty response.',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception(
          'Invalid notification response from server.',
        );
      }

      if (decoded['success'] == false) {
        throw Exception(
          decoded['message']?.toString() ??
              'Failed to load notifications.',
        );
      }

      final dynamic notificationData =
          decoded['notifications'];

      if (notificationData == null) {
        return [];
      }

      if (notificationData is! List) {
        throw Exception(
          'Invalid notifications data received from server.',
        );
      }

      final List<Map<String, dynamic>> notifications = [];

      for (final item in notificationData) {
        if (item is Map) {
          notifications.add(
            Map<String, dynamic>.from(item),
          );
        }
      }

      print(
        'NOTIFICATIONS PARSED: ${notifications.length}',
      );

      return notifications;
    } catch (e) {
      print('======================================');
      print('NOTIFICATION GET ERROR');
      print(e);
      print('======================================');

      rethrow;
    }
  }

  Future<void> markAsRead(
    int notificationId,
  ) async {
    final url = Uri.parse(
      '$_baseUrl/farmer-notifications/$notificationId/read',
    );

    print('MARK NOTIFICATION READ');
    print('URL: $url');

    final response = await http
        .patch(
          url,
          headers: _headers,
        )
        .timeout(
          const Duration(seconds: 15),
        );

    print(
      'MARK READ STATUS: ${response.statusCode}',
    );
    print(
      'MARK READ RESPONSE: ${response.body}',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        'Failed to mark notification as read.',
      );
    }
  }

  Future<void> markAllAsRead() async {
    final url = Uri.parse(
      '$_baseUrl/farmer-notifications/read-all',
    );

    print('MARK ALL NOTIFICATIONS READ');
    print('URL: $url');

    final response = await http
        .patch(
          url,
          headers: _headers,
        )
        .timeout(
          const Duration(seconds: 15),
        );

    print(
      'MARK ALL READ STATUS: ${response.statusCode}',
    );
    print(
      'MARK ALL READ RESPONSE: ${response.body}',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        'Failed to mark all notifications as read.',
      );
    }
  }
}