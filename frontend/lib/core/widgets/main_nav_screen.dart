import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

import '../../features/dashboard/screens/home_screen.dart';
import '../../features/dashboard/screens/collections_screen.dart';
import '../../features/dashboard/screens/passbook_screen.dart';
import '../../features/dashboard/screens/earnings_screen.dart';
import '../../features/dashboard/screens/profile_screen.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 0;

  /* =========================================================
     SCREENS
  ========================================================= */

  final List<Widget> _screens = const [
    HomeScreen(),
    CollectionsScreen(),
    PassbookScreen(),
    EarningsScreen(),
    ProfileScreen(),
  ];

  /* =========================================================
     NAV ITEMS
  ========================================================= */

  final List<_NavItem> _navItems = const [
    _NavItem(
      icon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.receipt_long_outlined,
      label: 'Collections',
    ),
    _NavItem(
      icon: Icons.menu_book_outlined,
      label: 'Passbook',
    ),
    _NavItem(
      icon: Icons.account_balance_wallet_outlined,
      label: 'Earnings',
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),

      /* =======================================================
         PAGE CONTENT
      ======================================================= */

      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),

      /* =======================================================
         BOTTOM NAVIGATION
      ======================================================= */

      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,

        border: Border(
          top: BorderSide(
            color: Colors.black.withOpacity(0.06),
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
          height: 66,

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

                    child: AnimatedContainer(
                      duration:
                          const Duration(milliseconds: 180),

                      curve: Curves.easeOut,

                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,

                        mainAxisSize:
                            MainAxisSize.min,

                        children: [
                          /* ===============================
                             ICON
                          =============================== */

                          Icon(
                            item.icon,
                            size: 20,
                            color: isSelected
                                ? AppColors.primary
                                : const Color(0xFF8F9692),
                          ),

                          const SizedBox(height: 3),

                          /* ===============================
                             LABEL
                          =============================== */

                          Text(
                            item.label,

                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,

                            style: TextStyle(
                              fontSize: 9,

                              height: 1.1,

                              fontWeight:
                                  isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,

                              color: isSelected
                                  ? AppColors.primary
                                  : const Color(0xFF8F9692),
                            ),
                          ),
                        ],
                      ),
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

/* =========================================================
   NAV ITEM MODEL
========================================================= */

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.label,
  });
}