import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/services/storage_service.dart';

class FarmerNotificationsScreen extends StatefulWidget {
  const FarmerNotificationsScreen({super.key});

  @override
  State<FarmerNotificationsScreen> createState() =>
      _FarmerNotificationsScreenState();
}

class _FarmerNotificationsScreenState
    extends State<FarmerNotificationsScreen> {
  // =========================================================
  // COLORS
  // =========================================================

  static const Color primaryGreen = Color(0xFF0B6B2D);
  static const Color lightGreen = Color(0xFFEAF5EE);
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF252B28);
  static const Color textGrey = Color(0xFF667085);
  static const Color borderColor = Color(0xFFE7ECE8);

  // =========================================================
  // API BASE URL
  // =========================================================

  String get _baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }

    return 'http://localhost:5000';
  }

  String get _notificationsUrl =>
      '$_baseUrl/api/farmer-notifications';

  // =========================================================
  // STATE
  // =========================================================

  List<_FarmerNotification> _notifications = [];

  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _isMarkingAll = false;

  String? _errorMessage;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  // =========================================================
  // GET TOKEN
  // =========================================================

  Future<String?> _getToken() async {
    try {
      return await StorageService.getToken();
    } catch (e) {
      debugPrint('Token error: $e');
      return null;
    }
  }

  // =========================================================
  // LOAD NOTIFICATIONS
  // =========================================================

  Future<void> _loadNotifications({
    bool refresh = false,
  }) async {
    if (refresh) {
      setState(() {
        _isRefreshing = true;
      });
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final token = await _getToken();

      if (token == null || token.isEmpty) {
        throw Exception(
          'Authentication token not found.',
        );
      }

      final response = await http.get(
        Uri.parse(_notificationsUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint(
        'Farmer notifications status: ${response.statusCode}',
      );

      debugPrint(
        'Farmer notifications response: ${response.body}',
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        final List<dynamic> data =
            decoded['notifications'] ?? [];

        final notifications = data
            .map(
              (item) => _FarmerNotification.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList();

        if (!mounted) return;

        setState(() {
          _notifications = notifications;
          _errorMessage = null;
        });
      } else if (response.statusCode == 401) {
        throw Exception(
          'Your session has expired. Please login again.',
        );
      } else {
        String message =
            'Failed to load notifications.';

        try {
          final body = jsonDecode(response.body);

          if (body['message'] != null) {
            message = body['message'].toString();
          }
        } catch (_) {}

        throw Exception(message);
      }
    } catch (e) {
      debugPrint(
        'Load farmer notifications error: $e',
      );

      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst(
              'Exception: ',
              '',
            );
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isRefreshing = false;
      });
    }
  }

  // =========================================================
  // MARK ONE AS READ
  // =========================================================

  Future<void> _markAsRead(
    _FarmerNotification notification,
  ) async {
    if (notification.isRead) return;

    final token = await _getToken();

    if (token == null || token.isEmpty) {
      return;
    }

    // Update UI immediately
    setState(() {
      final index = _notifications.indexWhere(
        (item) => item.id == notification.id,
      );

      if (index != -1) {
        _notifications[index] =
            _notifications[index].copyWith(
          isRead: true,
        );
      }
    });

    try {
      final response = await http.patch(
        Uri.parse(
          '$_notificationsUrl/${notification.id}/read',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint(
        'Mark notification read: ${response.statusCode}',
      );

      if (response.statusCode != 200) {
        // Restore if API failed
        if (!mounted) return;

        setState(() {
          final index = _notifications.indexWhere(
            (item) => item.id == notification.id,
          );

          if (index != -1) {
            _notifications[index] =
                _notifications[index].copyWith(
              isRead: false,
            );
          }
        });

        _showSnackBar(
          'Could not mark notification as read.',
          isError: true,
        );
      }
    } catch (e) {
      debugPrint(
        'Mark notification read error: $e',
      );

      if (!mounted) return;

      setState(() {
        final index = _notifications.indexWhere(
          (item) => item.id == notification.id,
        );

        if (index != -1) {
          _notifications[index] =
              _notifications[index].copyWith(
            isRead: false,
          );
        }
      });
    }
  }

  // =========================================================
  // MARK ALL AS READ
  // =========================================================

  Future<void> _markAllAsRead() async {
    if (_unreadCount == 0 || _isMarkingAll) {
      return;
    }

    final token = await _getToken();

    if (token == null || token.isEmpty) {
      _showSnackBar(
        'Authentication token not found.',
        isError: true,
      );
      return;
    }

    setState(() {
      _isMarkingAll = true;
    });

    try {
      final response = await http.patch(
        Uri.parse(
          '$_notificationsUrl/read-all',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint(
        'Mark all notifications read: '
        '${response.statusCode}',
      );

      if (response.statusCode == 200) {
        if (!mounted) return;

        setState(() {
          _notifications = _notifications
              .map(
                (notification) =>
                    notification.copyWith(
                  isRead: true,
                ),
              )
              .toList();
        });

        _showSnackBar(
          'All notifications marked as read.',
        );
      } else {
        String message =
            'Could not mark all notifications as read.';

        try {
          final body = jsonDecode(response.body);

          if (body['message'] != null) {
            message = body['message'].toString();
          }
        } catch (_) {}

        _showSnackBar(
          message,
          isError: true,
        );
      }
    } catch (e) {
      debugPrint(
        'Mark all notifications error: $e',
      );

      if (mounted) {
        _showSnackBar(
          'Something went wrong. Please try again.',
          isError: true,
        );
      }
    } finally {
      if (!mounted) return;

      setState(() {
        _isMarkingAll = false;
      });
    }
  }

  // =========================================================
  // SNACKBAR
  // =========================================================

  void _showSnackBar(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor:
              isError ? Colors.red.shade700 : primaryGreen,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  // =========================================================
  // UNREAD COUNT
  // =========================================================

  int get _unreadCount {
    return _notifications
        .where((notification) => !notification.isRead)
        .length;
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return Container(
      height: 56,
      width: double.infinity,
      color: primaryGreen,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Notifications',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ),

          // Unread count
          if (_unreadCount > 0)
            Container(
              margin: const EdgeInsets.only(
                right: 10,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$_unreadCount new',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          // Refresh
          SizedBox(
            width: 34,
            height: 34,
            child: _isRefreshing
                ? const Padding(
                    padding: EdgeInsets.all(9),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  )
                : IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: 'Refresh',
                    onPressed: () {
                      _loadNotifications(
                        refresh: true,
                      );
                    },
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
          ),

          // Mark all
          if (_unreadCount > 0)
            SizedBox(
              width: 34,
              height: 34,
              child: _isMarkingAll
                  ? const Padding(
                      padding: EdgeInsets.all(9),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    )
                  : IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Mark all as read',
                      onPressed: _markAllAsRead,
                      icon: const Icon(
                        Icons.done_all_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  // =========================================================
  // BODY
  // =========================================================

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor:
              AlwaysStoppedAnimation<Color>(
            primaryGreen,
          ),
        ),
      );
    }

    if (_errorMessage != null &&
        _notifications.isEmpty) {
      return _buildErrorState();
    }

    if (_notifications.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: () {
        return _loadNotifications(
          refresh: true,
        );
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          14,
          14,
          14,
          24,
        ),
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final notification =
              _notifications[index];

          return _buildNotificationCard(
            notification,
          );
        },
      ),
    );
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                color: Colors.red.shade400,
                size: 30,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Couldn’t load notifications',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textDark,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              _errorMessage ??
                  'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textGrey,
                fontSize: 12.5,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 18),

            ElevatedButton.icon(
              onPressed: () {
                _loadNotifications();
              },
              icon: const Icon(
                Icons.refresh_rounded,
                size: 17,
              ),
              label: const Text(
                'Try Again',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: () {
        return _loadNotifications(
          refresh: true,
        );
      },
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height:
                MediaQuery.of(context).size.height *
                    0.28,
          ),

          Center(
            child: Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: lightGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: primaryGreen,
                size: 34,
              ),
            ),
          ),

          const SizedBox(height: 18),

          const Center(
            child: Text(
              'No notifications yet',
              style: TextStyle(
                color: textDark,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const SizedBox(height: 7),

          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 45,
            ),
            child: Text(
              'You’ll see collection updates, '
              'advance updates and other important '
              'messages here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textGrey,
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // NOTIFICATION CARD
  // =========================================================

  Widget _buildNotificationCard(
    _FarmerNotification notification,
  ) {
    final bool unread = !notification.isRead;

    return GestureDetector(
      onTap: () {
        _markAsRead(notification);
      },
      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 180,
        ),
        margin: const EdgeInsets.only(
          bottom: 10,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: unread
              ? const Color(0xFFF0F8F3)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: unread
                ? const Color(0xFFD5E9DA)
                : borderColor,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                unread ? 0.025 : 0.018,
              ),
              blurRadius: 7,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            _buildNotificationIcon(
              notification.type,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            color: textDark,
                            fontSize: 13.5,
                            fontWeight: unread
                                ? FontWeight.w700
                                : FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ),

                      if (unread)
                        Container(
                          width: 7,
                          height: 7,
                          margin:
                              const EdgeInsets.only(
                            top: 4,
                            left: 7,
                          ),
                          decoration:
                              const BoxDecoration(
                            color: primaryGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Text(
                    notification.message,
                    style: const TextStyle(
                      color: textGrey,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 13,
                        color: Color(0xFF98A19B),
                      ),

                      const SizedBox(width: 4),

                      Text(
                        _formatTime(
                          notification.createdAt,
                        ),
                        style: const TextStyle(
                          color: Color(0xFF8A938D),
                          fontSize: 10.5,
                          fontWeight:
                              FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // NOTIFICATION ICON
  // =========================================================

  Widget _buildNotificationIcon(
    String type,
  ) {
    IconData icon;
    Color iconColor;
    Color backgroundColor;

    switch (type.toLowerCase()) {
      case 'collection_approved':
        icon = Icons.check_circle_outline_rounded;
        iconColor = const Color(0xFF16803C);
        backgroundColor = const Color(0xFFE3F3E8);
        break;

      case 'collection_rejected':
        icon = Icons.cancel_outlined;
        iconColor = const Color(0xFFD64545);
        backgroundColor = const Color(0xFFFBEAEA);
        break;

      case 'advance_request':
        icon = Icons.request_quote_outlined;
        iconColor = const Color(0xFF8A5A00);
        backgroundColor = const Color(0xFFFFF4DC);
        break;

      case 'advance_request_approved':
        icon = Icons.account_balance_wallet_outlined;
        iconColor = const Color(0xFF16803C);
        backgroundColor = const Color(0xFFE3F3E8);
        break;

      case 'advance_request_rejected':
        icon = Icons.money_off_csred_outlined;
        iconColor = const Color(0xFFD64545);
        backgroundColor = const Color(0xFFFBEAEA);
        break;

      case 'payment':
      case 'payment_received':
        icon = Icons.payments_outlined;
        iconColor = const Color(0xFF1769AA);
        backgroundColor = const Color(0xFFE8F2FB);
        break;

      case 'collection':
        icon = Icons.local_shipping_outlined;
        iconColor = primaryGreen;
        backgroundColor = lightGreen;
        break;

      case 'verified':
      case 'farmer_verified':
        icon = Icons.verified_outlined;
        iconColor = const Color(0xFF1769AA);
        backgroundColor = const Color(0xFFE8F2FB);
        break;

      case 'rejected':
        icon = Icons.error_outline_rounded;
        iconColor = const Color(0xFFD64545);
        backgroundColor = const Color(0xFFFBEAEA);
        break;

      default:
        icon = Icons.notifications_none_rounded;
        iconColor = primaryGreen;
        backgroundColor = lightGreen;
    }

    return Container(
      width: 43,
      height: 43,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: iconColor,
        size: 22,
      ),
    );
  }

  // =========================================================
  // TIME FORMATTER
  // =========================================================

  String _formatTime(
    DateTime? dateTime,
  ) {
    if (dateTime == null) {
      return '';
    }

    final now = DateTime.now();

    final difference = now.difference(
      dateTime,
    );

    if (difference.isNegative) {
      return 'Just now';
    }

    if (difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;

      return '$minutes '
          '${minutes == 1 ? 'min' : 'mins'} ago';
    }

    if (difference.inHours < 24) {
      final hours = difference.inHours;

      return '$hours '
          '${hours == 1 ? 'hour' : 'hours'} ago';
    }

    final yesterday = DateTime(
      now.year,
      now.month,
      now.day - 1,
    );

    final notificationDay = DateTime(
      dateTime.year,
      dateTime.month,
      dateTime.day,
    );

    if (notificationDay == yesterday) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    final day = dateTime.day
        .toString()
        .padLeft(2, '0');

    final month = dateTime.month
        .toString()
        .padLeft(2, '0');

    return '$day/$month/${dateTime.year}';
  }
}

// =========================================================
// NOTIFICATION MODEL
// =========================================================

class _FarmerNotification {
  final int id;
  final int farmerId;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime? createdAt;

  const _FarmerNotification({
    required this.id,
    required this.farmerId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  // =========================================================
  // FROM JSON
  // =========================================================

  factory _FarmerNotification.fromJson(
    Map<String, dynamic> json,
  ) {
    return _FarmerNotification(
      id: _parseInt(json['id']),
      farmerId: _parseInt(json['farmer_id']),
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      type: json['type']?.toString() ?? 'notice',
      isRead: _parseBool(
        json['is_read'],
      ),
      createdAt: _parseDateTime(
        json['created_at'],
      ),
    );
  }

  // =========================================================
  // COPY WITH
  // =========================================================

  _FarmerNotification copyWith({
    int? id,
    int? farmerId,
    String? title,
    String? message,
    String? type,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return _FarmerNotification(
      id: id ?? this.id,
      farmerId: farmerId ?? this.farmerId,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // =========================================================
  // HELPERS
  // =========================================================

  static int _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(
          value?.toString() ?? '',
        ) ??
        0;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    if (value is int) {
      return value == 1;
    }

    final stringValue =
        value?.toString().toLowerCase();

    return stringValue == '1' ||
        stringValue == 'true';
  }

  static DateTime? _parseDateTime(
    dynamic value,
  ) {
    if (value == null) {
      return null;
    }

    final raw = value.toString().trim();

    if (raw.isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(raw).toLocal();
    } catch (_) {
      return null;
    }
  }
}