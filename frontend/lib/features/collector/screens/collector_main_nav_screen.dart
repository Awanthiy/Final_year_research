import 'package:flutter/material.dart';

import 'collector_collection_screen.dart';
import 'collection_history_screen.dart';
import 'collector_notifications_screen.dart';
import 'sync_screen.dart';
import 'collector_profile_screen.dart';

class CollectorMainNavScreen extends StatefulWidget {
  const CollectorMainNavScreen({
    super.key,
  });

  @override
  State<CollectorMainNavScreen> createState() =>
      _CollectorMainNavScreenState();
}

class _CollectorMainNavScreenState
    extends State<CollectorMainNavScreen> {
  int _currentIndex = 0;

  static const Color primaryGreen =
      Color(0xff0B6B2D);

  static const Color inactiveColor =
      Color(0xff8B9490);

  static const Color navBorder =
      Color(0xffE8ECE9);

  static const Color backgroundColor =
      Color(0xffF7F9F7);

  /* =========================================================
     COLLECTOR MAIN PAGES

     0 - Add Collection
     1 - My Collections
     2 - Notifications
     3 - Sync
     4 - Profile
  ========================================================= */

  final List<Widget> _pages = const [
    CollectorCollectionScreen(),
    CollectionHistoryScreen(),
    CollectorNotificationsScreen(),
    SyncScreen(),
    CollectorProfileScreen(),
  ];

  /* =========================================================
     NAVIGATION ITEMS
  ========================================================= */

  final List<_CollectorNavItem> _navItems = const [
    _CollectorNavItem(
      icon:
          Icons.add_circle_outline_rounded,
      activeIcon:
          Icons.add_circle_rounded,
      label: 'Add Collection',
    ),

    _CollectorNavItem(
      icon:
          Icons.inventory_2_outlined,
      activeIcon:
          Icons.inventory_2_rounded,
      label: 'Collections',
    ),

    _CollectorNavItem(
      icon:
          Icons.notifications_none_rounded,
      activeIcon:
          Icons.notifications_rounded,
      label: 'Notifications',
    ),

    _CollectorNavItem(
      icon:
          Icons.sync_outlined,
      activeIcon:
          Icons.sync_rounded,
      label: 'Sync',
    ),

    _CollectorNavItem(
      icon:
          Icons.person_outline_rounded,
      activeIcon:
          Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          backgroundColor,

      body: IndexedStack(
        index:
            _currentIndex,
        children:
            _pages,
      ),

      bottomNavigationBar:
          _buildBottomNav(),
    );
  }

  /* =========================================================
     BOTTOM NAV BAR
  ========================================================= */

  Widget _buildBottomNav() {
    return Container(
      decoration:
          BoxDecoration(
        color:
            Colors.white,

        border:
            const Border(
          top: BorderSide(
            color:
                navBorder,
            width:
                0.8,
          ),
        ),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black
                    .withOpacity(
              0.04,
            ),
            blurRadius:
                10,
            offset:
                const Offset(
              0,
              -2,
            ),
          ),
        ],
      ),

      child: SafeArea(
        top: false,

        child: SizedBox(
          height: 66,

          child: Row(
            children:
                List.generate(
              _navItems.length,
              (index) {
                final item =
                    _navItems[
                        index];

                final bool
                    isSelected =
                    _currentIndex ==
                        index;

                return Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _currentIndex =
                            index;
                      });
                    },

                    splashColor:
                        Colors
                            .transparent,

                    highlightColor:
                        Colors
                            .transparent,

                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,

                      mainAxisSize:
                          MainAxisSize
                              .min,

                      children: [
                        Icon(
                          isSelected
                              ? item
                                  .activeIcon
                              : item
                                  .icon,

                          size: 20,

                          color: isSelected
                              ? primaryGreen
                              : inactiveColor,
                        ),

                        const SizedBox(
                          height: 4,
                        ),

                        Text(
                          item.label,

                          maxLines: 1,

                          overflow:
                              TextOverflow
                                  .ellipsis,

                          textAlign:
                              TextAlign
                                  .center,

                          style:
                              TextStyle(
                            fontSize:
                                8,

                            height:
                                1.1,

                            fontWeight:
                                isSelected
                                    ? FontWeight
                                        .w700
                                    : FontWeight
                                        .w500,

                            color:
                                isSelected
                                    ? primaryGreen
                                    : inactiveColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/* ===========================================================
   NAV ITEM MODEL
=========================================================== */

class _CollectorNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _CollectorNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}