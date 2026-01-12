import 'package:flutter/material.dart';
import '../widgets/bottom_nav_bar.dart';
import 'home/home_screen.dart';
import 'search/search_screen.dart';
import 'favorites/favorites_screen.dart';
import 'tips/car_tips_screen.dart';
import 'profile/profile_screen.dart';

/// Main navigation wrapper with bottom navigation bar
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  /// Static reference to the current state for tab navigation
  static _MainNavigationState? _instance;

  /// Navigate to a specific tab
  static void navigateToTab(int index) {
    _instance?._navigateToTabInternal(index);
  }

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    FavoritesScreen(),
    CarTipsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Register this instance
    MainNavigation._instance = this;
  }

  @override
  void dispose() {
    // Unregister this instance
    if (MainNavigation._instance == this) {
      MainNavigation._instance = null;
    }
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  /// Internal method to navigate to a tab
  void _navigateToTabInternal(int index) {
    if (index >= 0 && index < _screens.length) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}
