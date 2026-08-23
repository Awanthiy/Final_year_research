import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {
  static const Color primaryGreen =
      Color(0xFF1B6237);

  static const Color pageBg =
      Color(0xFFF7F9F7);

  static const Color borderColor =
      Color(0xFFE7ECE8);

  int _selectedTab = 0;

  final List<_NotificationItem> _notifications = const [
    _NotificationItem(
      title: 'Payment Marked as Paid',
      message:
          'Your payment of LKR 5,250.00 has been marked as Paid.',
      date: '15 May 2024',
      time: '10:30 AM',
      type: NotificationType.payment,
      unread: true,
    ),
    _NotificationItem(
      title: 'Collection Recorded',
      message:
          'Your collection on 20 May 2024 has been recorded.',
      date: '20 May 2024',
      time: '09:15 AM',
      type: NotificationType.collection,
      unread: true,
    ),
    _NotificationItem(
      title: 'Payment Scheduled',
      message:
          'Payment for 01 May - 15 May 2024 is scheduled.',
      date: '14 May 2024',
      time: '04:00 PM',
      type: NotificationType.schedule,
      unread: false,
    ),
    _NotificationItem(
      title: 'Rate Update',
      message:
          'The rate has been updated to LKR 45.00 per kg.',
      date: '10 May 2024',
      time: '11:00 AM',
      type: NotificationType.rate,
      unread: false,
    ),
    _NotificationItem(
      title: 'New System Update',
      message:
          'A new update has been added to the system.',
      date: '05 May 2024',
      time: '09:00 AM',
      type: NotificationType.system,
      unread: false,
    ),
  ];

  List<_NotificationItem> get _visibleNotifications {
    if (_selectedTab == 1) {
      return _notifications
          .where((item) => item.unread)
          .toList();
    }

    return _notifications;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,

      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            _buildTabs(),

            Expanded(
              child: _visibleNotifications.isEmpty
                  ? const Center(
                      child: Text(
                        'No unread notifications',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF98A2B3),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        0,
                        4,
                        0,
                        18,
                      ),
                      itemCount:
                          _visibleNotifications.length,
                      separatorBuilder:
                          (_, __) => const Divider(
                        height: 1,
                        color: borderColor,
                      ),
                      itemBuilder: (context, index) {
                        final item =
                            _visibleNotifications[index];

                        return _NotificationRow(
                          item: item,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /* =========================================================
     HEADER
  ========================================================= */

  Widget _buildHeader() {
    return Container(
      height: 54,
      color: Colors.white,

      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 17,
                color: Color(0xFF202623),
              ),
            ),
          ),

          const Expanded(
            child: Text(
              'Notifications',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF202623),
              ),
            ),
          ),

          const SizedBox(width: 48),
        ],
      ),
    );
  }

  /* =========================================================
     TABS
  ========================================================= */

  Widget _buildTabs() {
    return Container(
      color: Colors.white,

      child: Row(
        children: [
          _buildTab(
            title: 'All',
            index: 0,
          ),

          _buildTab(
            title: 'Unread',
            index: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildTab({
    required String title,
    required int index,
  }) {
    final bool selected =
        _selectedTab == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },

        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 11,
              ),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: selected
                      ? primaryGreen
                      : const Color(0xFF7C857F),
                ),
              ),
            ),

            AnimatedContainer(
              duration:
                  const Duration(milliseconds: 180),
              height: 2,
              color: selected
                  ? primaryGreen
                  : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

/* =========================================================
   NOTIFICATION ROW
========================================================= */

class _NotificationRow
    extends StatelessWidget {
  final _NotificationItem item;

  const _NotificationRow({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final config =
        _notificationConfig(item.type);

    return Container(
      color: item.unread
          ? const Color(0xFFFBFDFC)
          : Colors.white,

      padding: const EdgeInsets.fromLTRB(
        12,
        11,
        12,
        11,
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          /* ICON */

          Container(
            width: 34,
            height: 34,

            decoration: BoxDecoration(
              color: config.background,
              shape: BoxShape.circle,
            ),

            child: Icon(
              config.icon,
              size: 17,
              color: config.color,
            ),
          ),

          const SizedBox(width: 10),

          /* CONTENT */

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF303834),
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  item.message,
                  style: const TextStyle(
                    fontSize: 9,
                    height: 1.35,
                    color: Color(0xFF59625C),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  item.date,
                  style: const TextStyle(
                    fontSize: 8,
                    color: Color(0xFF98A2B3),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          /* TIME */

          Text(
            item.time,
            style: const TextStyle(
              fontSize: 8,
              color: Color(0xFF7C857F),
            ),
          ),
        ],
      ),
    );
  }
}

/* =========================================================
   MODEL
========================================================= */

enum NotificationType {
  payment,
  collection,
  schedule,
  rate,
  system,
}

class _NotificationItem {
  final String title;
  final String message;
  final String date;
  final String time;
  final NotificationType type;
  final bool unread;

  const _NotificationItem({
    required this.title,
    required this.message,
    required this.date,
    required this.time,
    required this.type,
    required this.unread,
  });
}

/* =========================================================
   ICON CONFIG
========================================================= */

class _NotificationConfig {
  final IconData icon;
  final Color color;
  final Color background;

  const _NotificationConfig({
    required this.icon,
    required this.color,
    required this.background,
  });
}

_NotificationConfig _notificationConfig(
  NotificationType type,
) {
  switch (type) {
    case NotificationType.payment:
      return const _NotificationConfig(
        icon: Icons.check_circle_outline_rounded,
        color: Color(0xFF1B6237),
        background: Color(0xFFE8F4EB),
      );

    case NotificationType.collection:
      return const _NotificationConfig(
        icon: Icons.assignment_outlined,
        color: Color(0xFF2583C8),
        background: Color(0xFFE7F3FC),
      );

    case NotificationType.schedule:
      return const _NotificationConfig(
        icon: Icons.calendar_month_outlined,
        color: Color(0xFF1B6237),
        background: Color(0xFFE8F4EB),
      );

    case NotificationType.rate:
      return const _NotificationConfig(
        icon: Icons.price_change_outlined,
        color: Color(0xFF2583C8),
        background: Color(0xFFE7F3FC),
      );

    case NotificationType.system:
      return const _NotificationConfig(
        icon: Icons.notifications_rounded,
        color: Color(0xFFE87545),
        background: Color(0xFFFFEEE7),
      );
  }
}