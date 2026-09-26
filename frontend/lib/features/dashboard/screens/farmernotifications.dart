import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/services/storage_service.dart';
import '../../../core/services/language_service.dart';

class FarmerNotificationsScreen extends StatefulWidget {
  const FarmerNotificationsScreen({
    super.key,
  });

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
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF252B28);
  static const Color textGrey = Color(0xFF667085);
  static const Color borderColor = Color(0xFFE7ECE8);

  // =========================================================
  // LANGUAGE
  // =========================================================

  LanguageService get languageService => LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  // =========================================================
  // API BASE URL
  // =========================================================

  String get _baseUrl {
    if (kIsWeb) {
      return 'https://final-year-research-rust.vercel.app';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'https://final-year-research-rust.vercel.app';
    }

    return 'https://final-year-research-rust.vercel.app';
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

    // Listen for language changes made from Profile screen.
    languageService.addListener(_onLanguageChanged);

    _loadNotifications();
  }

  // =========================================================
  // LANGUAGE CHANGE LISTENER
  // =========================================================

  void _onLanguageChanged() {
    if (!mounted) return;

    setState(() {});
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    languageService.removeListener(_onLanguageChanged);

    super.dispose();
  }

  // =========================================================
  // GET TOKEN
  // =========================================================

  Future<String?> _getToken() async {
    try {
      final token = await StorageService.getToken();

      debugPrint(
        'FARMER NOTIFICATION TOKEN: '
        '${token == null ? "NULL" : "FOUND"}',
      );

      if (token == null || token.trim().isEmpty) {
        return null;
      }

      return token.trim();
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
      final token = await _getToken();

      if (token == null) {
        debugPrint(
          'FARMER NOTIFICATIONS ERROR: '
          'Authentication token not found',
        );

        if (!mounted) return;

        setState(() {
          _isLoading = false;
          _isRefreshing = false;
          _errorMessage = isSinhala
              ? 'සත්‍යාපන ටෝකනය සොයාගත නොහැක. කරුණාකර නැවත පිවිසෙන්න.'
              : 'Authentication token not found. Please login again.';
        });

        return;
      }

      final response = await http.get(
        Uri.parse(_notificationsUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint(
        'FARMER NOTIFICATIONS STATUS: '
        '${response.statusCode}',
      );

      debugPrint(
        'FARMER NOTIFICATIONS BODY: '
        '${response.body}',
      );

      // =====================================================
      // SUCCESS
      // =====================================================

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded is! Map) {
          throw Exception(
            isSinhala
                ? 'දැනුම්දීම් ප්‍රතිචාරය වලංගු නොවේ.'
                : 'Invalid notifications response.',
          );
        }

        final data = Map<String, dynamic>.from(decoded);

        final rawNotifications =
            data['notifications'] ?? [];

        if (rawNotifications is! List) {
          throw Exception(
            isSinhala
                ? 'දැනුම්දීම් ලැයිස්තුව වලංගු නොවේ.'
                : 'Invalid notifications list.',
          );
        }

        final loadedNotifications =
            rawNotifications.map((item) {
          return _FarmerNotification.fromJson(
            Map<String, dynamic>.from(item),
          );
        }).toList();

        if (!mounted) return;

        setState(() {
          _notifications = loadedNotifications;
          _isLoading = false;
          _isRefreshing = false;
          _errorMessage = null;
        });

        return;
      }

      // =====================================================
      // UNAUTHORIZED
      // =====================================================

      if (response.statusCode == 401) {
        debugPrint(
          'FARMER NOTIFICATIONS: 401 Unauthorized',
        );

        if (!mounted) return;

        setState(() {
          _isLoading = false;
          _isRefreshing = false;
          _errorMessage = isSinhala
              ? 'ඔබගේ සැසිය කල් ඉකුත් වී ඇත. කරුණාකර නැවත පිවිසෙන්න.'
              : 'Your session has expired. Please login again.';
        });

        return;
      }

      // =====================================================
      // OTHER SERVER ERRORS
      // =====================================================

      String message = isSinhala
          ? 'දැනුම්දීම් පූරණය කිරීමට නොහැක.'
          : 'Failed to load notifications.';

      try {
        final body = jsonDecode(response.body);

        if (body is Map && body['message'] != null) {
          message = body['message'].toString();
        }
      } catch (_) {}

      throw Exception(message);
    } catch (e) {
      debugPrint(
        'LOAD FARMER NOTIFICATIONS ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = e
            .toString()
            .replaceFirst(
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

    if (notification.isRead) {
      return;
    }

    // =======================================================
    // UPDATE UI IMMEDIATELY
    // =======================================================

    setState(() {
      _notifications[index] =
          notification.copyWith(
        isRead: true,
      );
    });

    // =======================================================
    // SAVE READ STATUS TO BACKEND
    // =======================================================

    try {
      final token = await _getToken();

      if (token == null) {
        if (!mounted) return;

        setState(() {
          _notifications[index] =
              notification.copyWith(
            isRead: false,
          );
        });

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
        'MARK FARMER NOTIFICATION READ STATUS: '
        '${response.statusCode}',
      );

      debugPrint(
        'MARK FARMER NOTIFICATION READ BODY: '
        '${response.body}',
      );

      if (response.statusCode != 200) {
        if (!mounted) return;

        setState(() {
          final currentIndex =
              _notifications.indexWhere(
            (item) =>
                item.id == notification.id,
          );

          if (currentIndex != -1) {
            _notifications[currentIndex] =
                _notifications[currentIndex]
                    .copyWith(
              isRead: false,
            );
          }
        });
      }
    } catch (e) {
      debugPrint(
        'MARK FARMER NOTIFICATION READ ERROR: $e',
      );

      if (!mounted) return;

      final currentIndex =
          _notifications.indexWhere(
        (item) =>
            item.id == notification.id,
      );

      if (currentIndex != -1) {
        setState(() {
          _notifications[currentIndex] =
              _notifications[currentIndex]
                  .copyWith(
            isRead: false,
          );
        });
      }
    }
  }

  // =========================================================
  // MARK ALL AS READ
  // =========================================================

  Future<void> _markAllAsRead() async {
    if (_unreadCount == 0 ||
        _isMarkingAll) {
      return;
    }

    final token = await _getToken();

    if (token == null) {
      _showSnackBar(
        isSinhala
            ? 'සත්‍යාපන ටෝකනය සොයාගත නොහැක.'
            : 'Authentication token not found.',
        isError: true,
      );
      return;
    }

    // =======================================================
    // UPDATE UI IMMEDIATELY
    // =======================================================

    setState(() {
      _isMarkingAll = true;

      _notifications = _notifications
          .map(
            (notification) =>
                notification.copyWith(
              isRead: true,
            ),
          )
          .toList();
    });

    // =======================================================
    // SAVE TO BACKEND
    // =======================================================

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
        'MARK ALL FARMER NOTIFICATIONS STATUS: '
        '${response.statusCode}',
      );

      debugPrint(
        'MARK ALL FARMER NOTIFICATIONS BODY: '
        '${response.body}',
      );

      if (response.statusCode != 200) {
        await _loadNotifications();
      } else {
        if (mounted) {
          _showSnackBar(
            isSinhala
                ? 'සියලුම දැනුම්දීම් කියවූ ලෙස සලකුණු කරන ලදී.'
                : 'All notifications marked as read.',
          );
        }
      }
    } catch (e) {
      debugPrint(
        'MARK ALL FARMER NOTIFICATIONS ERROR: $e',
      );

      await _loadNotifications();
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
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: isError
              ? Colors.red.shade700
              : primaryGreen,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(8),
          ),
        ),
      );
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
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: Stack(
        children: [
          // ===================================================
          // GREEN HEADER
          // ===================================================

          Container(
            width: double.infinity,
            height: 56,
            color: primaryGreen,
          ),

          // ===================================================
          // EXACT CENTER TITLE
          // ===================================================

          Positioned.fill(
            child: Center(
              child: Text(
                isSinhala
                    ? 'දැනුම්දීම්'
                    : 'Notifications',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight:
                      FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // ===================================================
          // RIGHT SIDE ACTIONS
          // ===================================================

          Positioned(
            right: 10,
            top: 0,
            bottom: 0,
            child: Row(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                // Refresh
                if (_isRefreshing)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: Colors.white,
                    ),
                  )
                else
                  SizedBox(
                    width: 34,
                    height: 38,
                    child: IconButton(
                      padding:
                          EdgeInsets.zero,
                      tooltip: isSinhala
                          ? 'නැවුම් කරන්න'
                          : 'Refresh',
                      onPressed: () {
                        _loadNotifications(
                          refresh: true,
                        );
                      },
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),

                // Mark all
                if (_unreadCount > 0 &&
                    !_isRefreshing)
                  TextButton(
                    onPressed:
                        _isMarkingAll
                            ? null
                            : _markAllAsRead,
                    style:
                        TextButton.styleFrom(
                      foregroundColor:
                          Colors.white,
                      disabledForegroundColor:
                          Colors.white54,
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 7,
                      ),
                      minimumSize:
                          Size.zero,
                      tapTargetSize:
                          MaterialTapTargetSize
                              .shrinkWrap,
                    ),
                    child: _isMarkingAll
                        ? const SizedBox(
                            width: 13,
                            height: 13,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 1.6,
                              color:
                                  Colors.white,
                            ),
                          )
                        : Text(
                            isSinhala
                                ? 'සියල්ල කියවූ ලෙස'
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
        child: SizedBox(
          width: 24,
          height: 24,
          child:
              CircularProgressIndicator(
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
          parent:
              BouncingScrollPhysics(),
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
  // NOTIFICATION CARD
  // =========================================================

  Widget _buildNotificationCard(
    _FarmerNotification notification,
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
        decoration: BoxDecoration(
          color: notification.isRead
              ? Colors.white
              : const Color(0xFFF0F8F2),
          borderRadius:
              BorderRadius.circular(11),
          border: Border.all(
            color: notification.isRead
                ? borderColor
                : const Color(0xFFCFE5D5),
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
                shape: BoxShape.circle,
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
                          notification.title,
                          maxLines: 2,
                          overflow:
                              TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight:
                                notification
                                        .isRead
                                    ? FontWeight
                                        .w600
                                    : FontWeight
                                        .w700,
                            color:
                                textDark,
                            height: 1.25,
                          ),
                        ),
                      ),

                      // =================================================
                      // UNREAD DOT ONLY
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
                            shape: BoxShape
                                .circle,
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
                    notification.message,
                    style:
                        const TextStyle(
                      fontSize: 9,
                      height: 1.45,
                      color:
                          textGrey,
                    ),
                  ),

                  const SizedBox(
                    height: 7,
                  ),

                  // =================================================
                  // TIME
                  // =================================================

                  Text(
                    _formatTime(
                      notification.createdAt,
                    ),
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
  // NOTIFICATION ICON
  // =========================================================

  IconData _getNotificationIcon(
    String type,
  ) {
    switch (type
        .toLowerCase()
        .trim()) {
      case 'collection_approved':
      case 'approved':
      case 'collection_verified':
      case 'verified':
      case 'farmer_verified':
        return Icons
            .verified_outlined;

      case 'collection_rejected':
      case 'rejected':
        return Icons
            .error_outline_rounded;

      case 'advance_request':
        return Icons
            .request_quote_outlined;

      case 'advance_request_approved':
        return Icons
            .account_balance_wallet_outlined;

      case 'advance_request_rejected':
        return Icons
            .money_off_csred_outlined;

      case 'payment':
      case 'payment_received':
        return Icons
            .payments_outlined;

      case 'collection':
        return Icons
            .local_shipping_outlined;

      default:
        return Icons
            .notifications_none_rounded;
    }
  }

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState() {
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
                color:
                    Colors.redAccent,
              ),
            ),

            const SizedBox(
              height: 14,
            ),

            Text(
              isSinhala
                  ? 'දැනුම්දීම් පූරණය කළ නොහැක'
                  : 'Unable to load notifications',
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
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
                      ? 'ඔබගේ සම්බන්ධතාවය පරීක්ෂා කර නැවත උත්සාහ කරන්න.'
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
                child:
                    Text(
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
          parent:
              BouncingScrollPhysics(),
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
                          ? 'තවමත් දැනුම්දීම් නැත'
                          : 'No notifications yet',
                      textAlign:
                          TextAlign.center,
                      style:
                          const TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            textDark,
                      ),
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    Text(
                      isSinhala
                          ? 'වැදගත් එකතු කිරීම් සහ ගෙවීම් යාවත්කාලීන කිරීම් මෙහි දිස්වනු ඇත.'
                          : 'Important collection and payment updates will appear here.',
                      textAlign:
                          TextAlign.center,
                      style:
                          const TextStyle(
                        fontSize: 9.5,
                        height: 1.4,
                        color:
                            textGrey,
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

    final difference =
        now.difference(dateTime);

    if (difference.isNegative) {
      return isSinhala
          ? 'දැන්'
          : 'Just now';
    }

    if (difference.inSeconds < 60) {
      return isSinhala
          ? 'දැන්'
          : 'Just now';
    }

    if (difference.inMinutes < 60) {
      final minutes =
          difference.inMinutes;

      if (isSinhala) {
        return '$minutes ${minutes == 1 ? 'මිනිත්තුවකට' : 'මිනිත්තු'} පෙර';
      }

      return '$minutes '
          '${minutes == 1 ? 'min' : 'mins'} ago';
    }

    if (difference.inHours < 24) {
      final hours =
          difference.inHours;

      if (isSinhala) {
        return '$hours ${hours == 1 ? 'පැයකට' : 'පැය'} පෙර';
      }

      return '$hours '
          '${hours == 1 ? 'hour' : 'hours'} ago';
    }

    final yesterday =
        DateTime(
      now.year,
      now.month,
      now.day - 1,
    );

    final notificationDay =
        DateTime(
      dateTime.year,
      dateTime.month,
      dateTime.day,
    );

    if (notificationDay ==
        yesterday) {
      return isSinhala
          ? 'ඊයේ'
          : 'Yesterday';
    }

    if (difference.inDays < 7) {
      return isSinhala
          ? '${difference.inDays} දිනකට පෙර'
          : '${difference.inDays} days ago';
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

// =============================================================
// FARMER NOTIFICATION MODEL
// =============================================================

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

  // ===========================================================
  // FROM JSON
  // ===========================================================

  factory _FarmerNotification.fromJson(
    Map<String, dynamic> json,
  ) {
    return _FarmerNotification(
      id: _parseInt(
        json['id'],
      ),
      farmerId: _parseInt(
        json['farmer_id'],
      ),
      title:
          json['title']?.toString() ??
              'Notification',
      message:
          json['message']?.toString() ??
              '',
      type:
          json['type']?.toString() ??
              'notice',
      isRead:
          _parseBool(
        json['is_read'],
      ),
      createdAt:
          _parseDateTime(
        json['created_at'],
      ),
    );
  }

  // ===========================================================
  // COPY WITH
  // ===========================================================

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
      farmerId:
          farmerId ?? this.farmerId,
      title:
          title ?? this.title,
      message:
          message ?? this.message,
      type:
          type ?? this.type,
      isRead:
          isRead ?? this.isRead,
      createdAt:
          createdAt ?? this.createdAt,
    );
  }

  // ===========================================================
  // PARSE INT
  // ===========================================================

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

  // ===========================================================
  // PARSE BOOL
  // ===========================================================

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

  // ===========================================================
  // PARSE DATETIME
  // ===========================================================

  static DateTime? _parseDateTime(
    dynamic value,
  ) {
    if (value == null) {
      return null;
    }

    final raw =
        value.toString().trim();

    if (raw.isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(
        raw,
      ).toLocal();
    } catch (_) {
      return null;
    }
  }
}