import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/services/collector_storage_service.dart';
import '../../../core/services/language_service.dart';

// ===========================================================
// COLLECTOR NOTIFICATIONS SCREEN
// Backend Connected Version
// ===========================================================

class CollectorNotificationsScreen extends StatefulWidget {
  const CollectorNotificationsScreen({
    super.key,
  });

  @override
  State<CollectorNotificationsScreen> createState() =>
      _CollectorNotificationsScreenState();
}

class _CollectorNotificationsScreenState
    extends State<CollectorNotificationsScreen> {
  // =========================================================
  // COLORS
  // =========================================================

  static const Color primaryGreen = Color(0xFF0B6B2D);
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF252B28);
  static const Color textGrey = Color(0xFF667085);
  static const Color borderColor = Color(0xFFE7ECE8);

  // =========================================================
  // LANGUAGE SERVICE
  // =========================================================

  final LanguageService languageService =
      LanguageService.instance;

  // =========================================================
  // BASE URL
  // =========================================================

  static String get _baseUrl {
    if (kIsWeb) {
      return 'https://final-year-research-rust.vercel.app';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'https://final-year-research-rust.vercel.app';
    }

    return 'https://final-year-research-rust.vercel.app';
  }

  // =========================================================
  // NOTIFICATIONS API URL
  // =========================================================

  String get _notificationsUrl {
    return '$_baseUrl/api/notifications';
  }

  // =========================================================
  // STATE
  // =========================================================

  List<_NotificationItem> _notifications = [];

  bool _isLoading = true;
  bool _isRefreshing = false;

  String? _errorMessage;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    languageService.addListener(
      _onLanguageChanged,
    );

    _loadNotifications();
  }

  @override
  void dispose() {
    languageService.removeListener(
      _onLanguageChanged,
    );

    super.dispose();
  }

  void _onLanguageChanged() {
    if (!mounted) return;

    setState(() {});
  }

  // =========================================================
  // GET COLLECTOR TOKEN
  // =========================================================

  Future<String?> _getAuthToken() async {
    final token =
        await CollectorStorageService.getToken();

    debugPrint(
      'COLLECTOR NOTIFICATION TOKEN: '
      '${token == null ? "NULL" : "FOUND"}',
    );

    if (token == null || token.trim().isEmpty) {
      return null;
    }

    return token.trim();
  }

  // =========================================================
  // LOAD NOTIFICATIONS
  // =========================================================

  Future<void> _loadNotifications({
    bool refresh = false,
  }) async {
    if (refresh) {
      if (mounted) {
        setState(() {
          _isRefreshing = true;
          _errorMessage = null;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoading = true;
          _errorMessage = null;
        });
      }
    }

    try {
      final token = await _getAuthToken();

      if (token == null) {
        debugPrint(
          'NOTIFICATIONS ERROR: Collector session not found',
        );

        if (!mounted) return;

        setState(() {
          _isLoading = false;
          _isRefreshing = false;
          _errorMessage = languageService.isSinhala
              ? 'ගොවි එකතුකරන්නාගේ සැසිය සොයාගත නොහැක. කරුණාකර නැවත පිවිසෙන්න.'
              : 'Collector session not found. Please login again.';
        });

        return;
      }

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final url = Uri.parse(_notificationsUrl);

      debugPrint(
        'GET NOTIFICATIONS URL: $url',
      );

      final response = await http.get(
        url,
        headers: headers,
      );

      debugPrint(
        'GET NOTIFICATIONS STATUS: '
        '${response.statusCode}',
      );

      debugPrint(
        'GET NOTIFICATIONS BODY: '
        '${response.body}',
      );

      // =====================================================
      // SUCCESS
      // =====================================================

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is! Map) {
          throw Exception(
            languageService.isSinhala
                ? 'දැනුම්දීම් ප්‍රතිචාරය වලංගු නොවේ.'
                : 'Invalid notifications response',
          );
        }

        final data =
            Map<String, dynamic>.from(decoded);

        if (data['success'] == true) {
          final rawNotifications =
              data['notifications'] ?? [];

          if (rawNotifications is! List) {
            throw Exception(
              languageService.isSinhala
                  ? 'දැනුම්දීම් ලැයිස්තුව වලංගු නොවේ.'
                  : 'Invalid notifications list',
            );
          }

          final loadedNotifications =
              rawNotifications.map((item) {
            return _NotificationItem.fromJson(
              Map<String, dynamic>.from(item),
            );
          }).toList();

          if (!mounted) return;

          setState(() {
            _notifications =
                loadedNotifications;
            _isLoading = false;
            _isRefreshing = false;
            _errorMessage = null;
          });

          return;
        }

        throw Exception(
          data['message']?.toString() ??
              (languageService.isSinhala
                  ? 'දැනුම්දීම් ලබාගැනීමට නොහැක.'
                  : 'Failed to load notifications'),
        );
      }

      // =====================================================
      // UNAUTHORIZED
      // =====================================================

      if (response.statusCode == 401) {
        debugPrint(
          'NOTIFICATIONS: 401 Unauthorized',
        );

        if (!mounted) return;

        setState(() {
          _isLoading = false;
          _isRefreshing = false;
          _errorMessage = languageService.isSinhala
              ? 'ගොවි එකතුකරන්නාගේ සැසිය කල් ඉකුත් වී ඇත. කරුණාකර නැවත පිවිසෙන්න.'
              : 'Collector session expired. Please login again.';
        });

        return;
      }

      // =====================================================
      // NOT FOUND
      // =====================================================

      if (response.statusCode == 404) {
        debugPrint(
          'NOTIFICATIONS: API route not found',
        );

        if (!mounted) return;

        setState(() {
          _isLoading = false;
          _isRefreshing = false;
          _errorMessage = languageService.isSinhala
              ? 'දැනුම්දීම් API එක server එකේ සොයාගත නොහැක.'
              : 'Notification API was not found on the server.';
        });

        return;
      }

      throw Exception(
        languageService.isSinhala
            ? 'Server වෙතින් ${response.statusCode} දෝෂයක් ලැබුණි.'
            : 'Server returned ${response.statusCode}',
      );
    } catch (error) {
      debugPrint(
        'LOAD NOTIFICATIONS ERROR: $error',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage =
            error.toString().replaceFirst(
                  'Exception: ',
                  '',
                );
      });
    }
  }

  // =========================================================
  // MARK ONE AS READ
  // =========================================================

  Future<void> _markAsRead(
    int index,
  ) async {
    if (index < 0 ||
        index >= _notifications.length) {
      return;
    }

    final notification =
        _notifications[index];

    // Already read
    if (notification.isRead) {
      return;
    }

    // =======================================================
    // UI UPDATE IMMEDIATELY
    // =======================================================

    setState(() {
      notification.isRead = true;
    });

    // =======================================================
    // SAVE READ STATUS TO BACKEND
    // =======================================================

    try {
      final token = await _getAuthToken();

      if (token == null) {
        return;
      }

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
        'MARK READ STATUS: ${response.statusCode}',
      );

      debugPrint(
        'MARK READ BODY: ${response.body}',
      );

      // If backend fails, restore unread state.
      if (response.statusCode != 200) {
        if (!mounted) return;

        setState(() {
          notification.isRead = false;
        });
      }
    } catch (error) {
      debugPrint(
        'MARK READ ERROR: $error',
      );

      if (!mounted) return;

      setState(() {
        notification.isRead = false;
      });
    }
  }

  // =========================================================
  // MARK ALL AS READ
  // =========================================================

  Future<void> _markAllAsRead() async {
    if (_unreadCount == 0) {
      return;
    }

    // =======================================================
    // UI UPDATE IMMEDIATELY
    // =======================================================

    setState(() {
      for (final notification
          in _notifications) {
        notification.isRead = true;
      }
    });

    // =======================================================
    // SAVE TO BACKEND
    // =======================================================

    try {
      final token = await _getAuthToken();

      if (token == null) {
        await _loadNotifications();
        return;
      }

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
        'MARK ALL READ STATUS: '
        '${response.statusCode}',
      );

      debugPrint(
        'MARK ALL READ BODY: '
        '${response.body}',
      );

      if (response.statusCode != 200) {
        await _loadNotifications();
      }
    } catch (error) {
      debugPrint(
        'MARK ALL READ ERROR: $error',
      );

      await _loadNotifications();
    }
  }

  // =========================================================
  // UNREAD COUNT
  // =========================================================

  int get _unreadCount {
    return _notifications
        .where(
          (notification) =>
              !notification.isRead,
        )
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
  // BODY
  // =========================================================

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: primaryGreen,
          ),
        ),
      );
    }

    if (_errorMessage != null) {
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
      child: ListView.separated(
        physics:
            const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding:
            const EdgeInsets.fromLTRB(
          14,
          16,
          14,
          24,
        ),
        itemCount:
            _notifications.length,
        separatorBuilder: (_, __) {
          return const SizedBox(
            height: 9,
          );
        },
        itemBuilder:
            (context, index) {
          return _buildNotificationCard(
            _notifications[index],
            index,
          );
        },
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    final bool isSinhala =
        languageService.isSinhala;

    return Container(
      height: 56,
      width: double.infinity,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
      ),
      decoration:
          const BoxDecoration(
        color: primaryGreen,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isSinhala
                  ? 'දැනුම්දීම්'
                  : 'Notifications',
              style:
                  const TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),

          // Refresh loading indicator
          if (_isRefreshing)
            const SizedBox(
              width: 14,
              height: 14,
              child:
                  CircularProgressIndicator(
                strokeWidth: 1.8,
                color: Colors.white,
              ),
            ),

          // Mark all as read
          if (_unreadCount > 0 &&
              !_isRefreshing)
            TextButton(
              onPressed:
                  _markAllAsRead,
              style:
                  TextButton.styleFrom(
                foregroundColor:
                    Colors.white,
                padding:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 8,
                ),
              ),
              child: Text(
                isSinhala
                    ? 'සියල්ල කියවූ ලෙස සලකුණු කරන්න'
                    : 'Mark all as read',
                style:
                    const TextStyle(
                  fontSize: 9,
                  fontWeight:
                      FontWeight.w600,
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
    _NotificationItem notification,
    int index,
  ) {
    final icon =
        _getNotificationIcon(
      notification.type,
    );

    return InkWell(
      onTap: () {
        _markAsRead(index);
      },
      borderRadius:
          BorderRadius.circular(11),
      child: AnimatedContainer(
        duration:
            const Duration(
          milliseconds: 180,
        ),
        width: double.infinity,
        padding:
            const EdgeInsets.all(13),
        decoration:
            BoxDecoration(
          // UNREAD = LIGHT GREEN
          // READ = WHITE
          color: notification.isRead
              ? Colors.white
              : const Color(0xFFF0F8F2),

          borderRadius:
              BorderRadius.circular(11),

          border: Border.all(
            color: notification.isRead
                ? borderColor
                : const Color(
                    0xFFCFE5D5,
                  ),
          ),
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // =================================================
            // NOTIFICATION ICON
            // =================================================

            Container(
              width: 38,
              height: 38,
              decoration:
                  const BoxDecoration(
                color:
                    Color(0xFFE3F1E7),
                shape:
                    BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: primaryGreen,
              ),
            ),

            const SizedBox(
              width: 11,
            ),

            // =================================================
            // CONTENT
            // =================================================

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  // =================================================
                  // TITLE + UNREAD DOT
                  // =================================================

                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification
                              .title,
                          style:
                              TextStyle(
                            fontSize:
                                10.5,

                            // UNREAD = BOLD
                            // READ = NORMAL/SEMIBOLD
                            fontWeight:
                                notification
                                        .isRead
                                    ? FontWeight
                                        .w600
                                    : FontWeight
                                        .w700,

                            color:
                                textDark,
                          ),
                        ),
                      ),

                      // =================================================
                      // ONLY UNREAD DOT
                      // =================================================

                      if (!notification
                          .isRead)
                        Container(
                          width: 7,
                          height: 7,
                          margin:
                              const EdgeInsets
                                  .only(
                            top: 3,
                            left: 8,
                          ),
                          decoration:
                              const BoxDecoration(
                            color:
                                primaryGreen,
                            shape:
                                BoxShape.circle,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(
                    height: 5,
                  ),

                  // =================================================
                  // MESSAGE
                  // =================================================

                  Text(
                    notification
                        .message,
                    style:
                        const TextStyle(
                      fontSize: 9,
                      height: 1.45,
                      color: textGrey,
                    ),
                  ),

                  const SizedBox(
                    height: 7,
                  ),

                  // =================================================
                  // TIME
                  // =================================================

                  Text(
                    notification.time,
                    style:
                        const TextStyle(
                      fontSize: 8,
                      color:
                          Color(0xFF98A2B3),
                    ),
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
  // ICON
  // =========================================================

  IconData _getNotificationIcon(
    NotificationType type,
  ) {
    switch (type) {
      case NotificationType.route:
        return Icons.route_outlined;

      case NotificationType.farmer:
        return Icons
            .person_add_alt_1_outlined;

      case NotificationType.verified:
        return Icons.verified_outlined;

      case NotificationType.rejected:
        return Icons
            .error_outline_rounded;

      case NotificationType.general:
        return Icons
            .notifications_none_rounded;
    }
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState() {
    final bool isSinhala =
        languageService.isSinhala;

    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(30),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration:
                  const BoxDecoration(
                color:
                    Color(0xFFFFF0F0),
                shape:
                    BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 29,
                color: Colors.redAccent,
              ),
            ),

            const SizedBox(
              height: 14,
            ),

            Text(
              isSinhala
                  ? 'දැනුම්දීම් ලබාගත නොහැක'
                  : 'Unable to load notifications',
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                fontSize: 13,
                fontWeight:
                    FontWeight.w700,
                color: textDark,
              ),
            ),

            const SizedBox(
              height: 6,
            ),

            Text(
              _errorMessage ??
                  (isSinhala
                      ? 'ඔබගේ අන්තර්ජාල සම්බන්ධතාවය පරීක්ෂා කර නැවත උත්සාහ කරන්න.'
                      : 'Please check your connection and try again.'),
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                fontSize: 9.5,
                height: 1.4,
                color: textGrey,
              ),
            ),

            const SizedBox(
              height: 14,
            ),

            SizedBox(
              height: 32,
              child:
                  ElevatedButton(
                onPressed: () {
                  _loadNotifications();
                },
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      primaryGreen,
                  foregroundColor:
                      Colors.white,
                  elevation: 0,
                  padding:
                      const EdgeInsets
                          .symmetric(
                    horizontal: 18,
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      7,
                    ),
                  ),
                ),
                child: Text(
                  isSinhala
                      ? 'නැවත උත්සාහ කරන්න'
                      : 'Try again',
                  style:
                      const TextStyle(
                    fontSize: 9,
                    fontWeight:
                        FontWeight.w600,
                  ),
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
    final bool isSinhala =
        languageService.isSinhala;

    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: () {
        return _loadNotifications(
          refresh: true,
        );
      },
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          SizedBox(
            height:
                MediaQuery.of(context)
                        .size
                        .height *
                    0.65,
            child: Center(
              child: Padding(
                padding:
                    const EdgeInsets.all(
                  30,
                ),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration:
                          const BoxDecoration(
                        color:
                            Color(0xFFE8F3EB),
                        shape:
                            BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons
                            .notifications_none_rounded,
                        size: 29,
                        color:
                            primaryGreen,
                      ),
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    Text(
                      isSinhala
                          ? 'තවම දැනුම්දීම් නොමැත'
                          : 'No notifications yet',
                      style:
                          const TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.w700,
                        color: textDark,
                      ),
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    Text(
                      isSinhala
                          ? 'වැදගත් එකතු කිරීම් සහ මාර්ග යාවත්කාලීන කිරීම් මෙහි පෙන්වනු ඇත.'
                          : 'Important collection and route updates will appear here.',
                      textAlign:
                          TextAlign.center,
                      style:
                          const TextStyle(
                        fontSize: 9.5,
                        height: 1.4,
                        color: textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================
// NOTIFICATION TYPE
// ===========================================================

enum NotificationType {
  route,
  farmer,
  verified,
  rejected,
  general,
}

// ===========================================================
// NOTIFICATION MODEL
// ===========================================================

class _NotificationItem {
  final int id;

  final String title;

  final String message;

  final String time;

  final NotificationType type;

  bool isRead;

  _NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.isRead,
  });

  // =========================================================
  // JSON → MODEL
  // =========================================================

  factory _NotificationItem.fromJson(
    Map<String, dynamic> json,
  ) {
    final backendType =
        (json['type'] ?? 'general')
            .toString()
            .toLowerCase()
            .trim();

    return _NotificationItem(
      id: _parseInt(
        json['id'],
      ),

      title:
          (json['title'] ??
                  'Notification')
              .toString(),

      message:
          (json['message'] ?? '')
              .toString(),

      time: _formatTime(
        json['created_at'],
      ),

      type: _parseNotificationType(
        backendType,
      ),

      isRead: _parseBool(
        json['is_read'],
      ),
    );
  }

  // =========================================================
  // PARSE INT
  // =========================================================

  static int _parseInt(
    dynamic value,
  ) {
    if (value is int) {
      return value;
    }

    return int.tryParse(
          value?.toString() ?? '',
        ) ??
        0;
  }

  // =========================================================
  // PARSE BOOL
  // =========================================================

  static bool _parseBool(
    dynamic value,
  ) {
    if (value is bool) {
      return value;
    }

    if (value is int) {
      return value == 1;
    }

    final stringValue =
        value?.toString()
            .toLowerCase()
            .trim();

    return stringValue == '1' ||
        stringValue == 'true';
  }

  // =========================================================
  // PARSE TYPE
  // =========================================================

  static NotificationType
      _parseNotificationType(
    String type,
  ) {
    switch (type) {
      case 'route':
      case 'route_assigned':
      case 'route_updated':
      case 'route_assignment':
        return NotificationType.route;

      case 'farmer':
      case 'farmer_assigned':
      case 'new_farmer':
      case 'farmer_assignment':
        return NotificationType.farmer;

      case 'verified':
      case 'approved':
      case 'collection_verified':
      case 'collection_approved':
        return NotificationType.verified;

      case 'rejected':
      case 'collection_rejected':
        return NotificationType.rejected;

      default:
        return NotificationType.general;
    }
  }

  // =========================================================
  // FORMAT CREATED AT
  // =========================================================

  static String _formatTime(
    dynamic value,
  ) {
    if (value == null) {
      return '';
    }

    final date =
        DateTime.tryParse(
      value.toString(),
    );

    if (date == null) {
      return value.toString();
    }

    final localDate =
        date.toLocal();

    final now = DateTime.now();

    final difference =
        now.difference(localDate);

    if (difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      final minutes =
          difference.inMinutes;

      return '$minutes '
          '${minutes == 1 ? 'min' : 'mins'} ago';
    }

    if (difference.inHours < 24) {
      final hours =
          difference.inHours;

      return '$hours '
          '${hours == 1 ? 'hour' : 'hours'} ago';
    }

    if (difference.inDays == 1) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    final day =
        localDate.day
            .toString()
            .padLeft(2, '0');

    final month =
        localDate.month
            .toString()
            .padLeft(2, '0');

    final year =
        localDate.year.toString();

    return '$day/$month/$year';
  }
}
