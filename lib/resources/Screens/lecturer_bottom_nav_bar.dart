import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrcode_app/style/colours.dart';
import 'lecturer_dashboard_screen.dart';
import 'lecturer_courses_screen.dart';
import 'lecturer_profile_screen.dart';

class LecturerBottomNavBar extends StatefulWidget {
  const LecturerBottomNavBar({super.key});

  @override
  State<LecturerBottomNavBar> createState() => _LecturerBottomNavBarState();
}

class _LecturerBottomNavBarState extends State<LecturerBottomNavBar> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    LecturerDashboardScreen(),
    LecturerCoursesScreen(),
    LecturerProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colours.backgroundLightGrey,
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colours.primaryGreen,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "My Courses"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
