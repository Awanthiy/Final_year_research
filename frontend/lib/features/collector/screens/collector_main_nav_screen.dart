import 'package:flutter/material.dart';

import 'collector_home_screen.dart';
import 'new_collection_screen.dart';
import 'collection_history_screen.dart';
import 'collector_profile_screen.dart';

class CollectorMainNavScreen extends StatefulWidget {
  const CollectorMainNavScreen({super.key});

  @override
  State<CollectorMainNavScreen> createState() =>
      _CollectorMainNavScreenState();
}

class _CollectorMainNavScreenState
    extends State<CollectorMainNavScreen> {
  int _currentIndex = 0;

  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color inactiveColor = Color(0xff8B9490);
  static const Color navBorder = Color(0xffE8ECE9);

  final List<Widget> _pages = const [
    CollectorHomeScreen(),
    NewCollectionScreen(),
    CollectionHistoryScreen(),
    CollectorProfileScreen(),
  ];

  final List<_CollectorNavItem> _navItems = const [
    _CollectorNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Dashboard',
    ),
    _CollectorNavItem(
      icon: Icons.add_circle_outline_rounded,
      activeIcon: Icons.add_circle_rounded,
      label: 'Add Collection',
    ),
    _CollectorNavItem(
      icon: Icons.inventory_2_outlined,
      activeIcon: Icons.inventory_2_rounded,
      label: 'My Collections',
    ),
    _CollectorNavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),

      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,

        border: const Border(
          top: BorderSide(
            color: navBorder,
            width: 0.8,
          ),
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),

      child: SafeArea(
        top: false,

        child: SizedBox(
          height: 64,

          child: Row(
            children: List.generate(
              _navItems.length,
              (index) {
                final item = _navItems[index];
                final bool isSelected =
                    _currentIndex == index;

                return Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _currentIndex = index;
                      });
                    },

                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,

                      children: [
                        Icon(
                          isSelected
                              ? item.activeIcon
                              : item.icon,

                          size: 19,

                          color: isSelected
                              ? primaryGreen
                              : inactiveColor,
                        ),

                        const SizedBox(height: 3),

                        Text(
                          item.label,

                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,

                          style: TextStyle(
                            fontSize: 8.5,
                            height: 1.1,

                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,

                            color: isSelected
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