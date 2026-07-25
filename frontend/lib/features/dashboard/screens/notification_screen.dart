import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int _selectedFilterIndex = 0;

  final List<String> _filters = ['All', 'Collections', 'Payments', 'System'];

  final List<NotificationItemModel> _notifications = [
    NotificationItemModel(
      title: 'Collection Marked as Paid',
      description: 'Collection TC001245 has been marked as Paid.',
      timestamp: 'Today  •  10:30 AM',
      icon: Icons.eco,
      iconColor: const Color(0xFF1B6237),
      backgroundColor: const Color(0xFFE2F3E7),
      unreadColor: const Color(0xFF1B6237),
    ),
    NotificationItemModel(
      title: 'Payment Pending',
      description: 'Collection TC001244 is still pending payment.',
      timestamp: 'Today  •  09:15 AM',
      icon: Icons.hourglass_top_rounded,
      iconColor: const Color(0xFFE27C00),
      backgroundColor: const Color(0xFFFFF0DC),
      unreadColor: const Color(0xFFE27C00),
    ),
    NotificationItemModel(
      title: 'New Collection Added',
      description: 'A new collection TC001246 has been added.',
      timestamp: 'Yesterday  •  08:45 AM',
      icon: Icons.assignment_outlined,
      iconColor: const Color(0xFF1570EF),
      backgroundColor: const Color(0xFFEFF8FF),
      unreadColor: const Color(0xFF1570EF),
    ),
    NotificationItemModel(
      title: 'System Update',
      description:
          'System will be under maintenance on May 20, 2026 from 12:00 AM to 2:00 AM.',
      timestamp: 'May 18, 2026  •  06:30 PM',
      icon: Icons.settings_outlined,
      iconColor: const Color(0xFF667085),
      backgroundColor: const Color(0xFFF2F4F7),
      unreadColor: const Color(0xFF98A2B3),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF005E2B);

    return Scaffold(
      backgroundColor: primaryGreen,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Bar Title
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Text(
                'Notifications',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            // Main White Container
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24.0),
                    topRight: Radius.circular(24.0),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 16.0),
                    // Category Filter Chips
                    SizedBox(
                      height: 38,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: _filters.length,
                        itemBuilder: (context, index) {
                          final isSelected = _selectedFilterIndex == index;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedFilterIndex = index;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18.0,
                                  vertical: 8.0,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? primaryGreen
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(20.0),
                                  border: Border.all(
                                    color: isSelected
                                        ? primaryGreen
                                        : const Color(0xFFE4E7EC),
                                  ),
                                ),
                                child: Text(
                                  _filters[index],
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF344054),
                                    fontSize: 13.0,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    
                    // Notification Items List
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        itemCount: _notifications.length,
                        separatorBuilder: (context, index) => const Divider(
                          color: Color(0xFFF2F4F7),
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                        ),
                        itemBuilder: (context, index) {
                          final item = _notifications[index];
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Icon Circle
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: item.backgroundColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    item.icon,
                                    color: item.iconColor,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12.0),

                                // Text Content
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.0,
                                          color: Color(0xFF101828),
                                        ),
                                      ),
                                      const SizedBox(height: 4.0),
                                      Text(
                                        item.description,
                                        style: const TextStyle(
                                          fontSize: 13.0,
                                          color: Color(0xFF475467),
                                          height: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 8.0),
                                      Text(
                                        item.timestamp,
                                        style: const TextStyle(
                                          fontSize: 12.0,
                                          color: Color(0xFF98A2B3),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Status Dot Indicator
                                Container(
                                  margin: const EdgeInsets.only(top: 16.0),
                                  width: 8.0,
                                  height: 8.0,
                                  decoration: BoxDecoration(
                                    color: item.unreadColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationItemModel {
  final String title;
  final String description;
  final String timestamp;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color unreadColor;

  NotificationItemModel({
    required this.title,
    required this.description,
    required this.timestamp,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.unreadColor,
  });
}