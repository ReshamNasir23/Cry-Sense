import 'package:cry_sense/features/cry_detection/presentation/screens/modern_home_screen.dart';
import 'package:cry_sense/features/history/presentation/screens/history_list_screen.dart';
import 'package:cry_sense/features/parenting_tips/presentation/screens/parenting_tips_list_screen.dart';
import 'package:cry_sense/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';

class BottomNavBarScreen extends StatefulWidget {
  const BottomNavBarScreen({super.key});

  @override
  State<BottomNavBarScreen> createState() => _BottomNavBarScreenState();
}

class _BottomNavBarScreenState extends State<BottomNavBarScreen> {
  int _index = 0;

  static const _titles = ['Home', 'History', 'Tips', 'Profile'];

  final List<Widget> _screens = const [
    ModernHomeScreen(),
    HistoryListScreen(),
    ParentingTipsListScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _index == 0
          ? null
          : AppBar(
              automaticallyImplyLeading: false,
              title: Text(_titles[_index]),
            ),
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.history_rounded), label: 'History'),
          NavigationDestination(icon: Icon(Icons.tips_and_updates_rounded), label: 'Tips'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
