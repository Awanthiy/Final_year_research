import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color darkGreen = Color(0xff084F23);
  static const Color pageBackground = Color(0xffF8FAF8);
  static const Color textDark = Color(0xff1D2939);
  static const Color textMuted = Color(0xff667085);
  static const Color lightGreen = Color(0xffEEF8F1);
  static const Color borderColor = Color(0xffE6EAE7);

  @override
  State<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // Temporary UI data.
  // Later this list can be replaced by backend API data from admin notifications.
  final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'Collection Approved',
      'message':
          'Your tea collection submitted on 26 Aug 2026 has been verified by the admin.',
      'time': '10:45 AM',
      'date': '26 Aug 2026',
      'type': 'approved',
      'isRead': false,
    },
    {
      'title': 'Collection Update',
      'message':
          'Your latest collection record is now available in your Digital Passbook.',
      'time': '9:20 AM',
      'date': '25 Aug 2026',
      'type': 'collection',
      'isRead': false,
    },
    {
      'title': 'Important Notice',
      'message':
          'The collection center will open at 7:00 AM tomorrow. Please bring your farmer identification card.',
      'time': '4:15 PM',
      'date': '24 Aug 2026',
      'type': 'notice',
      'isRead': true,
    },
  ];

  int get _unreadCount {
    return _notifications
        .where((notification) => notification['isRead'] == false)
        .length;
  }

  void _markAsRead(int index) {
    if (_notifications[index]['isRead'] == true) return;

    setState(() {
      _notifications[index]['isRead'] = true;
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification['isRead'] = true;
      }
    });
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'approved':
        return Icons.check_circle_outline_rounded;
      case 'collection':
        return Icons.eco_outlined;
      case 'notice':
        return Icons.campaign_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _getIconBackground(String type) {
    switch (type) {
      case 'approved':
        return const Color(0xffEEF8F1);
      case 'collection':
        return const Color(0xffEEF8F1);
      case 'notice':
        return const Color(0xffFFF7E8);
      default:
        return const Color(0xffF2F4F7);
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'approved':
      case 'collection':
        return NotificationScreen.primaryGreen;
      case 'notice':
        return const Color(0xffB26A00);
      default:
        return NotificationScreen.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NotificationScreen.pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: _notifications.isEmpty
                  ? _buildEmptyState()
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        14,
                        14,
                        14,
                        24,
                      ),
                      children: [
                        _buildSummaryCard(),
                        const SizedBox(height: 14),
                        ...List.generate(
                          _notifications.length,
                          (index) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: 10,
                            ),
                            child: _buildNotificationCard(
                              index,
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

  Widget _buildTopBar() {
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
                color: NotificationScreen.textDark,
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
                color: NotificationScreen.textDark,
              ),
            ),
          ),
          SizedBox(
            width: 70,
            child: _unreadCount > 0
                ? TextButton(
                    onPressed: _markAllAsRead,
                    style: TextButton.styleFrom(
                      foregroundColor:
                          NotificationScreen.primaryGreen,
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text(
                      'Read all',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: NotificationScreen.primaryGreen,
                      ),
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: NotificationScreen.borderColor,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: NotificationScreen.lightGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: NotificationScreen.primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Latest Updates',
                  style: TextStyle(
                    color: NotificationScreen.textDark,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _unreadCount == 0
                      ? 'You have no unread notifications.'
                      : 'You have $_unreadCount unread notification${_unreadCount == 1 ? '' : 's'}.',
                  style: const TextStyle(
                    color: NotificationScreen.textMuted,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(int index) {
    final notification = _notifications[index];

    final String title =
        notification['title']?.toString() ?? '';
    final String message =
        notification['message']?.toString() ?? '';
    final String date =
        notification['date']?.toString() ?? '';
    final String time =
        notification['time']?.toString() ?? '';
    final String type =
        notification['type']?.toString() ?? '';
    final bool isRead =
        notification['isRead'] == true;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _markAsRead(index);
        },
        borderRadius: BorderRadius.circular(11),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: isRead
                ? Colors.white
                : const Color(0xffF4FBF6),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: isRead
                  ? NotificationScreen.borderColor
                  : NotificationScreen.primaryGreen
                      .withOpacity(0.16),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _getIconBackground(type),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIcon(type),
                  color: _getIconColor(type),
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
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
                            title,
                            style: TextStyle(
                              color:
                                  NotificationScreen.textDark,
                              fontSize: 11,
                              fontWeight: isRead
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!isRead) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 7,
                            height: 7,
                            margin:
                                const EdgeInsets.only(top: 3),
                            decoration:
                                const BoxDecoration(
                              color: NotificationScreen
                                  .primaryGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      message,
                      style: const TextStyle(
                        color: NotificationScreen.textMuted,
                        fontSize: 9.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 12,
                          color:
                              NotificationScreen.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$date • $time',
                          style: const TextStyle(
                            color:
                                NotificationScreen.textMuted,
                            fontSize: 8.5,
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
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: const BoxDecoration(
                color: NotificationScreen.lightGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: NotificationScreen.primaryGreen,
                size: 34,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No notifications yet',
              style: TextStyle(
                color: NotificationScreen.textDark,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Admin notifications and collection updates will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: NotificationScreen.textMuted,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
