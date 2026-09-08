import 'package:flutter/material.dart';

import '../../../core/services/farmer_notification_service.dart';
import '../../../core/services/storage_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with WidgetsBindingObserver {
  // ==========================================================
  // COLORS - SAME STYLE AS PASSBOOK SCREEN
  // ==========================================================

  static const Color primaryGreen = Color(0xFF0B6B2D);
  static const Color pageBg = Color(0xFFF7F9F7);
  static const Color textDark = Color(0xFF252B28);
  static const Color textGrey = Color(0xFF7C857F);
  static const Color borderColor = Color(0xFFE4E9E5);
  static const Color lightGreen = Color(0xFFEAF3EC);

  static const Color unreadBg = Color(0xFFEAF3EC);
  static const Color unreadBorder = Color(0xFFB9DFC3);

  FarmerNotificationService? _notificationService;

  List<Map<String, dynamic>> _notifications = [];

  bool _isLoading = true;
  bool _isMarkingAllRead = false;

  String? _errorMessage;

  // ==========================================================
  // LIFECYCLE
  // ==========================================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _initializeNotifications();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadNotifications(showLoader: false);
    }
  }

  // ==========================================================
  // INITIALIZE
  // ==========================================================

  Future<void> _initializeNotifications() async {
    try {
      final token = await StorageService.getToken();

      debugPrint(
        '[NotificationScreen] Token exists: '
        '${token != null && token.trim().isNotEmpty}',
      );

      if (token == null || token.trim().isEmpty) {
        throw Exception('Authentication token not found');
      }

      _notificationService = FarmerNotificationService(
        baseUrl: 'http://localhost:5000/api',
        token: token.trim(),
      );

      await _loadNotifications(showLoader: false);
    } catch (e) {
      debugPrint(
        '[NotificationScreen] Initialization error: $e',
      );

      if (!mounted) return;

      setState(() {
        _errorMessage = _cleanErrorMessage(e);
        _isLoading = false;
      });
    }
  }

  // ==========================================================
  // LOAD NOTIFICATIONS
  // ==========================================================

  Future<void> _loadNotifications({
    bool showLoader = true,
  }) async {
    try {
      if (_notificationService == null) {
        final token = await StorageService.getToken();

        if (token == null || token.trim().isEmpty) {
          throw Exception('Authentication token not found');
        }

        _notificationService = FarmerNotificationService(
          baseUrl: 'http://localhost:5000/api',
          token: token.trim(),
        );
      }

      if (showLoader && mounted) {
        setState(() {
          _isLoading = true;
          _errorMessage = null;
        });
      }

      final service = _notificationService!;

      final notifications = await service.getNotifications();

      if (!mounted) return;

      setState(() {
        _notifications = notifications;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      debugPrint(
        '[NotificationScreen] Load error: $e',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = _cleanErrorMessage(e);
      });
    }
  }

  // ==========================================================
  // MARK ONE AS READ
  // ==========================================================

  Future<void> _markAsRead(
    int index,
  ) async {
    if (index < 0 || index >= _notifications.length) {
      return;
    }

    final notification = _notifications[index];

    final id = notification['id'];

    if (id == null) {
      return;
    }

    final alreadyRead = _toBool(
      notification['is_read'],
    );

    if (alreadyRead) {
      return;
    }

    try {
      final service = _notificationService;

      if (service == null) {
        return;
      }

      await service.markAsRead(
        id,
      );

      if (!mounted) return;

      setState(() {
        _notifications[index] = {
          ..._notifications[index],
          'is_read': 1,
        };
      });
    } catch (e) {
      debugPrint(
        '[NotificationScreen] Mark read error: $e',
      );
    }
  }

  // ==========================================================
  // MARK ALL AS READ
  // ==========================================================

  Future<void> _markAllAsRead() async {
    if (_isMarkingAllRead) {
      return;
    }

    final hasUnread = _notifications.any(
      (notification) =>
          !_toBool(notification['is_read']),
    );

    if (!hasUnread) {
      return;
    }

    final service = _notificationService;

    if (service == null) {
      return;
    }

    setState(() {
      _isMarkingAllRead = true;
    });

    try {
      await service.markAllAsRead();

      if (!mounted) return;

      setState(() {
        _notifications = _notifications.map(
          (notification) {
            return {
              ...notification,
              'is_read': 1,
            };
          },
        ).toList();

        _isMarkingAllRead = false;
      });
    } catch (e) {
      debugPrint(
        '[NotificationScreen] Mark all read error: $e',
      );

      if (!mounted) return;

      setState(() {
        _isMarkingAllRead = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _cleanErrorMessage(e),
            style: const TextStyle(
              fontSize: 11,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(12),
        ),
      );
    }
  }

  // ==========================================================
  // HELPERS
  // ==========================================================

  bool _toBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    if (value is int) {
      return value == 1;
    }

    if (value is String) {
      final normalized = value.trim().toLowerCase();

      return normalized == '1' ||
          normalized == 'true' ||
          normalized == 'yes';
    }

    return false;
  }

  String _cleanErrorMessage(dynamic error) {
    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }

    return message;
  }

  String _getType(
    Map<String, dynamic> notification,
  ) {
    final type = notification['type'];

    if (type == null) {
      return 'notice';
    }

    return type.toString().toLowerCase();
  }

  IconData _getNotificationIcon(
    Map<String, dynamic> notification,
  ) {
    switch (_getType(notification)) {
      case 'collection_approved':
        return Icons.check_circle;

      case 'collection_rejected':
        return Icons.cancel;

      case 'advance_request':
        return Icons.account_balance_wallet;

      case 'collection':
        return Icons.local_shipping;

      case 'payment':
        return Icons.payments;

      case 'warning':
        return Icons.warning_rounded;

      case 'success':
        return Icons.check_circle;

      case 'error':
        return Icons.error;

      case 'notice':
      default:
        return Icons.notifications;
    }
  }

  String _formatDate(
    dynamic value,
  ) {
    if (value == null) {
      return '';
    }

    try {
      final date = DateTime.parse(
        value.toString(),
      );

      final year = date.year.toString().padLeft(4, '0');
      final month = date.month.toString().padLeft(2, '0');
      final day = date.day.toString().padLeft(2, '0');
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$year-$month-$day $hour:$minute';
    } catch (_) {
      return value.toString();
    }
  }

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildHeader(
    int unreadCount,
  ) {
    return Container(
      height: 54,
      width: double.infinity,
      color: primaryGreen,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ----------------------------------------------------
          // BACK ARROW - LEFT SIDE
          // ----------------------------------------------------

          Positioned(
            left: 4,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              splashRadius: 20,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 19,
                color: Colors.white,
              ),
            ),
          ),

          // ----------------------------------------------------
          // TITLE - TRUE CENTER OF SCREEN
          // ----------------------------------------------------

          const Center(
            child: Text(
              'Notifications',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.1,
              ),
            ),
          ),

          // ----------------------------------------------------
          // MARK ALL READ - RIGHT SIDE
          // ----------------------------------------------------

          if (unreadCount > 0)
            Positioned(
              right: 10,
              child: InkWell(
                onTap: _isMarkingAllRead
                    ? null
                    : _markAllAsRead,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  child: _isMarkingAllRead
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.7,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Mark all read',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================================
  // BODY
  // ==========================================================

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: SizedBox(
          width: 25,
          height: 25,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            valueColor:
                AlwaysStoppedAnimation<Color>(
              primaryGreen,
            ),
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

    final unreadCount = _notifications
        .where(
          (notification) =>
              !_toBool(notification['is_read']),
        )
        .length;

    return RefreshIndicator(
      color: primaryGreen,
      backgroundColor: Colors.white,
      onRefresh: () => _loadNotifications(
        showLoader: false,
      ),
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          12,
          10,
          12,
          20,
        ),
        children: [
          // ----------------------------------------------------
          // UNREAD COUNT
          // ----------------------------------------------------

          if (unreadCount > 0)
            Padding(
              padding: const EdgeInsets.only(
                left: 2,
                bottom: 7,
              ),
              child: Text(
                '$unreadCount unread notification'
                '${unreadCount == 1 ? '' : 's'}',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: primaryGreen,
                ),
              ),
            ),

          // ----------------------------------------------------
          // NOTIFICATION LIST
          // ----------------------------------------------------

          ...List.generate(
            _notifications.length,
            (index) {
              final notification =
                  _notifications[index];

              return Padding(
                padding: const EdgeInsets.only(
                  bottom: 8,
                ),
                child: _buildNotificationCard(
                  notification,
                  index,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // NOTIFICATION CARD
  // ==========================================================

  Widget _buildNotificationCard(
    Map<String, dynamic> notification,
    int index,
  ) {
    final isRead = _toBool(
      notification['is_read'],
    );

    final title =
        notification['title']?.toString() ??
            'Notification';

    final message =
        notification['message']?.toString() ??
            '';

    final date = _formatDate(
      notification['created_at'],
    );

    final icon = _getNotificationIcon(
      notification,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _markAsRead(index),
        borderRadius:
            BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            color: isRead
                ? Colors.white
                : unreadBg,
            borderRadius:
                BorderRadius.circular(10),
            border: Border.all(
              color: isRead
                  ? borderColor
                  : unreadBorder,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color:
                    Colors.black.withOpacity(
                  0.025,
                ),
                blurRadius: 5,
                offset: const Offset(
                  0,
                  2,
                ),
              ),
            ],
          ),
          padding:
              const EdgeInsets.all(11),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              // ------------------------------------------------
              // ICON
              // ------------------------------------------------

              Container(
                width: 38,
                height: 38,
                decoration:
                    BoxDecoration(
                  color: isRead
                      ? const Color(
                          0xFFF0F3F1,
                        )
                      : lightGreen,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: isRead
                      ? textGrey
                      : primaryGreen,
                ),
              ),

              const SizedBox(width: 10),

              // ------------------------------------------------
              // CONTENT
              // ------------------------------------------------

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // TITLE + UNREAD DOT

                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow:
                                TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: isRead
                                  ? FontWeight.w600
                                  : FontWeight.w700,
                              color: textDark,
                              height: 1.25,
                            ),
                          ),
                        ),

                        if (!isRead) ...[
                          const SizedBox(
                            width: 6,
                          ),
                          Container(
                            width: 6,
                            height: 6,
                            margin:
                                const EdgeInsets.only(
                              top: 4,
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
                      ],
                    ),

                    // MESSAGE

                    if (message.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        message,
                        maxLines: 3,
                        overflow:
                            TextOverflow.ellipsis,
                        style:
                            const TextStyle(
                          fontSize: 9.8,
                          color: textGrey,
                          height: 1.35,
                        ),
                      ),
                    ],

                    // DATE

                    if (date.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 10,
                            color: textGrey,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            date,
                            style:
                                const TextStyle(
                              fontSize: 8.7,
                              color: textGrey,
                              fontWeight:
                                  FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // EMPTY STATE
  // ==========================================================

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: primaryGreen,
      backgroundColor: Colors.white,
      onRefresh: () => _loadNotifications(
        showLoader: false,
      ),
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          const SizedBox(height: 70),

          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            decoration:
                BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(10),
              border: Border.all(
                color: borderColor,
              ),
              boxShadow: [
                BoxShadow(
                  color:
                      Colors.black.withOpacity(
                    0.025,
                  ),
                  blurRadius: 5,
                  offset: const Offset(
                    0,
                    2,
                  ),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration:
                      const BoxDecoration(
                    color: lightGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_none,
                    size: 32,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'No notifications',
                  textAlign:
                      TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w700,
                    color: textDark,
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  'You are all caught up.',
                  textAlign:
                      TextAlign.center,
                  style: TextStyle(
                    fontSize: 9.5,
                    color: textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // ERROR STATE
  // ==========================================================

  Widget _buildErrorState() {
    return RefreshIndicator(
      color: primaryGreen,
      backgroundColor: Colors.white,
      onRefresh: () => _loadNotifications(
        showLoader: false,
      ),
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          const SizedBox(height: 65),

          Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration:
                    BoxDecoration(
                  color:
                      Colors.red.withOpacity(
                    0.07,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 34,
                  color: Colors.redAccent,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Something went wrong',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      FontWeight.w700,
                  color: textDark,
                ),
              ),

              const SizedBox(height: 5),

              Padding(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 30,
                ),
                child: Text(
                  _errorMessage ??
                      'Unable to load notifications.',
                  textAlign:
                      TextAlign.center,
                  style:
                      const TextStyle(
                    fontSize: 9.5,
                    color: textGrey,
                    height: 1.4,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              SizedBox(
                height: 34,
                child:
                    ElevatedButton.icon(
                  onPressed: () {
                    _loadNotifications(
                      showLoader: true,
                    );
                  },
                  icon: const Icon(
                    Icons.refresh,
                    size: 15,
                  ),
                  label: const Text(
                    'Retry',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        primaryGreen,
                    foregroundColor:
                        Colors.white,
                    elevation: 0,
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 14,
                    ),
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        7,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications
        .where(
          (notification) =>
              !_toBool(
            notification['is_read'],
          ),
        )
        .length;

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // --------------------------------------------------
            // HEADER
            // --------------------------------------------------

            _buildHeader(
              unreadCount,
            ),

            // --------------------------------------------------
            // BODY
            // --------------------------------------------------

            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }
}