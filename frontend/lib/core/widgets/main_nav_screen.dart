import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../services/language_service.dart';

import '../../features/dashboard/screens/home_screen.dart';
import '../../features/dashboard/screens/farmernotifications.dart';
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

  LanguageService get languageService => LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  // =========================================================
  // INIT / DISPOSE
  // =========================================================

  @override
  void initState() {
    super.initState();

    languageService.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    languageService.removeListener(_onLanguageChanged);
    super.dispose();
  }

  // =========================================================
  // LANGUAGE CHANGE
  // =========================================================

  void _onLanguageChanged() {
    if (!mounted) return;

    setState(() {});
  }

  // =========================================================
  // OPEN NOTIFICATIONS TAB
  // =========================================================

  void _openNotificationsTab() {
    if (!mounted) return;

    setState(() {
      _currentIndex = 2;
    });
  }

  // =========================================================
  // SCREENS
  // =========================================================
  //
  // IMPORTANT:
  // Do NOT keep these as a late final list.
  //
  // Rebuilding this list when LanguageService changes allows
  // the dashboard screens to receive a fresh build.
  // =========================================================

  List<Widget> _buildScreens() {
    return [
      const HomeScreen(),

      PassbookScreen(
        onCollectionTap: _openNotificationsTab,
      ),

      const FarmerNotificationsScreen(),

      const EarningsScreen(),

      ProfileScreen(
        currentIndex: _currentIndex,
        onBottomNavTap: (index) {
          if (!mounted) return;

          setState(() {
            _currentIndex = index;
          });
        },
      ),
    ];
  }

  // =========================================================
  // BOTTOM NAV ITEMS
  // =========================================================

  List<_NavItem> _buildNavItems() {
    return [
      _NavItem(
        icon: Icons.home_rounded,
        label: isSinhala ? 'මුල් පිටුව' : 'Home',
      ),

      _NavItem(
        icon: Icons.menu_book_outlined,
        label: isSinhala ? 'ගනුදෙනු පොත' : 'Passbook',
      ),

      _NavItem(
        icon: Icons.notifications_none_rounded,
        label: isSinhala ? 'දැනුම්දීම්' : 'Notifications',
      ),

      _NavItem(
        icon: Icons.account_balance_wallet_outlined,
        label: isSinhala ? 'ආදායම්' : 'Earnings',
      ),

      _NavItem(
        icon: Icons.person_outline_rounded,
        label: isSinhala ? 'පැතිකඩ' : 'Profile',
      ),
    ];
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final screens = _buildScreens();
    final navItems = _buildNavItems();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),

      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),

      bottomNavigationBar: _buildBottomNav(navItems),
    );
  }

  // =========================================================
  // BOTTOM NAV
  // =========================================================

  Widget _buildBottomNav(List<_NavItem> navItems) {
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
              navItems.length,
              (index) {
                final item = navItems[index];
                final isSelected = _currentIndex == index;

                return Expanded(
                  child: InkWell(
                    onTap: () {
                      if (!mounted) return;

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
                          item.icon,
                          size: 20,
                          color: isSelected
                              ? AppColors.primary
                              : const Color(0xFF8F9692),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 9,
                            height: 1.1,
                            fontWeight: isSelected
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
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// =========================================================
// NAV ITEM MODEL
// =========================================================

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.label,
  });
}