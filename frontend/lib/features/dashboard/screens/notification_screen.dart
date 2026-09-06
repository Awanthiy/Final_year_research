import 'package:flutter/material.dart';

import '../../../core/services/farmer_notification_service.dart';
import '../../../core/services/storage_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({
    super.key,
  });

  @override
  State<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState
    extends State<NotificationScreen>
    with WidgetsBindingObserver {
  FarmerNotificationService? _notificationService;

  List<Map<String, dynamic>> _notifications = [];

  bool _isLoading = true;
  bool _isMarkingAllRead = false;

  String? _errorMessage;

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
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (state == AppLifecycleState.resumed) {
      _loadNotifications(showLoader: false);
    }
  }

  // ============================================================
  // INITIALIZE
  // ============================================================

  Future<void> _initializeNotifications() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = await StorageService.getToken();

      print('======================================');
      print('INITIALIZING NOTIFICATIONS');
      print(
        'TOKEN FOUND: ${token != null && token.trim().isNotEmpty}',
      );
      print('======================================');

      if (token == null || token.trim().isEmpty) {
        throw Exception(
          'Authentication token not found. Please login again.',
        );
      }

      // ----------------------------------------------------------
      // WINDOWS FLUTTER DESKTOP
      // Backend is running on the same PC.
      // ----------------------------------------------------------

      _notificationService =
          FarmerNotificationService(
        baseUrl: 'http://localhost:5000/api',
        token: token.trim(),
      );

      await _loadNotifications(
        showLoader: false,
      );
    } catch (e) {
      print(
        'NOTIFICATION INITIALIZATION ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = _cleanErrorMessage(e);
      });
    }
  }

  // ============================================================
  // LOAD NOTIFICATIONS
  // ============================================================

  Future<void> _loadNotifications({
    bool showLoader = true,
  }) async {
    final service = _notificationService;

    if (service == null) {
      await _initializeNotifications();
      return;
    }

    if (!mounted) return;

    if (showLoader) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      print('======================================');
      print('LOADING FARMER NOTIFICATIONS');
      print('======================================');

      final notifications =
          await service.getNotifications();

      print(
        'NOTIFICATIONS RECEIVED: ${notifications.length}',
      );

      if (!mounted) return;

      setState(() {
        _notifications = notifications;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      print(
        'NOTIFICATION LOAD ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = _cleanErrorMessage(e);
      });
    }
  }

  // ============================================================
  // MARK ONE AS READ
  // ============================================================

  Future<void> _markAsRead(
    int index,
  ) async {
    if (index < 0 ||
        index >= _notifications.length) {
      return;
    }

    final notification =
        _notifications[index];

    final dynamic rawId =
        notification['id'];

    final int? notificationId =
        int.tryParse(
      rawId?.toString() ?? '',
    );

    if (notificationId == null) {
      return;
    }

    final bool alreadyRead =
        _toBool(notification['is_read']);

    if (alreadyRead) {
      return;
    }

    final service = _notificationService;

    if (service == null) {
      return;
    }

    try {
      await service.markAsRead(
        notificationId,
      );

      if (!mounted) return;

      setState(() {
        _notifications[index] = {
          ..._notifications[index],
          'is_read': 1,
        };
      });
    } catch (e) {
      print(
        'MARK READ ERROR: $e',
      );
    }
  }

  // ============================================================
  // MARK ALL AS READ
  // ============================================================

  Future<void> _markAllAsRead() async {
    if (_isMarkingAllRead) {
      return;
    }

    final hasUnread =
        _notifications.any(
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
        _notifications =
            _notifications.map(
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
      print(
        'MARK ALL READ ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        _isMarkingAllRead = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            _cleanErrorMessage(e),
          ),
        ),
      );
    }
  }

  // ============================================================
  // HELPERS
  // ============================================================

  bool _toBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    if (value is int) {
      return value == 1;
    }

    if (value is String) {
      return value == '1' ||
          value.toLowerCase() == 'true';
    }

    return false;
  }

  String _cleanErrorMessage(
    dynamic error,
  ) {
    String message =
        error.toString();

    if (message.startsWith(
      'Exception: ',
    )) {
      message =
          message.substring(11);
    }

    return message;
  }

  // ============================================================
  // NOTIFICATION TYPE
  // ============================================================

  String _getType(
    Map<String, dynamic> notification,
  ) {
    return notification['type']
            ?.toString()
            .toLowerCase() ??
        'notice';
  }

  IconData _getNotificationIcon(
    String type,
  ) {
    switch (type) {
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

    final date =
        DateTime.tryParse(
      value.toString(),
    );

    if (date == null) {
      return value.toString();
    }

    final local =
        date.toLocal();

    String twoDigits(
      int number,
    ) {
      return number
          .toString()
          .padLeft(2, '0');
    }

    return '${local.year}-'
        '${twoDigits(local.month)}-'
        '${twoDigits(local.day)} '
        '${twoDigits(local.hour)}:'
        '${twoDigits(local.minute)}';
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    final unreadCount =
        _notifications.where(
      (notification) =>
          !_toBool(
        notification['is_read'],
      ),
    ).length;

    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F7F5),
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            const Color(0xFF1E7A3A),
        foregroundColor: Colors.white,
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (unreadCount > 0)
            Padding(
              padding:
                  const EdgeInsets.only(
                right: 12,
              ),
              child: Center(
                child: TextButton(
                  onPressed:
                      _isMarkingAllRead
                          ? null
                          : _markAllAsRead,
                  child: _isMarkingAllRead
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color:
                                Colors.white,
                          ),
                        )
                      : const Text(
                          'Mark all read',
                          style: TextStyle(
                            color:
                                Colors.white,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            _loadNotifications(),
        child: _buildBody(
          unreadCount,
        ),
      ),
    );
  }

  // ============================================================
  // BODY
  // ============================================================

  Widget _buildBody(
    int unreadCount,
  ) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color:
              Color(0xFF1E7A3A),
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_notifications.isEmpty) {
      return _buildEmptyState();
    }

    return ListView(
      physics:
          const AlwaysScrollableScrollPhysics(),
      padding:
          const EdgeInsets.all(16),
      children: [
        if (unreadCount > 0)
          Padding(
            padding:
                const EdgeInsets.only(
              bottom: 12,
            ),
            child: Text(
              '$unreadCount unread notification${unreadCount == 1 ? '' : 's'}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight:
                    FontWeight.w600,
                color:
                    Color(0xFF1E7A3A),
              ),
            ),
          ),

        ...List.generate(
          _notifications.length,
          (index) {
            return _buildNotificationCard(
              _notifications[index],
              index,
            );
          },
        ),
      ],
    );
  }

  // ============================================================
  // NOTIFICATION CARD
  // ============================================================

  Widget _buildNotificationCard(
    Map<String, dynamic> notification,
    int index,
  ) {
    final bool isRead =
        _toBool(
      notification['is_read'],
    );

    final String title =
        notification['title']
                ?.toString() ??
            'Notification';

    final String message =
        notification['message']
                ?.toString() ??
            '';

    final String type =
        _getType(
      notification,
    );

    final String date =
        _formatDate(
      notification['created_at'],
    );

    return GestureDetector(
      onTap: () {
        _markAsRead(index);
      },
      child: AnimatedContainer(
        duration:
            const Duration(
          milliseconds: 200,
        ),
        margin:
            const EdgeInsets.only(
          bottom: 12,
        ),
        padding:
            const EdgeInsets.all(16),
        decoration:
            BoxDecoration(
          color: isRead
              ? Colors.white
              : const Color(
                  0xFFEAF6ED,
                ),
          borderRadius:
              BorderRadius.circular(
            16,
          ),
          border: Border.all(
            color: isRead
                ? Colors.grey.shade200
                : const Color(
                    0xFFB9DFC3,
                  ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withOpacity(
                0.04,
              ),
              blurRadius: 8,
              offset:
                  const Offset(
                0,
                3,
              ),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFF1E7A3A,
                ).withOpacity(
                  0.10,
                ),
                shape:
                    BoxShape.circle,
              ),
              child: Icon(
                _getNotificationIcon(
                  type,
                ),
                color:
                    const Color(
                  0xFF1E7A3A,
                ),
                size: 25,
              ),
            ),

            const SizedBox(
              width: 14,
            ),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style:
                              TextStyle(
                            fontSize:
                                16,
                            fontWeight:
                                isRead
                                    ? FontWeight.w600
                                    : FontWeight.bold,
                            color:
                                const Color(
                              0xFF222222,
                            ),
                          ),
                        ),
                      ),

                      if (!isRead)
                        Container(
                          width: 9,
                          height: 9,
                          margin:
                              const EdgeInsets
                                  .only(
                            left: 8,
                            top: 5,
                          ),
                          decoration:
                              const BoxDecoration(
                            color:
                                Color(
                              0xFF1E7A3A,
                            ),
                            shape:
                                BoxShape
                                    .circle,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(
                    height: 7,
                  ),

                  Text(
                    message,
                    style:
                        TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color:
                          isRead
                              ? Colors
                                  .grey
                                  .shade700
                              : const Color(
                                  0xFF333333,
                                ),
                    ),
                  ),

                  if (date.isNotEmpty) ...[
                    const SizedBox(
                      height: 9,
                    ),
                    Text(
                      date,
                      style:
                          TextStyle(
                        fontSize: 12,
                        color:
                            Colors.grey
                                .shade500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return ListView(
      physics:
          const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height:
              MediaQuery.of(context)
                  .size
                  .height *
              0.25,
        ),
        Icon(
          Icons.notifications_none,
          size: 80,
          color:
              Colors.grey.shade400,
        ),
        const SizedBox(
          height: 18,
        ),
        const Center(
          child: Text(
            'No notifications yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.w600,
              color:
                  Color(0xFF555555),
            ),
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        Center(
          child: Text(
            'You will see collection and other updates here.',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color:
                  Colors.grey.shade600,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState() {
    return ListView(
      physics:
          const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height:
              MediaQuery.of(context)
                  .size
                  .height *
              0.18,
        ),
        Icon(
          Icons.cloud_off,
          size: 70,
          color:
              Colors.grey.shade400,
        ),
        const SizedBox(
          height: 18,
        ),
        const Center(
          child: Text(
            'Unable to load notifications',
            style: TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        Padding(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 30,
          ),
          child: Text(
            _errorMessage ??
                'Something went wrong.',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color:
                  Colors.grey.shade700,
            ),
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        Center(
          child: ElevatedButton.icon(
            onPressed:
                _initializeNotifications,
            icon: const Icon(
              Icons.refresh,
            ),
            label: const Text(
              'Retry',
            ),
            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  const Color(
                0xFF1E7A3A,
              ),
              foregroundColor:
                  Colors.white,
              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal: 22,
                vertical: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}