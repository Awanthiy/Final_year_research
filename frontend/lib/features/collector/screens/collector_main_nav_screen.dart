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

  final List<Widget> _pages = const [
    CollectorHomeScreen(),
    NewCollectionScreen(),
    CollectionHistoryScreen(),
    CollectorProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xff0B6B2D),
        unselectedItemColor: const Color(0xff7A8699),
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined),
            activeIcon: Icon(Icons.add_box_rounded),
            label: 'Collect',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}