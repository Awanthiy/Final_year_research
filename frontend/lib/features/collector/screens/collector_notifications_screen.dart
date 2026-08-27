import 'package:flutter/material.dart';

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
  static const Color primaryGreen =
      Color(0xFF0B6B2D);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color textDark =
      Color(0xFF252B28);

  static const Color textGrey =
      Color(0xFF667085);

  static const Color borderColor =
      Color(0xFFE7ECE8);

  // =========================================================
  // DUMMY NOTIFICATIONS
  // Backend API ekata passe replace karamu
  // =========================================================

  final List<_NotificationItem> _notifications = [
    _NotificationItem(
      id: 1,
      title: 'Route Assigned',
      message:
          'You have been assigned to the Weligepola collection route.',
      time: '10 min ago',
      type: NotificationType.route,
      isRead: false,
    ),
    _NotificationItem(
      id: 2,
      title: 'New Farmer Assigned',
      message:
          'Farmer FRM00024 has been added to your collection route.',
      time: '1 hour ago',
      type: NotificationType.farmer,
      isRead: false,
    ),
    _NotificationItem(
      id: 3,
      title: 'Collection Verified',
      message:
          'Collection COL-20260827-014 has been verified by the administrator.',
      time: 'Yesterday',
      type: NotificationType.verified,
      isRead: true,
    ),
    _NotificationItem(
      id: 4,
      title: 'Route Updated',
      message:
          'Your assigned collection route information has been updated.',
      time: '2 days ago',
      type: NotificationType.route,
      isRead: true,
    ),
  ];

  // =========================================================
  // MARK SINGLE AS READ
  // =========================================================

  void _markAsRead(
    int index,
  ) {
    if (_notifications[index].isRead) {
      return;
    }

    setState(() {
      _notifications[index].isRead = true;
    });
  }

  // =========================================================
  // MARK ALL AS READ
  // =========================================================

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification.isRead = true;
      }
    });
  }

  int get _unreadCount {
    return _notifications
        .where(
          (notification) =>
              !notification.isRead,
        )
        .length;
  }

  // =========================================================
  // UI
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: _notifications.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      physics:
                          const BouncingScrollPhysics(),
                      padding:
                          const EdgeInsets.fromLTRB(
                        14,
                        16,
                        14,
                        24,
                      ),
                      itemCount:
                          _notifications.length,
                      separatorBuilder:
                          (_, __) =>
                              const SizedBox(
                        height: 9,
                      ),
                      itemBuilder:
                          (context, index) {
                        return _buildNotificationCard(
                          _notifications[index],
                          index,
                        );
                      },
                    ),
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
          const Expanded(
            child: Text(
              'Notifications',
              style: TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),

          if (_unreadCount > 0)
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
              child: const Text(
                'Mark all as read',
                style: TextStyle(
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
      child: Container(
        width: double.infinity,
        padding:
            const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: notification.isRead
              ? Colors.white
              : const Color(
                  0xFFF0F8F2,
                ),
          borderRadius:
              BorderRadius.circular(
            11,
          ),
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
                color:
                    primaryGreen,
              ),
            ),

            const SizedBox(
              width: 11,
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
                          notification
                              .title,
                          style:
                              TextStyle(
                            fontSize:
                                10.5,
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
                                BoxShape
                                    .circle,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(
                    height: 5,
                  ),

                  Text(
                    notification
                        .message,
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

                  Text(
                    notification.time,
                    style:
                        const TextStyle(
                      fontSize: 8,
                      color:
                          Color(
                        0xFF98A2B3,
                      ),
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
        return Icons
            .verified_outlined;

      case NotificationType.rejected:
        return Icons
            .error_outline_rounded;

      case NotificationType.general:
        return Icons
            .notifications_none_rounded;
    }
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _buildEmptyState() {
    return Center(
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

            const Text(
              'No notifications yet',
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    FontWeight.w700,
                color: textDark,
              ),
            ),

            const SizedBox(
              height: 5,
            ),

            const Text(
              'Important collection and route updates will appear here.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                fontSize: 9.5,
                height: 1.4,
                color: textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================
// NOTIFICATION MODEL
// ===========================================================

enum NotificationType {
  route,
  farmer,
  verified,
  rejected,
  general,
}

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
}